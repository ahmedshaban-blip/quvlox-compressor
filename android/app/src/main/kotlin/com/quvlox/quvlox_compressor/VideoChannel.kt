package com.quvlox.quvlox_compressor

import android.content.Context
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Handler
import android.os.Looper
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.effect.Presentation
import androidx.media3.transformer.Composition
import androidx.media3.transformer.DefaultEncoderFactory
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.Effects
import androidx.media3.transformer.ExportException
import androidx.media3.transformer.ExportResult
import androidx.media3.transformer.ProgressHolder
import androidx.media3.transformer.Transformer
import androidx.media3.transformer.VideoEncoderSettings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * The Android side of the video engine.
 *
 * Probing is MediaMetadataRetriever, which reads the headers without decoding.
 * Compression is Media3's Transformer, so the encode runs on the device's own
 * hardware codec: nothing is uploaded and no FFmpeg is shipped.
 */
class VideoChannel(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL_NAME).apply {
        setMethodCallHandler(this@VideoChannel)
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private var transformer: Transformer? = null
    private var pending: MethodChannel.Result? = null
    private var cancelled = false
    private var currentOutput: File? = null

    fun dispose() {
        stopProgress()
        transformer?.cancel()
        transformer = null
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "probe" -> probe(call.argument<String>("path"), result)
            "compress" -> compress(call, result)
            "cancel" -> cancel(result)
            else -> result.notImplemented()
        }
    }

    private fun probe(path: String?, result: MethodChannel.Result) {
        if (path == null) {
            result.error("unreadable", "No path was given.", null)
            return
        }
        val retriever = MediaMetadataRetriever()
        try {
            retriever.setDataSource(path)
            val durationMs = retriever
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
                ?.toLongOrNull() ?: 0L
            val width = retriever
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)
                ?.toIntOrNull() ?: 0
            val height = retriever
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)
                ?.toIntOrNull() ?: 0
            // A rotated video reports its stored size plus a rotation: report
            // the size a person sees, so a preset caps the side they see.
            val rotation = retriever
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)
                ?.toIntOrNull() ?: 0
            val swap = rotation == 90 || rotation == 270
            if (width <= 0 || height <= 0) {
                result.error("unsupported", "No video track was found.", null)
                return
            }
            result.success(
                mapOf(
                    "durationMs" to durationMs,
                    "width" to if (swap) height else width,
                    "height" to if (swap) width else height,
                    "bitrate" to retriever
                        .extractMetadata(MediaMetadataRetriever.METADATA_KEY_BITRATE)
                        ?.toLongOrNull(),
                    "hasAudio" to (
                        retriever
                            .extractMetadata(MediaMetadataRetriever.METADATA_KEY_HAS_AUDIO) == "yes"
                        ),
                ),
            )
        } catch (error: Exception) {
            result.error("unreadable", error.message, null)
        } finally {
            retriever.release()
        }
    }

    private fun compress(call: MethodCall, result: MethodChannel.Result) {
        if (transformer != null) {
            result.error("failed", "A compression is already running.", null)
            return
        }
        val path = call.argument<String>("path")
        if (path == null) {
            result.error("unreadable", "No path was given.", null)
            return
        }
        val source = File(path)
        if (!source.exists()) {
            result.error("unreadable", "The file is gone.", null)
            return
        }

        val maxDimension = call.argument<Int>("maxDimension")
        val bitrate = call.argument<Int>("videoBitrate")
        // The Dart side works out the exact size and codec, so every platform
        // produces the same shape instead of each doing its own arithmetic.
        val wantedWidth = call.argument<Int>("width")
        val wantedHeight = call.argument<Int>("height")
        val codec = call.argument<String>("codec")
        val removeAudio = call.argument<Boolean>("removeAudio") ?: false
        val output = File(
            context.cacheDir,
            "${source.nameWithoutExtension}-compressed-${System.currentTimeMillis()}.mp4",
        )

        try {
            val itemBuilder = EditedMediaItem.Builder(MediaItem.fromUri(Uri.fromFile(source)))
            if (removeAudio) itemBuilder.setRemoveAudio(true)
            val effect = if (wantedWidth != null && wantedHeight != null && wantedWidth > 0 && wantedHeight > 0) {
                Presentation.createForWidthAndHeight(
                    wantedWidth,
                    wantedHeight,
                    Presentation.LAYOUT_SCALE_TO_FIT,
                )
            } else {
                presentationFor(source, maxDimension)
            }
            if (effect != null) {
                itemBuilder.setEffects(Effects(emptyList(), listOf(effect)))
            }

            val encoderBuilder = DefaultEncoderFactory.Builder(context)
            if (bitrate != null && bitrate > 0) {
                encoderBuilder.setRequestedVideoEncoderSettings(
                    VideoEncoderSettings.Builder().setBitrate(bitrate).build(),
                )
            }

            cancelled = false
            currentOutput = output
            pending = result
            val built = Transformer.Builder(context)
                .setVideoMimeType(
                    if (codec == "h265") MimeTypes.VIDEO_H265 else MimeTypes.VIDEO_H264,
                )
                .setEncoderFactory(encoderBuilder.build())
                .addListener(listener(output, source))
                .build()
            transformer = built
            built.start(itemBuilder.build(), output.absolutePath)
            startProgress()
        } catch (error: Exception) {
            transformer = null
            pending = null
            result.error("failed", error.message, null)
        }
    }

    /**
     * Caps the longest side, exactly.
     *
     * Media3's Presentation has no "cap the longest side": it can be given a
     * width and a height, or a short side. So the target is computed from the
     * file's own size, which also keeps a portrait video portrait.
     */
    private fun presentationFor(source: File, maxDimension: Int?): Presentation? {
        if (maxDimension == null || maxDimension <= 0) return null
        val retriever = MediaMetadataRetriever()
        return try {
            retriever.setDataSource(source.absolutePath)
            val width = retriever
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)
                ?.toIntOrNull() ?: 0
            val height = retriever
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)
                ?.toIntOrNull() ?: 0
            val longest = maxOf(width, height)
            when {
                width <= 0 || height <= 0 || longest <= maxDimension -> null
                width >= height -> Presentation.createForWidthAndHeight(
                    maxDimension,
                    Math.round(height.toDouble() * maxDimension / width).toInt(),
                    Presentation.LAYOUT_SCALE_TO_FIT,
                )
                else -> Presentation.createForWidthAndHeight(
                    Math.round(width.toDouble() * maxDimension / height).toInt(),
                    maxDimension,
                    Presentation.LAYOUT_SCALE_TO_FIT,
                )
            }
        } catch (error: Exception) {
            null
        } finally {
            retriever.release()
        }
    }

    private fun listener(output: File, source: File) = object : Transformer.Listener {
        override fun onCompleted(composition: Composition, exportResult: ExportResult) {
            stopProgress()
            transformer = null
            currentOutput = null
            val result = pending
            pending = null
            result?.success(
                mapOf(
                    "path" to output.absolutePath,
                    "byteSize" to output.length().toInt(),
                    "originalByteSize" to source.length().toInt(),
                    "width" to probeWidth(output),
                    "height" to probeHeight(output),
                ),
            )
        }

        override fun onError(
            composition: Composition,
            exportResult: ExportResult,
            exportException: ExportException,
        ) {
            stopProgress()
            transformer = null
            // A cancelled or failed export leaves a half-written file behind;
            // it is ours, so it goes.
            currentOutput?.let { if (it.exists()) it.delete() }
            currentOutput = null
            val result = pending
            pending = null
            if (cancelled) {
                result?.error("cancelled", "Stopped by the user.", null)
            } else {
                result?.error("failed", exportException.message, null)
            }
        }
    }

    private fun cancel(result: MethodChannel.Result) {
        cancelled = true
        stopProgress()
        transformer?.cancel()
        transformer = null
        pending = null
        result.success(null)
    }

    private fun startProgress() {
        val holder = ProgressHolder()
        val runnable = object : Runnable {
            override fun run() {
                val running = transformer ?: return
                val state = running.getProgress(holder)
                if (state == Transformer.PROGRESS_STATE_AVAILABLE) {
                    channel.invokeMethod("progress", mapOf("progress" to holder.progress / 100.0))
                }
                mainHandler.postDelayed(this, PROGRESS_INTERVAL_MS)
            }
        }
        mainHandler.postDelayed(runnable, PROGRESS_INTERVAL_MS)
        progressRunnable = runnable
    }

    private var progressRunnable: Runnable? = null

    private fun stopProgress() {
        progressRunnable?.let { mainHandler.removeCallbacks(it) }
        progressRunnable = null
    }

    private fun probeWidth(file: File): Int = dimension(file, true)

    private fun probeHeight(file: File): Int = dimension(file, false)

    private fun dimension(file: File, width: Boolean): Int {
        val retriever = MediaMetadataRetriever()
        return try {
            retriever.setDataSource(file.absolutePath)
            val key = if (width) {
                MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH
            } else {
                MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT
            }
            retriever.extractMetadata(key)?.toIntOrNull() ?: 0
        } catch (error: Exception) {
            0
        } finally {
            retriever.release()
        }
    }

    companion object {
        const val CHANNEL_NAME = "quvlox/video"
        private const val PROGRESS_INTERVAL_MS = 300L
    }
}

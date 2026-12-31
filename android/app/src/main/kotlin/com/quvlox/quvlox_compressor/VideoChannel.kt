package com.quvlox.quvlox_compressor

import android.media.MediaMetadataRetriever
import android.net.Uri
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The Android side of the video engine.
 *
 * Probing is the system's own MediaMetadataRetriever: it reads what the file is
 * without decoding it. Compression lives in Media3 and is added here next; until
 * it is, the call answers `engineMissing` rather than pretending.
 */
class VideoChannel(messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL_NAME).apply {
        setMethodCallHandler(this@VideoChannel)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "probe" -> probe(call.argument<String>("path"), result)
            "compress" -> result.error(
                "engineMissing",
                "Video compression is not wired on Android yet.",
                null,
            )
            "cancel" -> result.success(null)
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
            val bitrate = retriever
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_BITRATE)
                ?.toLongOrNull()
            val hasAudio = retriever
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_HAS_AUDIO) == "yes"
            val codec = retriever
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_CODEC)

            if (width <= 0 || height <= 0) {
                result.error("unsupported", "No video track was found.", null)
                return
            }
            result.success(
                mapOf(
                    "durationMs" to durationMs,
                    "width" to if (swap) height else width,
                    "height" to if (swap) width else height,
                    "bitrate" to bitrate,
                    "codec" to codecName(codec?.toIntOrNull()),
                    "hasAudio" to hasAudio,
                ),
            )
        } catch (error: Exception) {
            result.error("unreadable", error.message, null)
        } finally {
            retriever.release()
        }
    }

    /** MediaMetadataRetriever reports a codec constant; this is the readable name. */
    private fun codecName(value: Int?): String? = when (value) {
        null -> null
        android.media.MediaFormat.MIMETYPE_VIDEO_AVC -> "h264"
        android.media.MediaFormat.MIMETYPE_VIDEO_HEVC -> "hevc"
        android.media.MediaFormat.MIMETYPE_VIDEO_VP9 -> "vp9"
        android.media.MediaFormat.MIMETYPE_VIDEO_AV1 -> "av1"
        else -> null
    }

    companion object {
        const val CHANNEL_NAME = "quvlox/video"
    }
}

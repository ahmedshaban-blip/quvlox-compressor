import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private var videoChannel: VideoChannel?

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "VideoChannel") {
      videoChannel = VideoChannel(messenger: registrar.messenger())
    }
  }
}

/// The iOS side of the video engine.
///
/// Probing is AVFoundation reading the track headers: duration, the size a
/// person sees (the preferred transform applied, so a rotated video is not
/// reported sideways), bitrate, codec and whether there is audio. Compression
/// is AVAssetExportSession and is added here next; until it is, the call
/// answers `engineMissing` rather than pretending.
final class VideoChannel {
  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "quvlox/video", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "probe":
      probe(call, result)
    case "compress":
      compress(call, result)
    case "cancel":
      cancel(result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// The export in flight, so a cancel can stop it and so a second compress
  /// cannot start on top of the first.
  private var session: AVAssetExportSession?
  private var progressTimer: Timer?

  private func cancel(_ result: @escaping FlutterResult) {
    session?.cancelExport()
    stopProgress()
    result(nil)
  }

  private func stopProgress() {
    progressTimer?.invalidate()
    progressTimer = nil
  }

  /// Compresses with AVFoundation: the composition carries only the tracks we
  /// want (so removing the audio is real), the video composition carries the
  /// scale, and the export session does the encoding on the device's own
  /// hardware encoder.
  private func compress(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    guard session == nil else {
      result(FlutterError(code: "failed", message: "A compression is already running.", details: nil))
      return
    }
    guard let arguments = call.arguments as? [String: Any],
      let path = arguments["path"] as? String
    else {
      result(FlutterError(code: "unreadable", message: "No path was given.", details: nil))
      return
    }

    let source = URL(fileURLWithPath: path)
    let asset = AVURLAsset(url: source)
    guard let videoTrack = asset.tracks(withMediaType: .video).first else {
      result(FlutterError(code: "unsupported", message: "No video track was found.", details: nil))
      return
    }

    let removeAudio = arguments["removeAudio"] as? Bool ?? false
    let cap = arguments["maxDimension"] as? Int
    let bitrate = arguments["videoBitrate"] as? Int
    let wantedWidth = arguments["width"] as? Int
    let wantedHeight = arguments["height"] as? Int
    let wantedFrameRate = arguments["frameRate"] as? Int
    let codec = arguments["codec"] as? String

    let composition = AVMutableComposition()
    guard
      let composedVideo = composition.addMutableTrack(
        withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)
    else {
      result(FlutterError(code: "failed", message: "The video could not be prepared.", details: nil))
      return
    }
    let range = CMTimeRange(start: .zero, duration: asset.duration)
    do {
      try composedVideo.insertTimeRange(range, of: videoTrack, at: .zero)
      if !removeAudio, let audioTrack = asset.tracks(withMediaType: .audio).first,
        let composedAudio = composition.addMutableTrack(
          withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)
      {
        try composedAudio.insertTimeRange(range, of: audioTrack, at: .zero)
      }
    } catch {
      result(FlutterError(code: "unreadable", message: "The tracks could not be read.", details: nil))
      return
    }

    // The size a person sees, with the rotation applied.
    let natural = videoTrack.naturalSize.applying(videoTrack.preferredTransform)
    let sourceWidth = abs(natural.width)
    let sourceHeight = abs(natural.height)
    let longest = max(sourceWidth, sourceHeight)
    let target = cap == nil ? longest : min(CGFloat(cap!), longest)
    let scale = longest > 0 ? target / longest : 1
    // Encoders want even numbers, and a one-pixel difference is invisible.
    // The Dart side works out the exact size the user asked for, shape and all;
    // the cap is only a fallback for an older caller.
    let renderWidth = max(2, wantedWidth ?? Int((sourceWidth * scale / 2).rounded() * 2))
    let renderHeight = max(2, wantedHeight ?? Int((sourceHeight * scale / 2).rounded() * 2))

    let videoComposition = AVMutableVideoComposition()
    videoComposition.renderSize = CGSize(width: renderWidth, height: renderHeight)
    // The chosen frame rate, or the source's own when none was chosen.
    let sourceFrameRate = videoTrack.nominalFrameRate > 0
      ? Int(videoTrack.nominalFrameRate.rounded()) : 30
    videoComposition.frameDuration = CMTime(
      value: 1, timescale: CMTimeScale(wantedFrameRate ?? sourceFrameRate))
    let instruction = AVMutableVideoCompositionInstruction()
    instruction.timeRange = range
    let layer = AVMutableVideoCompositionLayerInstruction(assetTrack: composedVideo)
    let transform = videoTrack.preferredTransform.concatenating(
      CGAffineTransform(scaleX: scale, y: scale))
    // Moving the transformed picture so it sits at the origin, which is where
    // the renderer draws it.
    let transformed = CGRect(origin: .zero, size: natural).applying(transform)
    layer.setTransform(
      transform.concatenating(
        CGAffineTransform(translationX: -transformed.origin.x, y: -transformed.origin.y)),
      at: .zero)
    instruction.layerInstructions = [layer]
    videoComposition.instructions = [instruction]

    let output = FileManager.default.temporaryDirectory
      .appendingPathComponent("quvlox-\(UUID().uuidString).mp4")
    // H.265 needs its own export preset; everything else stays on the H.264
    // one, which is what every iPhone can play.
    let presetName = codec == "h265" ? AVAssetExportPresetHEVCHighestQuality
      : AVAssetExportPresetHighestQuality
    guard let export = AVAssetExportSession(asset: composition, presetName: presetName)
    else {
      result(FlutterError(code: "engineMissing", message: "No encoder is available.", details: nil))
      return
    }
    export.outputURL = output
    export.outputFileType = .mp4
    export.videoComposition = videoComposition
    export.shouldOptimizeForNetworkUse = true
    if let bitrate, bitrate > 0 {
      let seconds = CMTimeGetSeconds(asset.duration)
      if seconds.isFinite, seconds > 0 {
        export.fileLengthLimit = Int64(Double(bitrate) / 8 * seconds)
      }
    }

    session = export
    progressTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) {
      [weak self] _ in
      guard let self, let running = self.session else { return }
      self.channel.invokeMethod("progress", arguments: Double(running.progress))
    }

    export.exportAsynchronously { [weak self] in
      DispatchQueue.main.async {
        guard let self else { return }
        self.stopProgress()
        self.session = nil
        switch export.status {
        case .completed:
          let size =
            ((try? FileManager.default.attributesOfItem(atPath: output.path))?[.size]
              as? NSNumber)?.intValue ?? 0
          let originalSize =
            ((try? FileManager.default.attributesOfItem(atPath: source.path))?[.size]
              as? NSNumber)?.intValue ?? 0
          guard size > 0 else {
            result(
              FlutterError(code: "failed", message: "The result was empty.", details: nil))
            return
          }
          // The export can finish before the first timer tick, so the last
          // word on progress is said here rather than left to the timer.
          self.channel.invokeMethod("progress", arguments: 1.0)
          result([
            "path": output.path,
            "byteSize": size,
            "originalByteSize": originalSize,
            "width": Int(renderWidth),
            "height": Int(renderHeight),
          ])
        case .cancelled:
          try? FileManager.default.removeItem(at: output)
          result(
            FlutterError(code: "cancelled", message: "Stopped by the user.", details: nil))
        default:
          try? FileManager.default.removeItem(at: output)
          result(
            FlutterError(
              code: "failed", message: export.error?.localizedDescription ?? "The export failed.",
              details: nil))
        }
      }
    }
  }

  private func probe(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    guard let arguments = call.arguments as? [String: Any],
      let path = arguments["path"] as? String
    else {
      result(FlutterError(code: "unreadable", message: "No path was given.", details: nil))
      return
    }
    let asset = AVURLAsset(url: URL(fileURLWithPath: path))
    guard let track = asset.tracks(withMediaType: .video).first else {
      result(
        FlutterError(
          code: "unsupported", message: "No video track was found.", details: nil))
      return
    }

    let seconds = CMTimeGetSeconds(asset.duration)
    let durationMs = seconds.isFinite && seconds > 0 ? Int(seconds * 1000) : 0

    // The preferred transform is what turns a portrait recording upright.
    let natural = track.naturalSize.applying(track.preferredTransform)
    let width = Int(abs(natural.width).rounded())
    let height = Int(abs(natural.height).rounded())
    if width <= 0 || height <= 0 {
      result(
        FlutterError(
          code: "unsupported", message: "The video track has no size.", details: nil))
      return
    }

    let bitrate = track.estimatedDataRate > 0 ? Int(track.estimatedDataRate) : nil
    let hasAudio = !asset.tracks(withMediaType: .audio).isEmpty

    var reply: [String: Any] = [
      "durationMs": durationMs,
      "width": width,
      "height": height,
      "hasAudio": hasAudio,
    ]
    if let bitrate { reply["bitrate"] = bitrate }
    // The codec name is not reported: reading it means casting a
    // CFTypeRef that Swift 6 refuses to downcast conditionally, and a wrong
    // guess about a codec is worse than no name at all.
    result(reply)
  }
}

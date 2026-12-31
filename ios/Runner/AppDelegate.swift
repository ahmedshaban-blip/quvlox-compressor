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
      result(
        FlutterError(
          code: "engineMissing",
          message: "Video compression is not wired on iOS yet.",
          details: nil))
    case "cancel":
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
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
    if let codec = codecName(track) { reply["codec"] = codec }
    result(reply)
  }

  /// The readable name of the track's codec, when the system names it.
  private func codecName(_ track: AVAssetTrack) -> String? {
    guard let description = track.formatDescriptions.first as? CMFormatDescription else {
      return nil
    }
    let code = CMFormatDescriptionGetMediaSubType(description)
    switch code {
    case kCMVideoCodecType_H264: return "h264"
    case kCMVideoCodecType_HEVC: return "hevc"
    case kCMVideoCodecType_VP9: return "vp9"
    default: return nil
    }
  }
}

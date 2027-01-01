/// The browser engine, where there is a browser to run it in.
library;

export 'web_video_engine_stub.dart'
    if (dart.library.js_interop) 'web_video_engine_web.dart';

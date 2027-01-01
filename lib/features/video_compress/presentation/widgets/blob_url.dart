/// Blob URLs for the browser, and nothing where there is no browser.
library;

export 'blob_url_stub.dart' if (dart.library.js_interop) 'blob_url_web.dart';

import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// A blob URL, which is how the browser is handed bytes it can play.
String createBlobUrl(Uint8List bytes) {
  final web.Blob blob = web.Blob(
    <JSAny>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'video/mp4'),
  );
  return web.URL.createObjectURL(blob);
}

void revokeBlobUrl(String url) => web.URL.revokeObjectURL(url);

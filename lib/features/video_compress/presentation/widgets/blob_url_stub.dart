import 'dart:typed_data';

/// No browser here: there is nothing to hand a URL to.
String createBlobUrl(Uint8List bytes) => '';

void revokeBlobUrl(String url) {}

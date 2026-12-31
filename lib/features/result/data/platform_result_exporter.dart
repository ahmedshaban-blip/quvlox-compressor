import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/services/result_exporter.dart';

/// Save and share through the platform's own dialogs.
class PlatformResultExporter implements ResultExporter {
  const PlatformResultExporter();

  @override
  Future<SaveOutcome> save({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    final Uri? location = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    );
    if (location != null) return SaveOutcome.saved;
    // On the web the "save" is a browser download: there is no dialog to
    // cancel and the plugin reports no location, so a call that returned
    // without throwing means the download started.
    return kIsWeb ? SaveOutcome.saved : SaveOutcome.cancelled;
  }

  @override
  Future<bool> share({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    final ShareResult result = await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[
          XFile.fromData(bytes, mimeType: mimeType, name: fileName),
        ],
      ),
    );
    return result.status == ShareResultStatus.success;
  }
}

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/features/result/domain/services/result_exporter.dart';
import 'package:quvlox_compressor/features/result/presentation/logic/result_export_cubit.dart';
import 'package:quvlox_compressor/features/result/presentation/logic/result_export_state.dart';

import '../../support/fake_result_exporter.dart';

void main() {
  final Uint8List bytes = Uint8List(16);
  const String name = 'photo-compressed.jpg';
  const String mime = 'image/jpeg';

  test('starts idle', () {
    expect(
      ResultExportCubit(FakeResultExporter()).state,
      isA<ResultExportIdle>(),
    );
  });

  test(
    'a save that lands reports saved, and names the file properly',
    () async {
      final FakeResultExporter exporter = FakeResultExporter();
      final ResultExportCubit cubit = ResultExportCubit(exporter);

      await cubit.save(bytes: bytes, fileName: name, mimeType: mime);

      expect(cubit.state, isA<ResultExportSaved>());
      expect(exporter.lastFileName, name);
      expect(exporter.lastMimeType, mime);
    },
  );

  test('a cancelled save dialog is quiet, not an error', () async {
    final ResultExportCubit cubit = ResultExportCubit(
      FakeResultExporter(saveOutcome: SaveOutcome.cancelled),
    );
    await cubit.save(bytes: bytes, fileName: name, mimeType: mime);
    expect(cubit.state, isA<ResultExportIdle>());
  });

  test('a save that throws is reported as a save failure', () async {
    final ResultExportCubit cubit = ResultExportCubit(
      FakeResultExporter(throwOnSave: true),
    );
    await cubit.save(bytes: bytes, fileName: name, mimeType: mime);

    final ResultExportFailed failed = cubit.state as ResultExportFailed;
    expect(failed.saving, isTrue);
  });

  test('a refused gallery permission comes back as its own state', () async {
    final ResultExportCubit cubit = ResultExportCubit(
      FakeResultExporter(saveOutcome: SaveOutcome.permissionDenied),
    );
    await cubit.save(bytes: bytes, fileName: name, mimeType: mime);
    expect(cubit.state, isA<ResultExportDenied>());
  });

  test(
    'a save that fails without permission comes back as a save failure',
    () async {
      final ResultExportCubit cubit = ResultExportCubit(
        FakeResultExporter(saveOutcome: SaveOutcome.failed),
      );
      await cubit.save(bytes: bytes, fileName: name, mimeType: mime);
      final ResultExportFailed failed = cubit.state as ResultExportFailed;
      expect(failed.saving, isTrue);
    },
  );

  test('a share that goes through reports saved', () async {
    final ResultExportCubit cubit = ResultExportCubit(FakeResultExporter());
    await cubit.share(bytes: bytes, fileName: name, mimeType: mime);
    expect(cubit.state, isA<ResultExportSaved>());
  });

  test('a dismissed share sheet is quiet', () async {
    final ResultExportCubit cubit = ResultExportCubit(
      FakeResultExporter(shareReturns: false),
    );
    await cubit.share(bytes: bytes, fileName: name, mimeType: mime);
    expect(cubit.state, isA<ResultExportIdle>());
  });

  test('a share that throws is reported as a share failure', () async {
    final ResultExportCubit cubit = ResultExportCubit(
      FakeResultExporter(throwOnShare: true),
    );
    await cubit.share(bytes: bytes, fileName: name, mimeType: mime);

    final ResultExportFailed failed = cubit.state as ResultExportFailed;
    expect(failed.saving, isFalse);
  });

  test('nothing is emitted after the cubit is closed', () async {
    final ResultExportCubit cubit = ResultExportCubit(FakeResultExporter());
    await cubit.close();
    await cubit.save(bytes: bytes, fileName: name, mimeType: mime);
    expect(cubit.state, isA<ResultExportIdle>());
  });
}

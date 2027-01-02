import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/core/widgets/image_comparison.dart';
import 'package:quvlox_compressor/features/batch/presentation/logic/batch_cubit.dart';
import 'package:quvlox_compressor/features/batch/presentation/logic/batch_export_cubit.dart';
import 'package:quvlox_compressor/features/batch/presentation/screens/batch_screen.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compressed_image.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_failure.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_format.dart';
import 'package:quvlox_compressor/features/image_compress/domain/services/image_compressor.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';

import 'batch_export_cubit_test.dart' show FakeBatchResultExporter;

Finder textIgnoringIsolates(String expected) => find.byWidgetPredicate(
  (Widget widget) =>
      widget is Text &&
      (widget.data ?? '')
          .replaceAll('\u2066', '')
          .replaceAll('\u2069', '')
          .contains(expected),
);

Uint8List _samplePng() {
  final img.Image image = img.Image(width: 10, height: 10)
    ..clear(img.ColorRgb8(10, 120, 200));
  return Uint8List.fromList(img.encodePng(image));
}

class _RealBytesCompressor implements ImageCompressor {
  _RealBytesCompressor({this.failOn = const <String>{}});

  final Set<String> failOn;
  final Uint8List _png = _samplePng();

  @override
  Future<CompressedImage> compress({
    required CompressionSource source,
    required ImageCompressionSettings settings,
  }) async {
    if (failOn.contains(source.fileName)) {
      throw const CompressionFailure(CompressionFailureCode.undecodable);
    }
    return CompressedImage(
      bytes: _png,
      width: 10,
      height: 10,
      format: ImageFormat.png,
      originalByteSize: source.byteSize,
    );
  }
}

void main() {
  final Uint8List pngBytes = _samplePng();

  CompressionSource file(String name) =>
      CompressionSource(bytes: pngBytes, fileName: name);

  Future<FakeBatchResultExporter> pumpBatch(
    WidgetTester tester, {
    required Set<String> failOn,
    required List<String> names,
    AppLanguage language = AppLanguage.arabic,
  }) async {
    final BatchCubit cubit = BatchCubit(_RealBytesCompressor(failOn: failOn));
    final FakeBatchResultExporter exporter = FakeBatchResultExporter();
    final BatchExportCubit exportCubit = BatchExportCubit(exporter);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: Locale(language.code),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<BatchCubit>.value(value: cubit),
            BlocProvider<BatchExportCubit>.value(value: exportCubit),
          ],
          child: const BatchScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await cubit.start(
      sources: <CompressionSource>[for (final String n in names) file(n)],
      settings: const ImageCompressionSettings(),
    );
    await tester.pumpAndSettle();
    return exporter;
  }

  testWidgets('Arabic: every file is listed with summary and save all button', (
    WidgetTester tester,
  ) async {
    final FakeBatchResultExporter exporter = await pumpBatch(
      tester,
      failOn: <String>{'b.png'},
      names: <String>['a.png', 'b.png', 'c.png'],
    );

    expect(find.text('a.png'), findsOneWidget);
    expect(find.text('b.png'), findsOneWidget);
    expect(find.text('c.png'), findsOneWidget);
    expect(find.text('تعذرت قراءة هذا الملف كصورة.'), findsOneWidget);
    expect(textIgnoringIsolates('2 تم'), findsOneWidget);
    expect(textIgnoringIsolates('1 فشل'), findsOneWidget);
    expect(textIgnoringIsolates('تم توفير'), findsOneWidget);
    expect(textIgnoringIsolates('حفظ الكل (2)'), findsOneWidget);

    await tester.tap(textIgnoringIsolates('حفظ الكل (2)'));
    await tester.pumpAndSettle();
    expect(exporter.savedFiles.length, 2);
  });

  testWidgets('English: tapping a done item opens before/after comparison', (
    WidgetTester tester,
  ) async {
    await pumpBatch(
      tester,
      failOn: <String>{},
      names: <String>['a.png', 'b.png'],
      language: AppLanguage.english,
    );

    expect(find.text('Compress a batch'), findsOneWidget);
    expect(textIgnoringIsolates('2 Done'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Compress a batch'))),
      TextDirection.ltr,
    );

    await tester.tap(find.text('a.png'));
    await tester.pumpAndSettle();
    expect(find.byType(ImageComparison), findsOneWidget);
    expect(find.text('Before & after'), findsOneWidget);
  });
}

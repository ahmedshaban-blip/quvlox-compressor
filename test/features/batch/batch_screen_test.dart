import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/features/batch/presentation/logic/batch_cubit.dart';
import 'package:quvlox_compressor/features/batch/presentation/screens/batch_screen.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';

import 'batch_cubit_test.dart' show ScriptedCompressor;

/// Matches a text widget after dropping the invisible marks that keep numbers
/// reading left to right inside Arabic.
Finder textIgnoringIsolates(String expected) => find.byWidgetPredicate(
  (Widget widget) =>
      widget is Text &&
      (widget.data ?? '')
          .replaceAll('\u2066', '')
          .replaceAll('\u2069', '')
          .contains(expected),
);

/// The queue screen: the files, where each one got to, and what the whole
/// queue saved.
void main() {
  CompressionSource file(String name) =>
      CompressionSource(bytes: Uint8List(400), fileName: name);

  Future<BatchCubit> pumpBatch(
    WidgetTester tester, {
    required Set<String> failOn,
    required List<String> names,
    AppLanguage language = AppLanguage.arabic,
  }) async {
    final BatchCubit cubit = BatchCubit(ScriptedCompressor(failOn: failOn));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: Locale(language.code),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<BatchCubit>.value(
          value: cubit,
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
    return cubit;
  }

  testWidgets('Arabic: every file is listed with what became of it', (
    WidgetTester tester,
  ) async {
    await pumpBatch(
      tester,
      failOn: <String>{'b.png'},
      names: <String>['a.png', 'b.png', 'c.png'],
    );

    expect(find.text('a.png'), findsOneWidget);
    expect(find.text('b.png'), findsOneWidget);
    expect(find.text('c.png'), findsOneWidget);
    // Two done, one failed, and the batch still reached its end.
    expect(find.text('تم'), findsNWidgets(2));
    expect(find.text('فشل'), findsOneWidget);
    expect(textIgnoringIsolates('2 تم · 1 فشل'), findsOneWidget);
    expect(textIgnoringIsolates('تم توفير'), findsOneWidget);
  });

  testWidgets('English: the same queue, left to right', (
    WidgetTester tester,
  ) async {
    await pumpBatch(
      tester,
      failOn: <String>{},
      names: <String>['a.png', 'b.png'],
      language: AppLanguage.english,
    );

    expect(find.text('Compress a batch'), findsOneWidget);
    expect(textIgnoringIsolates('2 done · 0 failed'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Compress a batch'))),
      TextDirection.ltr,
    );
  });
}

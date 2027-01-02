import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quvlox_compressor/core/theme/app_theme.dart';
import 'package:quvlox_compressor/features/batch/domain/entities/batch_item.dart';
import 'package:quvlox_compressor/features/batch/presentation/logic/batch_cubit.dart';
import 'package:quvlox_compressor/features/batch/presentation/logic/batch_export_cubit.dart';
import 'package:quvlox_compressor/features/batch/presentation/logic/batch_state.dart';
import 'package:quvlox_compressor/features/batch/presentation/screens/batch_screen.dart';
import 'package:quvlox_compressor/features/image_compress/data/dart_image_compressor.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compressed_image.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_failure.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/compression_source.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_compression_settings.dart';
import 'package:quvlox_compressor/features/image_compress/domain/entities/image_format.dart';
import 'package:quvlox_compressor/features/image_compress/domain/services/image_compressor.dart';
import 'package:quvlox_compressor/features/settings/domain/entities/app_language.dart';
import 'package:quvlox_compressor/l10n/generated/app_localizations.dart';

import 'batch_export_cubit_test.dart' show FakeBatchResultExporter;

/// An engine that answers immediately except for the one file it is told to
/// hold, which lets a test stop the queue in the middle.
class HoldingCompressor implements ImageCompressor {
  HoldingCompressor({required this.hold});

  final String hold;
  final Completer<void> gate = Completer<void>();

  @override
  Future<CompressedImage> compress({
    required CompressionSource source,
    required ImageCompressionSettings settings,
  }) async {
    if (source.fileName == hold) await gate.future;
    return CompressedImage(
      bytes: Uint8List(100),
      width: 10,
      height: 10,
      format: ImageFormat.jpeg,
      originalByteSize: source.byteSize,
    );
  }
}

void main() {
  CompressionSource file(String name, [int size = 400]) =>
      CompressionSource(bytes: Uint8List(size), fileName: name);

  group('the queue under pressure', () {
    test('cancelling keeps what is already done and stops the rest', () async {
      final HoldingCompressor engine = HoldingCompressor(hold: 'b.png');
      final BatchCubit cubit = BatchCubit(engine);
      addTearDown(cubit.close);

      final Future<void> run = cubit.start(
        sources: <CompressionSource>[
          file('a.png'),
          file('b.png'),
          file('c.png'),
        ],
        settings: const ImageCompressionSettings(),
      );

      // a.png is finished, b.png is in flight.
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<BatchRunning>());
      cubit.cancel();
      engine.gate.complete();
      await run;

      final BatchCancelled state = cubit.state as BatchCancelled;
      expect(state.items.first.status, BatchItemStatus.done);
      expect(state.items.last.status, BatchItemStatus.cancelled);
      expect(state.items.last.source.fileName, 'c.png');
    });

    test('a long queue still finishes, in order', () async {
      final BatchCubit cubit = BatchCubit(_ImmediateCompressor());
      addTearDown(cubit.close);

      await cubit.start(
        sources: <CompressionSource>[
          for (int i = 0; i < 60; i++) file('shot$i.jpg'),
        ],
        settings: const ImageCompressionSettings(),
      );

      final BatchFinished state = cubit.state as BatchFinished;
      expect(state.items.length, 60);
      expect(state.items.every((BatchItem i) => i.isFinished), isTrue);
      expect(state.items.first.source.fileName, 'shot0.jpg');
      expect(state.items.last.source.fileName, 'shot59.jpg');
    });
  });

  group('a file that is not an image', () {
    test('is reported as unreadable rather than crashing', () async {
      final DartImageCompressor engine = const DartImageCompressor();
      await expectLater(
        engine.compress(
          source: CompressionSource(
            bytes: Uint8List.fromList(<int>[1, 2, 3, 4, 5]),
            fileName: 'notes.jpg',
          ),
          settings: const ImageCompressionSettings(),
        ),
        throwsA(
          isA<CompressionFailure>().having(
            (CompressionFailure f) => f.code,
            'code',
            CompressionFailureCode.undecodable,
          ),
        ),
      );
    });

    test('an empty file says so', () async {
      final DartImageCompressor engine = const DartImageCompressor();
      await expectLater(
        engine.compress(
          source: CompressionSource(bytes: Uint8List(0), fileName: 'empty.jpg'),
          settings: const ImageCompressionSettings(),
        ),
        throwsA(
          isA<CompressionFailure>().having(
            (CompressionFailure f) => f.code,
            'code',
            CompressionFailureCode.emptySource,
          ),
        ),
      );
    });
  });

  testWidgets('Arabic at double text size still lays out without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final BatchCubit cubit = BatchCubit(_ImmediateCompressor());
    final BatchExportCubit exportCubit = BatchExportCubit(
      FakeBatchResultExporter(),
    );
    addTearDown(cubit.close);
    addTearDown(exportCubit.close);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('ar'),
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
      ),
    );
    await tester.pumpAndSettle();
    await cubit.start(
      sources: <CompressionSource>[file('a.png'), file('b.png')],
      settings: const ImageCompressionSettings(),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('a.png'), findsOneWidget);
    expect(AppLanguage.arabic.code, 'ar');
  });
}

class _ImmediateCompressor implements ImageCompressor {
  @override
  Future<CompressedImage> compress({
    required CompressionSource source,
    required ImageCompressionSettings settings,
  }) async {
    return CompressedImage(
      bytes: Uint8List(100),
      width: 10,
      height: 10,
      format: ImageFormat.jpeg,
      originalByteSize: source.byteSize,
    );
  }
}

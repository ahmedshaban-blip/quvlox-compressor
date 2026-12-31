import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/compressed_image.dart';
import '../../domain/entities/compression_failure.dart';
import '../../domain/entities/compression_source.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../logic/image_compress_cubit.dart';
import '../logic/image_compress_state.dart';
import '../widgets/compress_controls.dart';
import '../widgets/compress_failure_view.dart';
import '../widgets/compress_result_view.dart';
import '../widgets/compressing_view.dart';

/// One image: choose the settings, run them, see what came out.
class CompressScreen extends StatelessWidget {
  const CompressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        surfaceTintColor: context.colors.background,
        title: Text(
          l10n.compressTitle,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: context.colors.textPrimary),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: BlocBuilder<ImageCompressCubit, ImageCompressState>(
            builder: (BuildContext context, ImageCompressState state) {
              return switch (state) {
                ImageCompressIdle() => const SizedBox.shrink(),
                ImageCompressReady(:final ImageCompressionSettings settings) =>
                  CompressControls(settings: settings),
                ImageCompressRunning() => const CompressingView(),
                ImageCompressDone(
                  :final CompressionSource source,
                  :final CompressedImage result,
                ) =>
                  CompressResultView(source: source, result: result),
                ImageCompressFailed(:final CompressionFailureCode code) =>
                  CompressFailureView(code: code),
              };
            },
          ),
        ),
      ),
    );
  }
}

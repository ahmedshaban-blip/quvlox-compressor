import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../history/domain/entities/history_entry.dart';
import '../../../history/presentation/logic/history_cubit.dart';
import '../../domain/entities/compressed_image.dart';
import '../../domain/entities/compression_failure.dart';
import '../../domain/entities/compression_source.dart';
import '../../domain/entities/image_compression_settings.dart';
import '../../domain/entities/source_image_info.dart';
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
        title: BlocBuilder<ImageCompressCubit, ImageCompressState>(
          buildWhen: (ImageCompressState previous, ImageCompressState next) =>
              (previous is ImageCompressDone) != (next is ImageCompressDone),
          builder: (BuildContext context, ImageCompressState state) {
            return Text(
              state is ImageCompressDone
                  ? l10n.resultTitle
                  : l10n.compressTitle,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: context.colors.textPrimary),
            );
          },
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: context.colors.borderSubtle,
          ),
        ),
      ),
      body: SafeArea(
        child: BlocListener<ImageCompressCubit, ImageCompressState>(
          listenWhen: (ImageCompressState previous, ImageCompressState next) =>
              next is ImageCompressDone && previous is! ImageCompressDone,
          listener: (BuildContext context, ImageCompressState state) {
            if (state is! ImageCompressDone) return;
            context.read<HistoryCubit>().record(
              HistoryEntry(
                fileName: state.source.fileName,
                originalBytes: state.source.byteSize,
                resultBytes: state.result.byteSize,
                width: state.result.width,
                height: state.result.height,
                createdAt: DateTime.now(),
              ),
            );
          },
          child: BlocBuilder<ImageCompressCubit, ImageCompressState>(
            builder: (BuildContext context, ImageCompressState state) {
              return switch (state) {
                ImageCompressIdle() => const SizedBox.shrink(),
                ImageCompressReady(
                  :final CompressionSource source,
                  :final ImageCompressionSettings settings,
                  :final SourceImageInfo? info,
                ) =>
                  CompressControls(
                    source: source,
                    settings: settings,
                    info: info,
                  ),
                ImageCompressRunning(
                  :final CompressionSource source,
                  :final ImageCompressionSettings settings,
                ) =>
                  CompressingView(
                    source: source,
                    settings: settings,
                    onCancel: () => Navigator.of(context).maybePop(),
                  ),
                ImageCompressDone(
                  :final CompressionSource source,
                  :final CompressedImage result,
                ) =>
                  CompressResultView(source: source, result: result),
                ImageCompressFailed(:final CompressionFailureCode code) =>
                  _CenteredScrollBody(child: CompressFailureView(code: code)),
              };
            },
          ),
        ),
      ),
    );
  }
}

class _CenteredScrollBody extends StatelessWidget {
  const _CenteredScrollBody({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: child,
        ),
      ),
    );
  }
}

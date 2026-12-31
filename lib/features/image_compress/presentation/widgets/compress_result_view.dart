import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/compressed_image.dart';
import '../logic/image_compress_cubit.dart';
import 'size_line.dart';

/// What came out: the two sizes, the share that is gone, and the way back.
class CompressResultView extends StatelessWidget {
  const CompressResultView({super.key, required this.result});

  final CompressedImage result;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int percent = (result.savedFraction * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.resultSaved(percent),
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: context.colors.primary),
        ),
        const SizedBox(height: AppSpacing.md),
        SizeLine(label: l10n.beforeLabel, bytes: result.originalByteSize),
        SizeLine(label: l10n.afterLabel, bytes: result.byteSize),
        const SizedBox(height: AppSpacing.lg),
        Text(
          '${result.width} × ${result.height}',
          // Dimensions are a left-to-right run: in an Arabic paragraph the
          // bidi algorithm would otherwise print them reversed.
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton(
          onPressed: context.read<ImageCompressCubit>().reset,
          child: Text(l10n.compressAnother),
        ),
      ],
    );
  }
}

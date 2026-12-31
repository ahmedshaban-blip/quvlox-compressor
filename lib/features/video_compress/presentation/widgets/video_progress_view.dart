import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../logic/video_compress_cubit.dart';

/// How far along the engine is, and the way to stop it.
class VideoProgressView extends StatelessWidget {
  const VideoProgressView({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.videoWorking,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        LinearProgressIndicator(value: progress, minHeight: 6),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${(progress * 100).round()}%',
          // A percentage is a left-to-right run.
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton(
          onPressed: context.read<VideoCompressCubit>().cancel,
          child: Text(l10n.videoCancel),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../logic/video_compress_cubit.dart';

/// Centered, calm progress state matching the image flow: video emblem, bold
/// status headline (no mention of device/cloud), rounded single-tone progress
/// bar, percentage pill, and bottom-anchored Cancel button.
class VideoProgressView extends StatelessWidget {
  const VideoProgressView({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int percent = (progress * 100).round().clamp(0, 100);

    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            children: <Widget>[
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: context.colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppRadii.large),
                  border: Border.all(color: context.colors.borderSubtle),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: BorderRadius.circular(AppRadii.large),
                        border: Border.all(color: context.colors.borderSubtle),
                      ),
                      child: Icon(
                        Icons.movie_creation_outlined,
                        size: 36,
                        color: context.colors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.videoWorking,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        color: context.colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.videoWorkingHint,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.small),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        color: context.colors.primary,
                        backgroundColor: context.colors.disabledBackground,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: BorderRadius.circular(AppRadii.small),
                        border: Border.all(color: context.colors.borderSubtle),
                      ),
                      child: Text(
                        isolateLtr('$percent%'),
                        style: textTheme.labelLarge?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: context.read<VideoCompressCubit>().cancel,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.medium),
                    ),
                    side: BorderSide(color: context.colors.borderSubtle),
                    foregroundColor: context.colors.textPrimary,
                  ),
                  child: Text(l10n.videoCancel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

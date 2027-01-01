import 'package:material_ui/material_ui.dart';

import '../../../../core/format/ltr_isolate.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/video_compression_settings.dart';
import '../../domain/entities/video_options.dart';
import 'video_option_tile.dart';
import 'video_section_card.dart';

/// Collapsible advanced options card keeping the default phone viewport clean
/// while giving balanced grids for resolution (3×2), shape, fps, codec, audio.
class VideoOptionsPanel extends StatefulWidget {
  const VideoOptionsPanel({
    super.key,
    required this.settings,
    required this.onChanged,
    this.initiallyExpanded = false,
  });

  final VideoCompressionSettings settings;
  final ValueChanged<VideoCompressionSettings> onChanged;
  final bool initiallyExpanded;

  @override
  State<VideoOptionsPanel> createState() => _VideoOptionsPanelState();
}

class _VideoOptionsPanelState extends State<VideoOptionsPanel> {
  late bool _expanded = widget.initiallyExpanded;

  void _apply(VideoOptions options) =>
      widget.onChanged(widget.settings.copyWith(options: options));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final VideoOptions options = widget.settings.options;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return VideoSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(AppSpacing.xs),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: AppSpacing.xxs,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.videoOptionsTitle,
                          style: textTheme.titleSmall?.copyWith(
                            color: context.colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.videoOptionsHint,
                          style: textTheme.bodySmall?.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: context.colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Divider(color: context.colors.borderSubtle, height: 1),
            const SizedBox(height: AppSpacing.md),
            _SubLabel(
              title: l10n.videoResolutionLabel,
              hint: l10n.videoResolutionHint,
            ),
            _Grid3(
              items: VideoResolution.values,
              selected: options.resolution,
              labelFor: (VideoResolution v) => switch (v) {
                VideoResolution.original => l10n.resolutionOriginal,
                VideoResolution.p1080 => isolateLtr('1080p'),
                VideoResolution.p720 => isolateLtr('720p'),
                VideoResolution.p480 => isolateLtr('480p'),
                VideoResolution.p360 => isolateLtr('360p'),
                VideoResolution.custom => l10n.resolutionCustom,
              },
              onChanged: (VideoResolution v) =>
                  _apply(options.copyWith(resolution: v)),
            ),
            const SizedBox(height: AppSpacing.md),
            _SubLabel(title: l10n.videoShapeLabel),
            _HorizontalPills<VideoAspectRatio>(
              items: VideoAspectRatio.values,
              selected: options.aspectRatio,
              labelFor: (VideoAspectRatio v) => switch (v) {
                VideoAspectRatio.original => l10n.shapeOriginal,
                VideoAspectRatio.r16x9 => isolateLtr('16:9'),
                VideoAspectRatio.r9x16 => isolateLtr('9:16'),
                VideoAspectRatio.r1x1 => isolateLtr('1:1'),
                VideoAspectRatio.r4x5 => isolateLtr('4:5'),
              },
              onChanged: (VideoAspectRatio v) =>
                  _apply(options.copyWith(aspectRatio: v)),
            ),
            if (options.aspectRatio != VideoAspectRatio.original) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              _SubLabel(title: l10n.videoFitLabel),
              _RowEqual<AspectMode>(
                items: AspectMode.values,
                selected: options.aspectMode,
                labelFor: (AspectMode v) =>
                    v == AspectMode.crop ? l10n.videoFitCrop : l10n.videoFitPad,
                onChanged: (AspectMode v) =>
                    _apply(options.copyWith(aspectMode: v)),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            _SubLabel(title: l10n.videoFrameRateLabel),
            _RowEqual<VideoFrameRate>(
              items: VideoFrameRate.values,
              selected: options.frameRate,
              labelFor: (VideoFrameRate v) => switch (v) {
                VideoFrameRate.original => l10n.frameRateOriginal,
                VideoFrameRate.fps60 => isolateLtr('60'),
                VideoFrameRate.fps30 => isolateLtr('30'),
                VideoFrameRate.fps24 => isolateLtr('24'),
              },
              onChanged: (VideoFrameRate v) =>
                  _apply(options.copyWith(frameRate: v)),
            ),
            const SizedBox(height: AppSpacing.md),
            _SubLabel(
              title: l10n.videoCodecLabel,
              hint: options.codec == VideoCodec.h264
                  ? l10n.videoCodecHintH264
                  : l10n.videoCodecHintH265,
            ),
            _RowEqual<VideoCodec>(
              items: VideoCodec.values,
              selected: options.codec,
              labelFor: (VideoCodec v) =>
                  isolateLtr(v == VideoCodec.h264 ? 'H.264' : 'H.265'),
              onChanged: (VideoCodec v) => _apply(options.copyWith(codec: v)),
            ),
            const SizedBox(height: AppSpacing.md),
            _SubLabel(title: l10n.videoAudioLabel),
            _RowEqual<AudioOption>(
              items: AudioOption.values,
              selected: options.audio,
              labelFor: (AudioOption v) => switch (v) {
                AudioOption.keep => l10n.audioKeep,
                AudioOption.reduce => l10n.audioReduce,
                AudioOption.remove => l10n.audioRemove,
              },
              onChanged: (AudioOption v) => _apply(options.copyWith(audio: v)),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubLabel extends StatelessWidget {
  const _SubLabel({required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: textTheme.labelLarge?.copyWith(
              color: context.colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (hint != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              hint!,
              style: textTheme.bodySmall?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RowEqual<T> extends StatelessWidget {
  const _RowEqual({
    required this.items,
    required this.selected,
    required this.labelFor,
    required this.onChanged,
  });

  final List<T> items;
  final T selected;
  final String Function(T) labelFor;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: VideoOptionTile(
              label: labelFor(items[i]),
              selected: items[i] == selected,
              onTap: () => onChanged(items[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _Grid3<T> extends StatelessWidget {
  const _Grid3({
    required this.items,
    required this.selected,
    required this.labelFor,
    required this.onChanged,
  });

  final List<T> items;
  final T selected;
  final String Function(T) labelFor;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _RowEqual<T>(
          items: items.sublist(0, 3),
          selected: selected,
          labelFor: labelFor,
          onChanged: onChanged,
        ),
        const SizedBox(height: AppSpacing.xs),
        _RowEqual<T>(
          items: items.sublist(3),
          selected: selected,
          labelFor: labelFor,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _HorizontalPills<T> extends StatelessWidget {
  const _HorizontalPills({
    required this.items,
    required this.selected,
    required this.labelFor,
    required this.onChanged,
  });

  final List<T> items;
  final T selected;
  final String Function(T) labelFor;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: AppSpacing.xxs),
          Expanded(
            child: VideoOptionTile(
              label: labelFor(items[i]),
              selected: items[i] == selected,
              onTap: () => onChanged(items[i]),
            ),
          ),
        ],
      ],
    );
  }
}

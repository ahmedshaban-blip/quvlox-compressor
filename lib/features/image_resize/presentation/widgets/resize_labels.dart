import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/resize_failure.dart';
import '../../domain/entities/resize_options.dart';
import '../../domain/entities/social_resize_preset.dart';

String resizePlatformLabel(
  AppLocalizations l10n,
  SocialResizePlatform platform,
) {
  return switch (platform) {
    SocialResizePlatform.instagram => l10n.resizePlatformInstagram,
    SocialResizePlatform.facebook => l10n.resizePlatformFacebook,
    SocialResizePlatform.x => l10n.resizePlatformX,
    SocialResizePlatform.youtube => l10n.resizePlatformYouTube,
    SocialResizePlatform.linkedIn => l10n.resizePlatformLinkedIn,
    SocialResizePlatform.custom => l10n.resizePlatformCustom,
  };
}

String resizePresetLabel(
  AppLocalizations l10n,
  SocialResizePresetLabel label,
) {
  return switch (label) {
    SocialResizePresetLabel.square => l10n.resizePresetSquare,
    SocialResizePresetLabel.portrait => l10n.resizePresetPortrait,
    SocialResizePresetLabel.storyReels => l10n.resizePresetStoryReels,
    SocialResizePresetLabel.post => l10n.resizePresetPost,
    SocialResizePresetLabel.cover => l10n.resizePresetCover,
    SocialResizePresetLabel.story => l10n.resizePresetStory,
    SocialResizePresetLabel.header => l10n.resizePresetHeader,
    SocialResizePresetLabel.thumbnail => l10n.resizePresetThumbnail,
    SocialResizePresetLabel.channelBanner => l10n.resizePresetChannelBanner,
    SocialResizePresetLabel.banner => l10n.resizePresetBanner,
    SocialResizePresetLabel.profile => l10n.resizePresetProfile,
  };
}

String resizeFormatLabel(
  AppLocalizations l10n,
  ResizeOutputFormat format,
) {
  return switch (format) {
    ResizeOutputFormat.jpeg => l10n.resizeFormatJpeg,
    ResizeOutputFormat.png => l10n.resizeFormatPng,
    ResizeOutputFormat.webp => l10n.resizeFormatWebp,
    ResizeOutputFormat.sameAsOriginal => l10n.resizeFormatSameAsOriginal,
  };
}

String resizeFailureMessage(AppLocalizations l10n, ResizeFailureCode code) {
  return switch (code) {
    ResizeFailureCode.emptySource => l10n.resizeFailureEmpty,
    ResizeFailureCode.tooLarge => l10n.resizeFailureTooLarge,
    ResizeFailureCode.undecodable => l10n.resizeFailureUndecodable,
    ResizeFailureCode.invalidDimensions => l10n.resizeFailureInvalidDimensions,
    ResizeFailureCode.unsupportedFormat => l10n.resizeFailureUnsupportedFormat,
  };
}

String resizeFitModeLabel(AppLocalizations l10n, ResizeFitMode mode) {
  return switch (mode) {
    ResizeFitMode.crop => l10n.resizeFitCrop,
    ResizeFitMode.pad => l10n.resizeFitPad,
    ResizeFitMode.stretch => l10n.resizeFitStretch,
  };
}

String resizeBackgroundLabel(
  AppLocalizations l10n,
  ResizePadBackground background,
) {
  return switch (background) {
    ResizePadBackground.white => l10n.resizeBackgroundWhite,
    ResizePadBackground.black => l10n.resizeBackgroundBlack,
    ResizePadBackground.transparent => l10n.resizeBackgroundTransparent,
  };
}

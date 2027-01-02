// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Quvlox Compressor';

  @override
  String get homeHeadline => 'اضغط فيديو أو صورة';

  @override
  String get homeBody => 'حجم أصغر مع الحفاظ على جودة صورك وفيديوهاتك.';

  @override
  String get homeOfflineBadge => 'يعمل بدون إنترنت';

  @override
  String get homePrivacyNote => 'لا يتم رفع أي ملفات خارج جهازك.';

  @override
  String get homeActionsLabel => 'ابدأ بالضغط';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navHistory => 'السجل';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeModeLabel => 'الثيم';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get pickImageCta => 'اختر صورة';

  @override
  String get pickImageHint => 'تقليص الحجم مع مقارنة قبل وبعد';

  @override
  String get pickImageFormats => 'JPEG,PNG,WebP';

  @override
  String get pickingFile => 'لحظة…';

  @override
  String get compressTitle => 'ضغط الصورة';

  @override
  String get resultTitle => 'نتيجة الضغط';

  @override
  String get qualityLabel => 'جودة الضغط';

  @override
  String get qualityLowHint => 'أصغر حجم';

  @override
  String get qualityHighHint => 'أفضل جودة';

  @override
  String get maxSizeLabel => 'أبعاد الصورة';

  @override
  String get maxSizeHint =>
      'تغيّر الطول والعرض بالبكسل لتقليل حجم الملف أيضًا.';

  @override
  String get sizeOriginal => 'الأصلي';

  @override
  String get formatLabel => 'صيغة الحفظ';

  @override
  String get formatHintJpeg => 'الأصغر للصور الفوتوغرافية (بدون خلفية شفافة).';

  @override
  String get formatHintPng => 'تحفظ الجودة كاملة وتدعم الشفافية، وحجمها أكبر.';

  @override
  String get formatHintWebp => 'صيغة حديثة تجمع بين حجم أصغر وجودة عالية.';

  @override
  String get formatHintSame => 'تُبقي الصورة بنفس صيغتها الأصلية.';

  @override
  String get estimateLabel => 'الحجم المتوقع';

  @override
  String get estimateUnchanged => 'قد لا يصغر الملف أكثر من حجمه الأصلي.';

  @override
  String get upscaleHint =>
      'الخيارات الأكبر من أبعاد الصورة الأصلية معطّلة تلقائيًا.';

  @override
  String get compressAction => 'اضغط الصورة';

  @override
  String get compressing => 'جاري ضغط الصورة…';

  @override
  String get compressingHint =>
      'يتم الآن تحسين الجودة وتقليل الحجم، قد يستغرق ذلك لحظات.';

  @override
  String get compressCancel => 'إلغاء';

  @override
  String resultSaved(String percent) {
    return 'تم توفير $percent';
  }

  @override
  String get beforeLabel => 'قبل';

  @override
  String get afterLabel => 'بعد';

  @override
  String get compressAnother => 'صورة أخرى';

  @override
  String get failureUndecodable => 'الملف ده مش صورة نقدر نقراها.';

  @override
  String get failureEmpty => 'الملف فاضي.';

  @override
  String get failureTooLarge => 'الملف أكبر من اللازم.';

  @override
  String get failurePickUnreadable => 'مقدرناش نقرا الملف ده.';

  @override
  String get saveAction => 'احفظ';

  @override
  String get shareAction => 'شارك';

  @override
  String get savedLabel => 'تم الحفظ في المعرض';

  @override
  String get savingFile => 'جاري الحفظ…';

  @override
  String get saveFailedLabel => 'تعذّر حفظ الملف.';

  @override
  String get shareFailedLabel => 'المشاركة غير متاحة حاليًا.';

  @override
  String get historyTitle => 'السجل';

  @override
  String get historyEmpty => 'لسه مفيش صور اتعملت.';

  @override
  String get historyClear => 'امسح السجل';

  @override
  String get saveDeniedUseShare =>
      'تعذّر الحفظ لرفض إذن الوصول للصور. جرّب «شارك» بدلًا من ذلك.';

  @override
  String get videoTitle => 'ضغط الفيديو';

  @override
  String get videoPresetsTitle => 'جودة الضغط';

  @override
  String get videoPresetsHint =>
      'اختر التوازن المناسب بين الحجم وجودة الفيديو.';

  @override
  String get videoPresetHintOriginal =>
      'يبقي الفيديو بأعلى جودة قريبة من الأصل.';

  @override
  String get videoPresetHintHigh => 'جودة ممتازة مع تقليص معتدل للحجم.';

  @override
  String get videoPresetHintMedium => 'أفضل توازن للمشاركة اليومية.';

  @override
  String get videoPresetHintLow => 'أصغر حجم ممكن مع وضوح مقبول.';

  @override
  String get videoEstimateLabel => 'الحجم المتوقع';

  @override
  String get videoWorkingHint =>
      'يتم تحسين الفيديو وتقليص حجمه، قد يستغرق ذلك لحظات.';

  @override
  String get videoCodecHintH264 => 'توافق واسع مع جميع الأجهزة والتطبيقات.';

  @override
  String get videoCodecHintH265 =>
      'حجم أصغر بجودة مماثلة (قد لا يعمل على الأجهزة القديمة).';

  @override
  String get videoResolutionHint =>
      'عدد البكسلات في الإطار؛ الدقة الأقل تعطي ملفًا أصغر.';

  @override
  String get videoOptionsHint =>
      'عدّل الدقة أو الأبعاد أو معدل الإطارات أو الصوت عند الحاجة.';

  @override
  String get presetOriginal => 'الأصلي';

  @override
  String get presetHigh => 'عالي';

  @override
  String get presetMedium => 'متوسط';

  @override
  String get presetLow => 'صغير';

  @override
  String videoEstimate(String size) {
    return 'حوالي $size';
  }

  @override
  String get videoCompressAction => 'اضغط الفيديو';

  @override
  String get videoCancel => 'إلغاء';

  @override
  String get videoProbing => 'جاري قراءة بيانات الفيديو…';

  @override
  String get videoAnother => 'فيديو آخر';

  @override
  String get videoWorking => 'جاري ضغط الفيديو…';

  @override
  String get videoFailureUnreadable => 'مقدرناش نقرا الفيديو ده.';

  @override
  String get videoFailureUnsupported =>
      'الفيديو ده بصيغة مش مدعومة على الجهاز ده.';

  @override
  String get videoFailureEngineMissing =>
      'ضغط الفيديو مش متاح على المنصة دي لسه.';

  @override
  String get videoFailureGeneric => 'حصلت مشكلة والفيديو مااتضغطش.';

  @override
  String get removeAudioLabel => 'شيل الصوت';

  @override
  String get pickVideoCta => 'اختر فيديو';

  @override
  String get pickVideoHint => 'مساحة أقل بجودة مناسبة للمشاركة';

  @override
  String get pickVideoFormats => 'MP4';

  @override
  String get resultGrew => 'الملف الناتج أكبر من الأصلي';

  @override
  String get videoPlaybackUnavailable => 'مش قادرين نشغّل الفيديو ده هنا.';

  @override
  String get videoComparisonHint => 'اضغط على أي فيديو للتشغيل أو الإيقاف.';

  @override
  String imageEstimate(Object size) {
    return 'حوالي $size';
  }

  @override
  String imageEstimateAtMost(Object size) {
    return 'على الأكثر ‏$size';
  }

  @override
  String get imageComparisonHint =>
      'اسحب المقبض للمقارنة، وقرّب بإصبعين للتكبير.';

  @override
  String get imagePngNote =>
      'PNG بيحتفظ بكل بكسل، فحجمه بيتوقف على الصورة نفسها.';

  @override
  String get videoOptionsTitle => 'خيارات متقدمة';

  @override
  String get videoResolutionLabel => 'الدقة';

  @override
  String get resolutionOriginal => 'الأصلي';

  @override
  String get resolutionCustom => 'مخصص';

  @override
  String get videoShapeLabel => 'نسبة العرض';

  @override
  String get shapeOriginal => 'الأصلي';

  @override
  String get videoFitLabel => 'ملاءمة الإطار';

  @override
  String get videoFitCrop => 'قص الحواف';

  @override
  String get videoFitPad => 'إضافة حواف سوداء';

  @override
  String get videoFrameRateLabel => 'معدل الإطارات (fps)';

  @override
  String get frameRateOriginal => 'الأصلي';

  @override
  String get videoCodecLabel => 'الترميز (Codec)';

  @override
  String get videoAudioLabel => 'الصوت';

  @override
  String get audioKeep => 'إبقاء';

  @override
  String get audioReduce => 'جودة أقل';

  @override
  String get audioRemove => 'إزالة';

  @override
  String get sizeCustom => 'مخصص';

  @override
  String get sizeWidthLabel => 'العرض (px)';

  @override
  String get sizeHeightLabel => 'الطول (px)';

  @override
  String get sizeLockAspect => 'تثبيت نسبة الأبعاد';

  @override
  String get transparencyWarning =>
      'صيغة JPEG لا تحتفظ بالشفافية، فتتحول الأجزاء الشفافة إلى خلفية صلبة. استخدم PNG للحفاظ عليها.';

  @override
  String get keepMetadataLabel => 'الاحتفاظ ببيانات الصورة';

  @override
  String get keepMetadataHint =>
      'إيقافها يزيل الموقع الجغرافي وتفاصيل الكاميرا.';

  @override
  String get failureUnsupportedFormat =>
      'هذه الصيغة تحتاج مُرمّز الجهاز وهو غير متاح هنا. اختر JPEG أو PNG.';

  @override
  String get formatSameAsOriginal => 'نفس الأصل';

  @override
  String get videoFailureNotEnoughSpace =>
      'مفيش مساحة كفاية على الجهاز للنتيجة. فضّي شوية مساحة وجرب تاني.';

  @override
  String get videoInterrupted =>
      'الضغط وقف لأن التطبيق راح للخلفية. ابدأه تاني لما ترجع.';

  @override
  String get batchTitle => 'ضغط دفعة';

  @override
  String batchProgress(int done, int total) {
    return '$done من $total';
  }

  @override
  String batchCounts(String ok, String failed) {
    return '$ok تم · $failed فشل';
  }

  @override
  String batchSaved(String size) {
    return 'تم توفير $size';
  }

  @override
  String get batchItemFailed => 'فشل';

  @override
  String get batchItemWaiting => 'في الانتظار';

  @override
  String get batchItemRunning => 'جاري';

  @override
  String get batchItemDone => 'تم';

  @override
  String get pickBatchCta => 'ضغط مجموعة صور';

  @override
  String get pickBatchHint => 'عدة صور دفعة واحدة (صور فقط)';

  @override
  String get splashTagline => 'حجم أصغر، ونفس جودة صورك وفيديوهاتك.';

  @override
  String get splashSkipHint => 'اضغط للتخطي';
}

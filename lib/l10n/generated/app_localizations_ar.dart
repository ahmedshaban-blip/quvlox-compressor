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
  String get themeModeLabel => 'المظهر';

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
  String get failureUndecodable => 'تعذرت قراءة هذا الملف كصورة.';

  @override
  String get failureEmpty => 'هذا الملف فارغ.';

  @override
  String get failureTooLarge => 'حجم هذا الملف أكبر من الحد المسموح.';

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
  String get historyEmptyTitle => 'سجلك فارغ حاليًا';

  @override
  String get historyEmptyBody =>
      'عند ضغط أي صورة أو فيديو، ستظهر هنا تفاصيل الحجم والمقدار الذي تم توفيره.';

  @override
  String get historyEmptyCta => 'ابدأ بالضغط';

  @override
  String get historyClear => 'امسح السجل';

  @override
  String get historyClearDialogTitle => 'مسح سجل الضغط؟';

  @override
  String get historyClearDialogBody =>
      'سيتم حذف قائمة السجل فقط. ملفاتك المحفوظة في المعرض ستبقى آمنة.';

  @override
  String get historyClearConfirm => 'مسح الكل';

  @override
  String get historyErrorTitle => 'تعذّر تحميل السجل';

  @override
  String get historyErrorBody =>
      'حدث خطأ أثناء قراءة سجل الضغط المحفوظ على الجهاز.';

  @override
  String get historyRetry => 'إعادة المحاولة';

  @override
  String get historySummarySaved => 'إجمالي ما تم توفيره';

  @override
  String get historySummaryAdded => 'زيادة إجمالية في الحجم';

  @override
  String get historySummaryBalanced => 'صافي فرق الحجم';

  @override
  String historySummaryFiles(int count) {
    return '$count ملفات';
  }

  @override
  String get historySummarySingleFile => 'ملف واحد';

  @override
  String historySavedPercent(String percent) {
    return 'وفر $percent';
  }

  @override
  String historyGrewPercent(String percent) {
    return 'زيادة $percent';
  }

  @override
  String get historySameSize => 'نفس الحجم';

  @override
  String get historyToday => 'اليوم';

  @override
  String get historyYesterday => 'أمس';

  @override
  String get historyDetailsTitle => 'تفاصيل الضغط';

  @override
  String get historyOriginalSize => 'الحجم الأصلي';

  @override
  String get historyResultSize => 'الحجم بعد الضغط';

  @override
  String get historyDimensions => 'الأبعاد';

  @override
  String get historyDate => 'التاريخ';

  @override
  String get historySpaceSaved => 'المساحة الموفّرة';

  @override
  String get historySpaceAdded => 'الزيادة في الحجم';

  @override
  String get historyClose => 'إغلاق';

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

  @override
  String get settingsSectionAppearance => 'المظهر واللغة';

  @override
  String get settingsSectionImageDefaults => 'افتراضيات ضغط الصور';

  @override
  String get settingsSectionVideoDefaults => 'افتراضيات ضغط الفيديو';

  @override
  String get settingsSectionBatchDefaults => 'إعدادات الضغط الجماعي';

  @override
  String get settingsSectionStoragePrivacy => 'الحفظ والمساحة والخصوصية';

  @override
  String get settingsSectionAbout => 'حول التطبيق';

  @override
  String get settingsDefaultsNote =>
      'تُستخدم هذه القيم كنقطة بداية لكل جلسة ضغط جديدة، وتغييرها داخل الجلسة لا يغيّر الإعداد العام.';

  @override
  String get settingsImageQualityDefault => 'الجودة الافتراضية';

  @override
  String get settingsImageFormatDefault => 'الصيغة الافتراضية';

  @override
  String get settingsImageMaxDimensionDefault => 'الحد الأقصى للأبعاد';

  @override
  String get settingsImagePngQualityNote =>
      'تُحفظ الجودة للتبديل إلى JPEG أو WebP، ولا تؤثر على PNG.';

  @override
  String get settingsVideoPresetDefault => 'القالب الافتراضي';

  @override
  String get settingsVideoCodecDefault => 'الترميز الافتراضي';

  @override
  String get settingsVideoCodecH265Note =>
      'توفر H.265 يعتمد على دعم الجهاز للترميز.';

  @override
  String get settingsVideoAudioDefault => 'معالجة الصوت الافتراضية';

  @override
  String get settingsVideoFrameRateDefault => 'معدل الإطارات الافتراضي';

  @override
  String get settingsBatchContinueOnError => 'متابعة الضغط عند فشل ملف';

  @override
  String get settingsBatchContinueOnErrorHint =>
      'تخطّ الملف التالف وأكمل بقية الصور تلقائيًا.';

  @override
  String get settingsBatchApplyDefaults => 'تطبيق إعدادات الصورة الافتراضية';

  @override
  String get settingsBatchApplyDefaultsHint =>
      'تستخدم الدفعة الجديدة نفس الجودة والصيغة والأبعاد المحفوظة هنا.';

  @override
  String get settingsBatchCleanupTemp => 'حذف الملفات المؤقتة بعد الحفظ';

  @override
  String get settingsBatchCleanupTempHint =>
      'إزالة ملفات المعالجة الوسطية لتوفير مساحة الجهاز.';

  @override
  String get settingsFilenameSuffixLabel => 'لاحقة اسم الملف الناتج';

  @override
  String get settingsFilenameSuffixHint =>
      'تُضاف قبل الامتداد مثل photo_compressed.jpg';

  @override
  String get settingsFilenameSuffixInvalid =>
      'استخدم 1 إلى 24 حرفًا بدون الرموز: / \\ : * ? \" < > |';

  @override
  String get settingsCacheSizeLabel => 'حجم الملفات المؤقتة';

  @override
  String get settingsClearCacheAction => 'مسح الكاش';

  @override
  String get settingsCacheCleared => 'تم مسح الملفات المؤقتة بنجاح.';

  @override
  String get settingsCacheAlreadyEmpty => 'لا توجد ملفات مؤقتة لمسحها.';

  @override
  String get settingsClearHistoryAction => 'مسح السجل';

  @override
  String get settingsClearHistoryTitle => 'مسح سجل الضغط؟';

  @override
  String get settingsClearHistoryBody =>
      'سيتم حذف قائمة السجل فقط، ولن تُحذف الصور أو الفيديوهات المحفوظة في المعرض.';

  @override
  String get settingsHistoryCleared => 'تم مسح السجل بنجاح.';

  @override
  String get settingsHistoryAlreadyEmpty => 'السجل فارغ بالفعل.';

  @override
  String get settingsResetAllAction => 'إعادة ضبط الإعدادات';

  @override
  String get settingsResetAllTitle => 'إعادة ضبط جميع الإعدادات؟';

  @override
  String get settingsResetAllBody =>
      'ستعود اللغة والثيم وافتراضيات الضغط ولاحقة الاسم إلى الوضع الافتراضي بدون حذف السجل أو ملفاتك.';

  @override
  String get settingsResetAllDone => 'تمت إعادة ضبط الإعدادات للوضع الافتراضي.';

  @override
  String get settingsStorageError => 'تعذّر إتمام العملية حاليًا.';

  @override
  String get settingsConfirmAction => 'تأكيد';

  @override
  String get settingsCancelAction => 'إلغاء';

  @override
  String get settingsSaveSuffixAction => 'حفظ';

  @override
  String get settingsVersionLabel => 'إصدار التطبيق';

  @override
  String get settingsVersionUnavailable => 'غير متاح';

  @override
  String get settingsOfflineTitle => 'معالجة محلية 100%';

  @override
  String get settingsOfflineBody =>
      'تتم جميع عمليات ضغط الصور والفيديو على جهازك فقط. لا توجد حسابات، ولا خوادم، ولا رفع لأي ملف خارج جهازك.';

  @override
  String get settingsPrivacyPolicyLabel => 'سياسة الخصوصية';

  @override
  String get settingsLicensesLabel => 'تراخيص المكتبات مفتوحة المصدر';

  @override
  String get privacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get privacyPolicySectionLocalTitle => 'المعالجة على جهازك فقط';

  @override
  String get privacyPolicySectionLocalBody =>
      'يعمل Quvlox Compressor بالكامل دون إنترنت. لا يتم إرسال صورك أو فيديوهاتك أو أي بيانات استخدام إلى أي خادم خارجي.';

  @override
  String get privacyPolicySectionMetadataTitle => 'حماية البيانات الوصفية';

  @override
  String get privacyPolicySectionMetadataBody =>
      'خيار الاحتفاظ ببيانات الصورة (كالموقع وتفاصيل الكاميرا) متوقف افتراضيًا لحماية خصوصيتك.';

  @override
  String get privacyPolicySectionStorageTitle =>
      'التخزين المحلي والتحكم الكامل';

  @override
  String get privacyPolicySectionStorageBody =>
      'تُحفظ الإعدادات وسجل الضغط محليًا على جهازك فقط، ويمكنك مسح الذاكرة المؤقتة أو السجل أو إعادة ضبط الإعدادات في أي وقت من شاشة الإعدادات.';

  @override
  String get privacyPolicySectionPermissionsTitle => 'الأذونات';

  @override
  String get privacyPolicySectionPermissionsBody =>
      'يطلب التطبيق فقط إذن حفظ الصور والفيديو في المعرض عند الحاجة، ولا يقرأ مكتبتك كاملة.';

  @override
  String get privacyPolicyHeroTitle => 'خصوصيتك أولًا — بدون إنترنت';

  @override
  String get privacyPolicyHeroBody =>
      'كل عمليات الضغط تتم بالكامل على جهازك، دون حسابات أو خوادم.';

  @override
  String get privacyPolicyFooter =>
      'سياسة محلية · لا يتم جمع أي بيانات استخدام';

  @override
  String settingsDimensionCap(int size) {
    return '$size px';
  }

  @override
  String get batchItemCancelled => 'ملغي';

  @override
  String get batchCancelling => 'جاري الإيقاف بعد الصورة الحالية…';

  @override
  String get batchCancelledTitle => 'تم إلغاء الدفعة';

  @override
  String batchCountsWithCancelled(String ok, String failed, String cancelled) {
    return '$ok تم · $failed فشل · $cancelled ملغي';
  }

  @override
  String get batchSaveAllAction => 'حفظ الكل';

  @override
  String batchSaveAllCount(String count) {
    return 'حفظ الكل ($count)';
  }

  @override
  String batchSavingAllProgress(String current, String total) {
    return 'جاري الحفظ $current من $total…';
  }

  @override
  String batchSaveAllDone(String saved, String failed) {
    return 'تم حفظ $saved · فشل $failed';
  }

  @override
  String get batchAllAlreadySaved => 'كل الصور المكتملة محفوظة بالفعل.';

  @override
  String get batchItemSaved => 'تم الحفظ';

  @override
  String get batchCompareHint => 'اضغط على أي صورة مكتملة للمقارنة قبل وبعد';

  @override
  String get batchCompareTitle => 'قبل وبعد';

  @override
  String get batchCompareAction => 'مقارنة';

  @override
  String get batchNoCompletedToSave => 'لا توجد صور مكتملة للحفظ.';

  @override
  String get resizeTitle => 'تغيير مقاس الصورة';

  @override
  String get resizeHomeCta => 'تغيير مقاس صورة';

  @override
  String get resizeHomeHint => 'مقاسات جاهزة للمنصات أو مقاس مخصص';

  @override
  String get resizePlatformInstagram => 'Instagram';

  @override
  String get resizePlatformFacebook => 'Facebook';

  @override
  String get resizePlatformX => 'X';

  @override
  String get resizePlatformYouTube => 'YouTube';

  @override
  String get resizePlatformLinkedIn => 'LinkedIn';

  @override
  String get resizePlatformCustom => 'مخصص';

  @override
  String get resizePresetSquare => 'مربع';

  @override
  String get resizePresetPortrait => 'طولي';

  @override
  String get resizePresetStoryReels => 'قصة / Reels';

  @override
  String get resizePresetPost => 'منشور';

  @override
  String get resizePresetCover => 'غلاف';

  @override
  String get resizePresetStory => 'قصة';

  @override
  String get resizePresetHeader => 'رأس الصفحة';

  @override
  String get resizePresetThumbnail => 'صورة مصغرة';

  @override
  String get resizePresetChannelBanner => 'بانر القناة';

  @override
  String get resizePresetBanner => 'بانر';

  @override
  String get resizePresetProfile => 'الملف الشخصي';

  @override
  String get resizeFitCrop => 'قص';

  @override
  String get resizeFitPad => 'إضافة حواف';

  @override
  String get resizeFitStretch => 'تمديد';

  @override
  String get resizeBackgroundWhite => 'أبيض';

  @override
  String get resizeBackgroundBlack => 'أسود';

  @override
  String get resizeBackgroundTransparent => 'شفاف';

  @override
  String get resizeWidth => 'العرض';

  @override
  String get resizeHeight => 'الارتفاع';

  @override
  String get resizeLockAspect => 'قفل نسبة الأبعاد';

  @override
  String get resizeKeepMetadata => 'الاحتفاظ ببيانات الصورة';

  @override
  String get resizeOutputFormat => 'صيغة الملف';

  @override
  String get resizeFormatJpeg => 'JPEG';

  @override
  String get resizeFormatPng => 'PNG';

  @override
  String get resizeFormatWebp => 'WebP';

  @override
  String get resizeFormatSameAsOriginal => 'مثل الأصل';

  @override
  String get resizeQuality => 'الجودة';

  @override
  String get resizeAllowUpscale => 'السماح بالتكبير';

  @override
  String get resizeUpscaleWarning =>
      'المقاس المطلوب أكبر من الصورة الأصلية. سيُقلّص الناتج ما لم تسمح بالتكبير.';

  @override
  String get resizeClampAction => 'استخدم أكبر مقاس بلا تكبير';

  @override
  String get resizeAllowUpscaleAction => 'السماح بالتكبير';

  @override
  String get resizeRunAction => 'غيّر المقاس';

  @override
  String get resizeProgress => 'جاري تغيير مقاس الصورة…';

  @override
  String get resizePreview => 'معاينة';

  @override
  String get resizeFailureEmpty => 'ملف الصورة فارغ.';

  @override
  String get resizeFailureTooLarge => 'حجم الصورة أكبر من الحد المسموح.';

  @override
  String get resizeFailureUndecodable => 'تعذرت قراءة هذا الملف كصورة.';

  @override
  String get resizeFailureInvalidDimensions =>
      'أدخل عرضًا وارتفاعًا صحيحين أكبر من صفر.';

  @override
  String get resizeFailureUnsupportedFormat =>
      'صيغة الإخراج هذه غير مدعومة على هذا الجهاز.';
}

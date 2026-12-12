// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Tasky';

  @override
  String get appTagline => 'مساعدة محلية، على بُعد مهمة واحدة';

  @override
  String get commonCategoryDesign => 'تصميم';

  @override
  String get commonCategoryPhotoVideo => 'تصوير وفيديو';

  @override
  String get commonCategoryTranslation => 'ترجمة';

  @override
  String get commonCategoryWriting => 'كتابة';

  @override
  String get commonCategoryPresentations => 'عروض تقديمية';

  @override
  String get commonCategoryTechCode => 'تقنية وبرمجة';

  @override
  String get commonCategoryTutoring => 'دروس خصوصية';

  @override
  String get commonCategoryOther => 'أخرى';

  @override
  String get commonStatusOpen => 'مفتوحة';

  @override
  String get commonStatusAssigned => 'مُسندة';

  @override
  String get commonStatusCompleted => 'مكتملة';

  @override
  String get commonStatusCancelled => 'ملغاة';

  @override
  String get commonBadgeStudent => 'طالب موثّق';

  @override
  String get commonBadgeId => 'هوية موثّقة';

  @override
  String commonAmountDzd(String amount) {
    return '$amount دج';
  }

  @override
  String get commonTimeJustNow => 'الآن';

  @override
  String commonTimeMinutesAgo(int count) {
    return 'منذ $count د';
  }

  @override
  String commonTimeHoursAgo(int count) {
    return 'منذ $count سا';
  }

  @override
  String commonTimeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يومًا',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'أمس',
    );
    return '$_temp0';
  }

  @override
  String get commonTimeToday => 'اليوم';

  @override
  String commonTimeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $count يومًا',
      few: 'بعد $count أيام',
      two: 'بعد يومين',
      one: 'غدًا',
    );
    return '$_temp0';
  }

  @override
  String get commonTimeOverdue => 'متأخرة';

  @override
  String get commonErrorTitle => 'حدث خطأ';

  @override
  String get commonErrorMessage => 'تحقق من اتصالك ثم أعد المحاولة.';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get authWelcomeSubtitle =>
      'اعثر على مساعدة قريبة منك، أو اعرض مهاراتك.';

  @override
  String get authWelcomeChooseLanguage => 'اختر لغتك';

  @override
  String get authLanguageArabic => 'العربية';

  @override
  String get authLanguageFrench => 'Français';

  @override
  String get authLanguageEnglish => 'English';

  @override
  String get authPhoneTitle => 'مرحبًا بك في Tasky';

  @override
  String get authPhoneSubtitle => 'سجّل الدخول أو أنشئ حسابًا برقم هاتفك.';

  @override
  String get authPhoneLabel => 'رقم الهاتف';

  @override
  String get authPhoneHint => '5XX XXX XXX';

  @override
  String get authPhoneInvalid => 'أدخل الأرقام التسعة بعد ‎+213.';

  @override
  String get authCodeTitle => 'تحقق من رقمك';

  @override
  String get authCodeSubtitle => 'أدخل الرمز المكوّن من 6 أرقام المُرسل إلى';

  @override
  String get authCodeFieldLabel => 'رمز الرسالة';

  @override
  String get authCodeWrong => 'الرمز غير صحيح. تحقق منه وأعد المحاولة.';

  @override
  String get authCodeResend => 'إعادة إرسال الرمز';

  @override
  String authCodeResendIn(String time) {
    return 'إعادة إرسال الرمز بعد $time';
  }

  @override
  String get authCodeResent => 'تم إرسال رمز جديد.';

  @override
  String get authCodeChangeNumber => 'تغيير الرقم';

  @override
  String get authCodeSafetyMessage =>
      'لن يطلب منك Tasky هذا الرمز عبر الهاتف أبدًا.';

  @override
  String get authCodeVerify => 'تحقق وتابع';

  @override
  String get authDetailsTitle => 'ملف شخصي، وننطلق';

  @override
  String get authDetailsSubtitle =>
      'تم التحقق من رقمك. عرّف بنفسك لمجتمع Tasky.';

  @override
  String get authDetailsNameLabel => 'الاسم الكامل';

  @override
  String get authDetailsNameHint => 'مثال: أمينة بلقاسم';

  @override
  String get authDetailsNameTooShort => 'أدخل اسمك (حرفان على الأقل).';

  @override
  String get authDetailsCityLabel => 'المدينة';

  @override
  String get authDetailsCityHint => 'اختر مدينتك';

  @override
  String get authDetailsCityRequired => 'اختر مدينة.';

  @override
  String get authDetailsTermsRequired => 'وافق على الشروط للمتابعة.';

  @override
  String get authDetailsCreate => 'إنشاء حسابي';

  @override
  String get authModeTitle => 'كيف ستستخدم Tasky؟';

  @override
  String get authModeSubtitle => 'يمكنك التغيير في أي وقت من الصفحة الرئيسية.';

  @override
  String get authModeClientTitle => 'أحتاج إلى مساعدة';

  @override
  String get authModeClientMessage => 'انشر مهمة واستقبل الطلبات.';

  @override
  String get authModeProviderTitle => 'أعرض مهاراتي';

  @override
  String get authModeProviderMessage => 'اعثر على مهام قريبة منك واكسب المال.';

  @override
  String get authModeLater => 'سأقرر لاحقًا';

  @override
  String get authSkillsTitle => 'اختر مهاراتك';

  @override
  String get authSkillsSubtitle =>
      'سنعرض لك أولًا المهام في هذه الفئات. يمكنك تعديلها من ملفك الشخصي.';

  @override
  String get authSkillsContinue => 'متابعة';

  @override
  String get authSkillsSkip => 'تخطي';

  @override
  String get authPhoneHelper => 'سيصلك رمز تحقق عبر رسالة قصيرة.';

  @override
  String get authPhoneSafeTitle => 'بسيط وآمن';

  @override
  String get authPhoneSafeMessage => 'لا كلمة مرور لتتذكرها، ورقمك يبقى خاصًا.';

  @override
  String get authPhoneNewQuestion => 'جديد على Tasky؟';

  @override
  String get authPhoneCreateAccount => 'إنشاء حساب';

  @override
  String get authPhoneContinue => 'متابعة';

  @override
  String get authCodeNetworkHint => 'تأكد أيضًا من أن هاتفك متصل بالشبكة.';

  @override
  String get authCodeSafetyTitle => 'احتفظ برمزك سرًا';

  @override
  String get authDetailsPhotoTitle => 'إضافة صورة';

  @override
  String get authDetailsPhotoSubtitle => 'اختياري · يمكنك إضافتها لاحقًا';

  @override
  String get authDetailsTermsBefore => 'أوافق على ';

  @override
  String get authDetailsTermsLink => 'شروط الاستخدام';

  @override
  String get authDetailsTermsBetween => ' و';

  @override
  String get authDetailsPrivacyLink => 'سياسة الخصوصية';

  @override
  String get authDetailsTermsAfter => '.';

  @override
  String get authDetailsHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get authDetailsSignIn => 'تسجيل الدخول';

  @override
  String get authComingSoon => 'متاح قريبًا.';

  @override
  String get commonComingSoon => 'متاح قريبًا.';

  @override
  String get profileMyTitle => 'ملفي الشخصي';

  @override
  String get profilePublicTitle => 'الملف الشخصي';

  @override
  String get profileSettingsTooltip => 'الإعدادات';

  @override
  String get profileMoreTooltip => 'خيارات أخرى';

  @override
  String get profileDeletedAccount => 'حساب محذوف';

  @override
  String get profileEditButton => 'تعديل الملف الشخصي';

  @override
  String get profileGetVerified => 'توثيق ملفي الشخصي';

  @override
  String get profileGetVerifiedInReview => 'هناك طلب قيد المراجعة.';

  @override
  String get profileStatRating => 'التقييم';

  @override
  String get profileStatTasks => 'المهام المنجزة';

  @override
  String get profileStatReviews => 'الآراء';

  @override
  String get profileNoRating => 'جديد';

  @override
  String get profileSkillsTitle => 'المهارات';

  @override
  String get profileNoSkills => 'لا توجد مهارات حاليًا.';

  @override
  String get profilePortfolioTitle => 'معرض الأعمال';

  @override
  String get profileReviewsTitle => 'الآراء';

  @override
  String get profileRoleProvider => 'كمقدّم خدمة';

  @override
  String get profileRoleClient => 'كعميل';

  @override
  String profileReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count رأيًا)',
      few: '($count آراء)',
      two: '(رأيان)',
      one: '(رأي واحد)',
    );
    return '$_temp0';
  }

  @override
  String get profileNoReviewsAsProvider => 'لا توجد آراء بعد كمقدّم خدمة.';

  @override
  String get profileNoReviewsAsClient => 'لا توجد آراء بعد كعميل.';

  @override
  String get profileHire => 'توظيف';

  @override
  String get profileReport => 'إبلاغ';

  @override
  String get profileBlock => 'حظر';

  @override
  String get profileEditTitle => 'تعديل الملف الشخصي';

  @override
  String get profileEditChangePhoto => 'تغيير الصورة';

  @override
  String get profileEditNameLabel => 'الاسم الكامل';

  @override
  String get profileEditNameError => 'أدخل اسمك (حرفان على الأقل).';

  @override
  String get profileEditCityLabel => 'المدينة';

  @override
  String get profileEditBioLabel => 'نبذة';

  @override
  String get profileEditBioHint => 'عرّف بنفسك في بضع كلمات.';

  @override
  String get profileEditTelegramLabel => 'تيليغرام (اختياري)';

  @override
  String get profileEditTelegramHint => 'اسم_المستخدم';

  @override
  String get profileEditTelegramHelper =>
      'لا تتم مشاركته إلا بعد إسناد المهمة.';

  @override
  String get profileEditTelegramError => 'من 5 إلى 32 حرفًا أو رقمًا أو «_».';

  @override
  String get profileEditSkillsTitle => 'المهارات';

  @override
  String get profileEditSkillsSubtitle => 'الفئات التي تقدّم فيها المساعدة.';

  @override
  String get profileEditTagsTitle => 'كلمات مفتاحية';

  @override
  String profileEditTagsSubtitle(int max) {
    return 'حتى $max كلمات مفتاحية، مثل Canva أو Excel.';
  }

  @override
  String get profileEditTagHint => 'أضف كلمة مفتاحية';

  @override
  String get profileEditTagAdd => 'إضافة';

  @override
  String get profileEditRemove => 'حذف';

  @override
  String profileEditPortfolioSubtitle(int max) {
    return 'حتى $max أعمال.';
  }

  @override
  String get profileEditPortfolioAdd => 'إضافة';

  @override
  String get profileEditPortfolioAddTitle => 'عمل جديد';

  @override
  String get profileEditPortfolioItemLabel => 'العنوان';

  @override
  String get profileEditPortfolioItemHint => 'مثال: ملصق لنادي التصوير';

  @override
  String get profileEditSave => 'حفظ';

  @override
  String get profileEditSaved => 'تم حفظ الملف الشخصي.';

  @override
  String get profileEditDiscardTitle => 'المغادرة دون حفظ؟';

  @override
  String get profileEditDiscardMessage => 'ستفقد التعديلات التي أجريتها.';

  @override
  String get profileEditDiscardConfirm => 'مغادرة';

  @override
  String get profileEditDiscardCancel => 'متابعة التعديل';

  @override
  String get profileVerifyTitle => 'توثيق الملف الشخصي';

  @override
  String get profileVerifyIntro =>
      'وثّق صفتك كطالب أو هويتك لطمأنة المستخدمين الآخرين.';

  @override
  String get profileVerifyStudentTitle => 'شارة الطالب';

  @override
  String get profileVerifyStudentDescription =>
      'أكّد أنك طالب لإظهار شارة الطالب في ملفك الشخصي.';

  @override
  String get profileVerifyIdTitle => 'شارة الهوية';

  @override
  String get profileVerifyIdDescription =>
      'أكّد هويتك لتعزيز الثقة في ملفك الشخصي.';

  @override
  String get profileVerificationNotVerified => 'غير موثّق';

  @override
  String get profileVerificationInReview => 'قيد المراجعة';

  @override
  String get profileVerificationVerified => 'موثّق';

  @override
  String get profileVerificationRejected => 'مرفوض';

  @override
  String get profileVerifyVerifiedMessage => 'تظهر هذه الشارة في ملفك الشخصي.';

  @override
  String get profileVerifyInReviewMessage => 'نراجع طلبك، وسيصلك إشعار.';

  @override
  String profileVerifyRejectedMessage(String reason) {
    return 'تم رفض الطلب: $reason يمكنك المحاولة مجددًا.';
  }

  @override
  String get profileRejectionUnreadablePhoto => 'الصورة غير واضحة.';

  @override
  String get profileRejectionNameMismatch => 'الاسم لا يطابق ملفك الشخصي.';

  @override
  String get profileRejectionExpiredDocument => 'الوثيقة منتهية الصلاحية.';

  @override
  String get profileRejectionOther => 'تعذّر التحقق من الوثيقة.';

  @override
  String get profileVerifyMethodEmail => 'البريد الجامعي';

  @override
  String get profileVerifyMethodCard => 'بطاقة الطالب';

  @override
  String get profileVerifyEmailLabel => 'البريد الإلكتروني الجامعي';

  @override
  String get profileVerifyEmailHint => 'prenom.nom@univ.dz';

  @override
  String get profileVerifyEmailError => 'أدخل بريدًا إلكترونيًا صالحًا.';

  @override
  String get profileVerifySendEmail => 'إرسال رابط التحقق';

  @override
  String get profileVerifySent => 'تم إرسال الطلب.';

  @override
  String get profileVerifyPrivacyTitle => 'لا نحتفظ بوثائقك';

  @override
  String get profileVerifyPrivacyMessage =>
      'تُحذف الصور بعد التحقق، ولا نحتفظ إلا بالشارة.';

  @override
  String get profileAboutTitle => 'نبذة';

  @override
  String profileCityCountry(String city) {
    return '$city، الجزائر';
  }

  @override
  String profilePortfolioCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String profileRatingOutOf5(String value) {
    return '$value / 5';
  }

  @override
  String profileReviewsSummary(int count, String rating) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رأيًا · $rating / 5',
      few: '$count آراء · $rating / 5',
      two: 'رأيان · $rating / 5',
      one: 'رأي واحد · $rating / 5',
    );
    return '$_temp0';
  }

  @override
  String profileSeeAllReviews(int count) {
    return 'عرض كل الآراء ($count)';
  }

  @override
  String profileReviewQuote(String comment) {
    return '«$comment»';
  }

  @override
  String get profileVerifyCardTitle => 'وثّق ملفك الشخصي';

  @override
  String get profileVerifyCardMessage =>
      'احصل على شارتي الطالب والهوية لتعزيز الثقة في ملفك الشخصي.';

  @override
  String get profileVerifyHeading => 'عزّز الثقة على Tasky';

  @override
  String get profileVerifyOneMethod => 'تكفي طريقة واحدة.';

  @override
  String get profileVerifyIdDocument => 'وثيقة هوية';

  @override
  String get profileVerifyChoosePhoto => 'اختيار صورة';

  @override
  String get providerSearchTitle => 'البحث عن مقدّم خدمة';

  @override
  String get providerSearchHint => 'الاسم أو المهارة';

  @override
  String get providerSearchCategory => 'الفئة';

  @override
  String get providerSearchCity => 'المدينة';

  @override
  String get providerSearchBadge => 'الشارة';

  @override
  String get providerSearchRating4 => 'تقييم 4+';

  @override
  String get providerSearchAllCategories => 'كل الفئات';

  @override
  String get providerSearchAllCities => 'كل المدن';

  @override
  String get providerSearchAnyBadge => 'كل الملفات';

  @override
  String get providerSearchResults => 'النتائج';

  @override
  String get providerSearchNew => 'جديد';

  @override
  String providerSearchTasksDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة منجزة',
      few: '$count مهام منجزة',
      two: 'مهمتان منجزتان',
      one: 'مهمة واحدة منجزة',
      zero: 'لا توجد مهام منجزة',
    );
    return '$_temp0';
  }

  @override
  String providerSearchPage(int page, int total) {
    return 'الصفحة $page من $total';
  }

  @override
  String get providerSearchPrevious => 'الصفحة السابقة';

  @override
  String get providerSearchNext => 'الصفحة التالية';

  @override
  String get providerSearchEmptyTitle => 'لم يتم العثور على مقدّم خدمة';

  @override
  String get providerSearchEmptyMessage => 'جرّب كلمة أخرى أو أزل بعض الفلاتر.';

  @override
  String get providerSearchReset => 'إعادة ضبط الفلاتر';

  @override
  String get homeTabHome => 'الرئيسية';

  @override
  String get homeTabTasks => 'مهامي';

  @override
  String get homeTabMessages => 'الرسائل';

  @override
  String get homeTabProfile => 'الملف';

  @override
  String get homeModeClient => 'عميل';

  @override
  String get homeModeProvider => 'مقدّم خدمة';

  @override
  String get homeNotificationsTooltip => 'الإشعارات';

  @override
  String get homeProfileTooltip => 'ملفي الشخصي';

  @override
  String get homeClientBadge => 'واجهة العميل';

  @override
  String get homeClientTitle => 'ما الذي تريد تفويضه اليوم؟';

  @override
  String get homeClientSubtitle =>
      'انشر مهمتك في دقيقتين واستقبل عروضًا من طلاب ومقدّمي خدمات مؤهلين.';

  @override
  String get homePostTask => 'نشر مهمة';

  @override
  String get homeStatActiveTasks => 'المهام النشطة';

  @override
  String get homeStatApplications => 'الطلبات';

  @override
  String get homeStatNew => 'جديدة';

  @override
  String get homeCategoriesTitle => 'الفئات';

  @override
  String get homeCategoriesAll => 'كل التخصصات';

  @override
  String get homeProvidersTitle => 'البحث عن مقدّم خدمة';

  @override
  String get homeProvidersSubtitle => 'مواهب موثّقة في الجزائر';

  @override
  String get homeSeeAll => 'عرض الكل';

  @override
  String get homeViewProfile => 'عرض الملف';

  @override
  String get homeNoProviders => 'لا يوجد مقدّمو خدمة حاليًا.';

  @override
  String get homeActiveTitle => 'المهام النشطة';

  @override
  String homeSeeAllCount(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String get homeNoActiveTitle => 'لا توجد مهام نشطة';

  @override
  String get homeNoActiveMessage => 'انشر مهمة لتستقبل العروض.';

  @override
  String homePostedAgo(String time) {
    return 'نُشرت $time';
  }

  @override
  String get homeRemote => 'عن بُعد';

  @override
  String get homeInPerson => 'حضوريًا';

  @override
  String homeDeadline(String date, String left) {
    return '$date ($left)';
  }

  @override
  String homeApplicationsReceived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلبًا',
      few: '$count طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
      zero: 'لا توجد طلبات',
    );
    return '$_temp0';
  }

  @override
  String homeTaskProvider(String name) {
    return 'مقدّم الخدمة: $name';
  }

  @override
  String get homeOpenTask => 'عرض';

  @override
  String get homeFollowTask => 'متابعة';

  @override
  String get homeProviderBadge => 'فضاء مقدّم الخدمة';

  @override
  String get homeProviderTitle => 'اعثر على مهام تناسب مهاراتك';

  @override
  String get homeProviderSubtitle =>
      'اكتشف فرصًا موثوقة من عملاء في كل أنحاء الجزائر وقدّم طلبك ببضع نقرات.';

  @override
  String get homeBrowseTasks => 'تصفّح المهام';

  @override
  String get homeSearchTasksHint => 'ابحث بالعنوان أو المهارة أو الولاية…';

  @override
  String homeAllCount(String count) {
    return 'الكل ($count)';
  }

  @override
  String get homeDirectRequestLabel => 'طلب مباشر';

  @override
  String get homeDirectIgnore => 'تجاهل';

  @override
  String get homeDirectView => 'عرض العرض';

  @override
  String get homeDirectDeclineTitle => 'تجاهل هذا الطلب؟';

  @override
  String homeDirectDeclineMessage(String name) {
    return 'سيتم إعلام $name بأنك لن تتولى هذه المهمة.';
  }

  @override
  String get homeDirectDeclineCancel => 'إلغاء';

  @override
  String get homeDirectDeclined => 'تم تجاهل الطلب.';

  @override
  String get homeCompleteTitle => 'أكمل ملفك الشخصي';

  @override
  String homeCompletePercent(int percent) {
    return '$percent٪';
  }

  @override
  String get homeCompleteSkills => 'اختر مهاراتك لتصلك مهام مناسبة.';

  @override
  String get homeCompleteBio => 'أضف نبذة لتعريف العملاء بك.';

  @override
  String homeCompletePortfolio(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أضف $count أمثلة من أعمالك لزيادة فرص قبولك لدى العملاء.',
      two: 'أضف مثالين من أعمالك لزيادة فرص قبولك لدى العملاء.',
      one: 'أضف مثالًا واحدًا من أعمالك لزيادة فرص قبولك لدى العملاء.',
    );
    return '$_temp0';
  }

  @override
  String get homeCompleteBadge => 'وثّق ملفك الشخصي لطمأنة العملاء.';

  @override
  String get homeCompleteProfileButton => 'إكمال ملفي';

  @override
  String get homeCompletePortfolioButton => 'إكمال معرض الأعمال';

  @override
  String get homeCompleteVerifyButton => 'توثيق ملفي الشخصي';

  @override
  String homeTasksInProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة قيد التنفيذ',
      few: '$count مهام قيد التنفيذ',
      two: 'مهمتان قيد التنفيذ',
      one: 'مهمة واحدة قيد التنفيذ',
    );
    return '$_temp0';
  }

  @override
  String homeApplicationsSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلبًا',
      few: '$count طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
    );
    return '$_temp0';
  }

  @override
  String homeNextStep(String date) {
    return 'الخطوة التالية: التسليم يوم $date';
  }

  @override
  String get homeManage => 'إدارة';

  @override
  String get homeRecommendedTitle => 'مهام تناسب مهاراتك';

  @override
  String homeRecommendedSubtitle(String skills) {
    return 'حسب مهاراتك: $skills';
  }

  @override
  String get homeRecommendedLatest => 'أحدث المهام';

  @override
  String homeDue(String date) {
    return 'الموعد $date';
  }

  @override
  String homeOffers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عرضًا',
      few: '$count عروض',
      two: 'عرضان',
      one: 'عرض واحد',
      zero: 'لا توجد عروض',
    );
    return '$_temp0';
  }

  @override
  String get homeBudgetLabel => 'الميزانية المقترحة';

  @override
  String get homeNoTasksTitle => 'لا توجد مهام حاليًا';

  @override
  String get homeNoTasksMessage => 'عد قريبًا أو أضف مهارات إلى ملفك الشخصي.';

  @override
  String get taskDetailsTitle => 'تفاصيل المهمة';

  @override
  String taskDetailsReference(String reference) {
    return 'المرجع #$reference';
  }

  @override
  String get taskDetailsBudget => 'الميزانية';

  @override
  String get taskDetailsDeadline => 'الموعد النهائي';

  @override
  String get taskDetailsPlace => 'المكان';

  @override
  String get taskDetailsDescription => 'الوصف';

  @override
  String get taskDetailsReadMore => 'قراءة المزيد';

  @override
  String get taskDetailsReadLess => 'عرض أقل';

  @override
  String get taskDetailsClient => 'العميل';

  @override
  String get taskDetailsAssignedProvider => 'مقدّم الخدمة المُسند';

  @override
  String taskDetailsTasksPosted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة منشورة',
      few: '$count مهام منشورة',
      two: 'مهمتان منشورتان',
      one: 'مهمة واحدة منشورة',
      zero: 'لا توجد مهام منشورة',
    );
    return '$_temp0';
  }

  @override
  String taskDetailsTasksDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة منجزة',
      few: '$count مهام منجزة',
      two: 'مهمتان منجزتان',
      one: 'مهمة واحدة منجزة',
      zero: 'لا توجد مهام منجزة',
    );
    return '$_temp0';
  }

  @override
  String get taskDetailsStatusWaiting => 'بانتظار التأكيد';

  @override
  String get taskDetailsSafetyTitle => 'نصيحة أمان';

  @override
  String get taskDetailsSafetyMessage =>
      'التقيا في مكان عام وأخبر أحد المقربين قبل التنقل.';

  @override
  String get taskDetailsCancelReasonTitle => 'تم إلغاء المهمة';

  @override
  String taskDetailsViewApplications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض الطلبات ($count)',
      zero: 'عرض الطلبات',
    );
    return '$_temp0';
  }

  @override
  String get taskDetailsOpenChat => 'فتح المحادثة';

  @override
  String get taskDetailsContact => 'معلومات الاتصال';

  @override
  String get taskDetailsConfirmDone => 'تأكيد الإنجاز';

  @override
  String taskDetailsRate(String name) {
    return 'تقييم $name';
  }

  @override
  String get taskDetailsReviewed => 'تم إرسال التقييم';

  @override
  String get taskDetailsHireAgain => 'التوظيف مجددًا';

  @override
  String get taskDetailsApply => 'التقديم';

  @override
  String get taskDetailsApplied => 'تم إرسال الطلب';

  @override
  String get taskDetailsAccept => 'قبول';

  @override
  String get taskDetailsDecline => 'رفض';

  @override
  String get taskDetailsWithdraw => 'Withdraw my application';

  @override
  String get taskDetailsWithdrawTitle => 'Withdraw your application?';

  @override
  String get taskDetailsWithdrawMessage =>
      'The client will no longer see it. You can apply again while the task is open.';

  @override
  String get taskDetailsWithdrawn => 'Application withdrawn.';

  @override
  String get taskDetailsMarkDone => 'تحديد كمنجزة';

  @override
  String get taskDetailsAwaitingConfirmation => 'بانتظار التأكيد';

  @override
  String get taskDetailsUnavailable => 'المهمة لم تعد متاحة';

  @override
  String get taskDetailsEdit => 'تعديل';

  @override
  String get taskDetailsClose => 'إغلاق المهمة';

  @override
  String get taskDetailsCancel => 'إلغاء المهمة';

  @override
  String get taskDetailsReport => 'إبلاغ';

  @override
  String get taskDetailsBack => 'رجوع';

  @override
  String get taskDetailsMarkDoneTitle => 'تحديد المهمة كمنجزة؟';

  @override
  String get taskDetailsMarkDoneMessage =>
      'سيتعين على العميل تأكيد إنجاز المهمة.';

  @override
  String get taskDetailsConfirmDoneTitle => 'تأكيد الإنجاز؟';

  @override
  String taskDetailsConfirmDoneMessage(String name) {
    return 'تؤكد أن $name أنجز المهمة. يمكنك بعدها تقييم التعامل.';
  }

  @override
  String get taskDetailsCloseTitle => 'إغلاق المهمة؟';

  @override
  String get taskDetailsCloseMessage =>
      'لن تظهر بعد الآن وسيتم إعلام المتقدمين.';

  @override
  String get taskDetailsCancelTitle => 'إلغاء المهمة';

  @override
  String get taskDetailsCancelMessage =>
      'سيتم إعلام الطرف الآخر. اشرح السبب باختصار.';

  @override
  String get taskDetailsCancelReasonLabel => 'السبب';

  @override
  String get taskDetailsCancelReasonHint =>
      'مثال: لم أعد متاحًا في هذا التاريخ.';

  @override
  String get taskDetailsDeclineTitle => 'رفض هذا الطلب؟';

  @override
  String get taskDetailsDeclineMessage =>
      'سيتم إعلام العميل بأنك لن تتولى هذه المهمة.';

  @override
  String get taskDetailsMarkedDone => 'تم تحديد المهمة كمنجزة.';

  @override
  String get taskDetailsConfirmed => 'تم إنجاز المهمة. شكرًا!';

  @override
  String get taskDetailsCancelled => 'تم إلغاء المهمة.';

  @override
  String get taskDetailsClosed => 'تم إغلاق المهمة.';

  @override
  String get taskDetailsAccepted => 'تم قبول الطلب، وأُسندت إليك المهمة.';

  @override
  String get taskDetailsDeclined => 'تم رفض الطلب.';

  @override
  String get postTaskTitle => 'نشر مهمة';

  @override
  String get postTaskEditTitle => 'تعديل المهمة';

  @override
  String postTaskStepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String postTaskDirectSubtitle(String step) {
    return 'طلب مباشر · $step';
  }

  @override
  String get postTaskStepDescription => 'الوصف';

  @override
  String get postTaskStepDetails => 'التفاصيل';

  @override
  String get postTaskStepBudget => 'الميزانية والمدة';

  @override
  String get postTaskSelectedProvider => 'مقدّم الخدمة المختار';

  @override
  String get postTaskDirectHint => 'سيُرسل طلبك إلى مقدّم الخدمة هذا فقط.';

  @override
  String get postTaskStep1Title => 'ما الذي تحتاجه؟';

  @override
  String get postTaskStep1Subtitle => 'اختر فئة وأعطِ مهمتك عنوانًا.';

  @override
  String get postTaskCategory => 'الفئة';

  @override
  String get postTaskCategoryRequired => 'اختر فئة.';

  @override
  String get postTaskTaskTitle => 'عنوان المهمة';

  @override
  String get postTaskTaskTitleHint => 'مثال: دروس رياضيات في الجزائر العاصمة';

  @override
  String get postTaskTaskTitleHelper => 'عنوان قصير ودقيق.';

  @override
  String get postTaskTaskTitleRequired => 'أعطِ مهمتك عنوانًا.';

  @override
  String get postTaskStep2Title => 'أضف التفاصيل';

  @override
  String get postTaskDescription => 'الوصف';

  @override
  String get postTaskDescriptionHint => 'صف ما تنتظره وما يجب تسليمه.';

  @override
  String get postTaskDescriptionRequired => 'صف مهمتك.';

  @override
  String get postTaskMode => 'طريقة الإنجاز';

  @override
  String get postTaskCity => 'المدينة';

  @override
  String get postTaskCityHint => 'اختر المدينة';

  @override
  String get postTaskCityRequired => 'اختر مدينة للمهمة الحضورية.';

  @override
  String get postTaskUseLocation => 'استخدام موقعي';

  @override
  String get postTaskLocationDenied => 'تم رفض إذن الموقع.';

  @override
  String get postTaskLocationUnavailable =>
      'الموقع غير متاح. اختر المدينة يدويًا.';

  @override
  String get postTaskStep3Title => 'الميزانية والمدة';

  @override
  String get postTaskBudget => 'ميزانيتك';

  @override
  String get postTaskBudgetHint => 'مثال: 2000';

  @override
  String get postTaskBudgetRequired => 'حدّد الميزانية.';

  @override
  String get postTaskDeadline => 'الموعد النهائي';

  @override
  String get postTaskDeadlineHint => 'اختر تاريخًا';

  @override
  String postTaskDeadlineHelper(String left) {
    return '$left · ابتداءً من اليوم';
  }

  @override
  String get postTaskDeadlineRequired => 'اختر تاريخًا ابتداءً من اليوم.';

  @override
  String get postTaskSummary => 'الملخص';

  @override
  String get postTaskEditStep => 'تعديل';

  @override
  String get postTaskContinue => 'متابعة';

  @override
  String get postTaskPublish => 'نشر المهمة';

  @override
  String get postTaskSendRequest => 'إرسال الطلب';

  @override
  String get postTaskSave => 'حفظ';

  @override
  String get postTaskPublished => 'تم نشر المهمة.';

  @override
  String get postTaskSent => 'تم إرسال الطلب.';

  @override
  String get postTaskSaved => 'تم تعديل المهمة.';

  @override
  String get postTaskDraftRestored => 'تمت استعادة المسودة.';

  @override
  String get postTaskDiscardTitle => 'التخلي عن المسودة؟';

  @override
  String get postTaskDiscardMessage => 'ستفقد ما أدخلته.';

  @override
  String get postTaskDiscardConfirm => 'تخلٍّ';

  @override
  String get postTaskDiscardCancel => 'متابعة';

  @override
  String get rateTitle => 'التقييم وإبداء الرأي';

  @override
  String get rateSubtitle => 'مهمة منجزة';

  @override
  String rateQuestion(String name) {
    return 'كيف كانت المهمة مع $name؟';
  }

  @override
  String get rateChoose => 'اختر تقييمًا من 1 إلى 5';

  @override
  String rateChosen(int stars, String word) {
    return '$stars / 5 · $word';
  }

  @override
  String rateStarLabel(int stars) {
    return '$stars من 5';
  }

  @override
  String get rateLabel1 => 'سيئ';

  @override
  String get rateLabel2 => 'متوسط';

  @override
  String get rateLabel3 => 'جيد';

  @override
  String get rateLabel4 => 'جيد جدًا';

  @override
  String get rateLabel5 => 'ممتاز';

  @override
  String get rateCommentLabel => 'رأيك (اختياري)';

  @override
  String get rateCommentHint => 'شارك تجربتك…';

  @override
  String get rateVisibilityRule => 'يظهر رأيك بعد أن يقيّم كلاكما الآخر.';

  @override
  String get rateSend => 'إرسال رأيي';

  @override
  String get rateLater => 'لاحقًا';

  @override
  String get rateThanks => 'شكرًا على رأيك!';

  @override
  String rateSaved(int stars, String name) {
    return 'تم تسجيل تقييمك $stars / 5 لـ $name.';
  }

  @override
  String get rateAlreadySent => 'لقد قيّمت هذه المهمة من قبل.';

  @override
  String rateVisibleLater(String name) {
    return 'سيظهر رأيك عندما يقيّم $name أيضًا.';
  }

  @override
  String get rateNowVisible => 'قيّم كلاكما الآخر: آراؤكما ظاهرة الآن.';

  @override
  String get rateSeeMyTasks => 'عرض مهامي';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsPreferences => 'التفضيلات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsReminders => 'تذكيرات المواعيد';

  @override
  String get settingsRemindersSubtitle =>
      'إشعار في اليوم السابق لكل موعد نهائي.';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get settingsBadges => 'شارات التوثيق';

  @override
  String get settingsBlockedUsers => 'المستخدمون المحظورون';

  @override
  String get settingsSignOut => 'تسجيل الخروج';

  @override
  String get settingsSignOutTitle => 'تسجيل الخروج؟';

  @override
  String get settingsSignOutMessage => 'يمكنك تسجيل الدخول مجددًا برقم هاتفك.';

  @override
  String get settingsDeleteAccount => 'حذف حسابي';

  @override
  String get settingsDeleteTitle => 'حذف حسابك؟';

  @override
  String get settingsDeleteMessage =>
      'سيتم مسح اسمك وصورتك ومهاراتك وشاراتك ورقمك، وستُغلق مهامك المفتوحة وطلباتك المعلّقة. هذا الإجراء نهائي.';

  @override
  String get settingsDeleteConfirm => 'حذف';

  @override
  String get settingsCancel => 'إلغاء';

  @override
  String settingsVersion(String version) {
    return 'Tasky · الإصدار $version';
  }

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonCopy => 'نسخ';

  @override
  String get commonCopied => 'تم النسخ إلى الحافظة.';

  @override
  String get commonSeeMore => 'عرض المزيد';

  @override
  String get commonOfflineBanner => 'غير متصل · بيانات محفوظة';

  @override
  String get tasksBrowseTitle => 'تصفح المهام';

  @override
  String get tasksBrowseHint => 'ابحث عن مهمة…';

  @override
  String get tasksBrowseFilters => 'الفلاتر';

  @override
  String get tasksBrowseAllCategories => 'الكل';

  @override
  String get tasksBrowseResults => 'النتائج';

  @override
  String get tasksBrowseEmptyTitle => 'لم يتم العثور على مهام';

  @override
  String get tasksBrowseEmptyMessage => 'جرّب كلمة أخرى أو أزل بعض الفلاتر.';

  @override
  String get tasksBrowseShowMore => 'عرض المزيد من المهام';

  @override
  String get tasksBrowseFilterTitle => 'تصفية المهام';

  @override
  String get tasksBrowseCategories => 'الفئات';

  @override
  String get tasksBrowseBudget => 'الميزانية (دج)';

  @override
  String get tasksBrowseBudgetMin => 'الحد الأدنى';

  @override
  String get tasksBrowseBudgetMax => 'الحد الأقصى';

  @override
  String get tasksBrowseMode => 'طريقة العمل';

  @override
  String get tasksBrowseAllModes => 'الكل';

  @override
  String get tasksBrowseCity => 'المدينة';

  @override
  String get tasksBrowseDeadline => 'الموعد النهائي';

  @override
  String get tasksBrowseDeadlineAny => 'الكل';

  @override
  String get tasksBrowseDeadlineWeek => 'هذا الأسبوع';

  @override
  String get tasksBrowseDeadlineMonth => 'هذا الشهر';

  @override
  String get tasksBrowseReset => 'إعادة تعيين';

  @override
  String get tasksBrowseShowResults => 'عرض النتائج';

  @override
  String tasksBrowseResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة',
      few: '$count مهام',
      two: 'مهمتان',
      one: 'مهمة واحدة',
      zero: 'لا توجد مهام',
    );
    return '$_temp0';
  }

  @override
  String tasksBrowsePostedBy(String name) {
    return 'نشرها $name';
  }

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationsToday => 'اليوم';

  @override
  String get notificationsEarlier => 'سابقًا';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات';

  @override
  String get notificationsEmptyMessage =>
      'ستظهر هنا الطلبات الجديدة والتذكيرات.';

  @override
  String get notificationsSomeone => 'شخص ما';

  @override
  String get notificationsUnknownTask => 'مهمة';

  @override
  String notificationsNewApplication(String actor, String task) {
    return '$actor تقدّم لمهمة «$task».';
  }

  @override
  String notificationsApplicationAccepted(String task) {
    return 'تم قبول ترشيحك لمهمة «$task».';
  }

  @override
  String notificationsApplicationNotSelected(String task) {
    return 'لم يتم اختيار ترشيحك لمهمة «$task».';
  }

  @override
  String notificationsDirectRequest(String actor, String task) {
    return '$actor أرسل لك طلبًا مباشرًا لمهمة «$task».';
  }

  @override
  String notificationsDirectRequestAccepted(String actor, String task) {
    return '$actor قبل طلبك لمهمة «$task».';
  }

  @override
  String notificationsTaskMarkedDone(String actor, String task) {
    return '$actor أنهى مهمة «$task».';
  }

  @override
  String notificationsTaskCancelled(String task) {
    return 'تم إلغاء «$task».';
  }

  @override
  String notificationsReviewReminder(String actor, String task) {
    return 'لا تنس تقييم $actor لمهمة «$task».';
  }

  @override
  String notificationsDeadlineReminder(String task) {
    return '«$task» يقترب موعدها النهائي.';
  }

  @override
  String notificationsUnansweredApplications(String task) {
    return 'هناك ترشيحات تنتظر ردك على «$task».';
  }

  @override
  String get applyTitle => 'التقديم على هذه المهمة';

  @override
  String get applyMessageLabel => 'رسالتك';

  @override
  String get applyMessageHint => 'اشرح باختصار كيف ستنفذ المهمة.';

  @override
  String get applyMessageHelper => 'بين 10 و300 حرف.';

  @override
  String get applySend => 'إرسال ترشيحي';

  @override
  String get applySent => 'تم إرسال الترشيح.';

  @override
  String get applicationsTitle => 'الترشيحات';

  @override
  String applicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ترشيحًا',
      few: '$count ترشيحات',
      two: 'ترشيحان',
      one: 'ترشيح واحد',
      zero: 'لا توجد ترشيحات',
    );
    return '$_temp0';
  }

  @override
  String get applicationsSortNewest => 'الأحدث';

  @override
  String get applicationsSortBest => 'الأفضل تقييمًا';

  @override
  String get applicationsEmptyTitle => 'لا توجد ترشيحات';

  @override
  String get applicationsEmptyMessage =>
      'لا توجد ترشيحات حتى الآن. سنُعلمك عند وصولها.';

  @override
  String get applicationsAccept => 'قبول';

  @override
  String get applicationsAccepted => 'تم قبول الترشيح وأُسندت المهمة.';

  @override
  String get applicationsAssigned => 'المهمة مُسندة';

  @override
  String get applicationsAlreadyHandled => 'تمت معالجة هذا الترشيح بالفعل.';

  @override
  String acceptTitle(String name) {
    return 'قبول $name؟';
  }

  @override
  String acceptMessage(String name) {
    return 'ستُسند المهمة إلى $name وسيُبلّغ باقي المترشحين وستظهر لكما معلومات الاتصال ببعضكما.';
  }

  @override
  String get acceptConfirm => 'تأكيد';

  @override
  String get myTasksSubtitle => 'تابع مهامك من النشر إلى التقييم.';

  @override
  String get myTasksTabOpen => 'مفتوحة';

  @override
  String get myTasksTabAssigned => 'مُسندة';

  @override
  String get myTasksTabCompleted => 'مكتملة';

  @override
  String get myTasksTabCancelled => 'ملغاة';

  @override
  String get myTasksEmptyOpenTitle => 'لا توجد مهام مفتوحة';

  @override
  String get myTasksEmptyOpenClient => 'انشر مهمة لتصلك ترشيحات.';

  @override
  String get myTasksEmptyOpenProvider => 'تصفح المهام وقدّم على ما يناسبك.';

  @override
  String get myTasksEmptyAssignedTitle => 'لا توجد مهام مُسندة';

  @override
  String get myTasksEmptyAssignedMessage => 'ستظهر هنا المهام الجارية.';

  @override
  String get myTasksEmptyCompletedTitle => 'لا توجد مهام مكتملة';

  @override
  String get myTasksEmptyCompletedMessage => 'ستظهر هنا مهامك المكتملة.';

  @override
  String get myTasksEmptyCancelledTitle => 'لا توجد مهام ملغاة';

  @override
  String get myTasksEmptyCancelledMessage => 'ستظهر هنا المهام الملغاة.';

  @override
  String myTasksApplicationsShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ترشيحًا',
      few: '$count ترشيحات',
      two: 'ترشيحان',
      one: 'ترشيح واحد',
      zero: 'لا توجد ترشيحات',
    );
    return '$_temp0';
  }

  @override
  String get myTasksAssigned => 'المهمة مُسندة';

  @override
  String get myTasksApplied => 'تم إرسال الترشيح';

  @override
  String get myTasksDirectRequest => 'طلب مباشر';

  @override
  String get myTasksNotSelected => 'لم يتم اختيارك';

  @override
  String myTasksDeadline(String date) {
    return 'الموعد النهائي في $date';
  }

  @override
  String get messagesSubtitle => 'محادثاتك حسب المهمة.';

  @override
  String get messagesEmptyTitle => 'لا توجد محادثات';

  @override
  String get messagesEmptyMessage => 'تُفتح المحادثة عند إسناد المهمة.';

  @override
  String get messagesNoMessage => 'لا توجد رسائل بعد.';

  @override
  String messagesYou(String text) {
    return 'أنت: $text';
  }

  @override
  String get chatFallbackTitle => 'محادثة';

  @override
  String get chatViewTask => 'عرض المهمة';

  @override
  String get chatInputHint => 'اكتب رسالة…';

  @override
  String get chatSend => 'إرسال';

  @override
  String get chatClosed => 'هذه المحادثة مغلقة: المهمة مكتملة أو ملغاة.';

  @override
  String get chatEmpty => 'ابدأ المحادثة بتحية.';

  @override
  String get chatBlock => 'حظر';

  @override
  String get chatReport => 'إبلاغ';

  @override
  String get chatViewProfile => 'عرض الملف';

  @override
  String get chatContact => 'معلومات الاتصال';

  @override
  String get contactSheetTitle => 'معلومات الاتصال';

  @override
  String get contactPrivacy => 'تظهر هذه المعلومات لطرفي المهمة فقط.';

  @override
  String get contactCall => 'اتصال';

  @override
  String get contactWhatsapp => 'واتساب';

  @override
  String get contactTelegram => 'تيليغرام';

  @override
  String get contactCopyNumber => 'نسخ الرقم';

  @override
  String get contactCopyLink => 'نسخ الرابط';

  @override
  String get contactCopied => 'تم النسخ إلى الحافظة.';

  @override
  String get contactUnavailable => 'لا توجد معلومات اتصال متاحة.';

  @override
  String get reportTitle => 'إبلاغ';

  @override
  String reportTitleUser(String name) {
    return 'الإبلاغ عن $name';
  }

  @override
  String get reportReasonScam => 'احتيال أو نصب';

  @override
  String get reportReasonFakeProfile => 'ملف وهمي';

  @override
  String get reportReasonInappropriate => 'محتوى غير لائق';

  @override
  String get reportReasonHarassment => 'تحرش';

  @override
  String get reportReasonUnsafe => 'لقاء خطير';

  @override
  String get reportReasonOther => 'أخرى';

  @override
  String get reportNoteLabel => 'تفاصيل (اختياري)';

  @override
  String get reportNoteHint => 'صف المشكلة…';

  @override
  String get reportAlsoBlock => 'حظر هذا الشخص أيضًا';

  @override
  String get reportSend => 'إرسال الإبلاغ';

  @override
  String get reportSent => 'تم إرسال الإبلاغ. شكرًا.';

  @override
  String get reportChooseReason => 'اختر سببًا.';

  @override
  String get reportBlockedToo => 'تم حظر الشخص أيضًا.';

  @override
  String blockTitle(String name) {
    return 'حظر $name؟';
  }

  @override
  String get blockMessage =>
      'لن ترى مهامه أو ترشيحاته أو رسائله، ولن يرى مهامك أو ترشيحاتك أو رسائلك. يمكنك إلغاء الحظر من الإعدادات.';

  @override
  String get blockConfirm => 'حظر';

  @override
  String blockedMessage(String name) {
    return 'تم حظر $name.';
  }

  @override
  String get blockedUsersEmptyTitle => 'لا يوجد مستخدمون محظورون';

  @override
  String get blockedUsersEmptyMessage => 'سيظهر هنا من تحظرهم.';

  @override
  String get blockedUsersUnblock => 'إلغاء الحظر';

  @override
  String blockedUsersUnblocked(String name) {
    return 'تم إلغاء حظر $name.';
  }

  @override
  String blockedUsersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مستخدمًا',
      few: '$count مستخدمين',
      two: 'مستخدمان',
      one: 'مستخدم واحد',
      zero: 'لا يوجد مستخدمون',
    );
    return '$_temp0';
  }

  @override
  String tasksBrowseShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض $count مهمة',
      few: 'عرض $count مهام',
      two: 'عرض مهمتين',
      one: 'عرض مهمة واحدة',
      zero: 'عرض النتائج',
    );
    return '$_temp0';
  }

  @override
  String get myTasksTabApplied => 'ترشيحاتي';

  @override
  String get myTasksEmptyAppliedTitle => 'لا توجد ترشيحات';

  @override
  String get myTasksEmptyAppliedMessage => 'تصفح المهام وقدّم على ما يناسبك.';

  @override
  String contactTitleName(String name) {
    return 'الاتصال بـ $name';
  }

  @override
  String get myTasksRequestChip => 'طلب';

  @override
  String get settingsSafetyTips => 'نصائح السلامة';

  @override
  String get settingsSafetyBody =>
      'التقِ في مكان عام. أخبر شخصًا مقربًا قبل الموعد. لا تدفع أبدًا مسبقًا خارج التطبيق. أبلغ عن أي سلوك مشبوه من قائمة ⋮.';

  @override
  String get settingsTerms => 'الشروط والخصوصية';

  @override
  String get settingsTermsBody =>
      'Tasky مشروع أكاديمي في ENSIA. بيانات العرض محفوظة محليًا على هذا الجهاز. باستخدامك التطبيق فإنك توافق على احترام المستخدمين الآخرين وعدم نشر محتوى غير قانوني أو خطير.';
}

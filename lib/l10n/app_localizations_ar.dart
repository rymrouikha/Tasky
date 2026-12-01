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
  String get authPhoneTitle => 'رقم هاتفك';

  @override
  String get authPhoneSubtitle => 'سنرسل لك رمزًا من 6 أرقام عبر رسالة قصيرة.';

  @override
  String get authPhoneLabel => 'رقم الهاتف';

  @override
  String get authPhoneHint => '5XX XX XX XX';

  @override
  String get authPhoneInvalid => 'أدخل الأرقام التسعة بعد ‎+213.';

  @override
  String get authPhonePrivacyTitle => 'رقمك يبقى خاصًا';

  @override
  String get authPhonePrivacyMessage =>
      'لا يظهر أبدًا في ملفك الشخصي، ولا تتم مشاركته إلا مع الشخص الذي تعمل معه بعد إسناد المهمة.';

  @override
  String get authPhoneSendCode => 'استلام الرمز';

  @override
  String get authCodeTitle => 'أدخل الرمز';

  @override
  String authCodeSubtitle(String phone) {
    return 'أرسلنا رمزًا من 6 أرقام إلى $phone.';
  }

  @override
  String get authCodeFieldLabel => 'رمز من 6 أرقام';

  @override
  String get authCodeWrong => 'الرمز غير صحيح. تحقق منه وأعد المحاولة.';

  @override
  String get authCodeResend => 'إعادة إرسال الرمز';

  @override
  String authCodeResendIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ث';
  }

  @override
  String get authCodeResent => 'تم إرسال رمز جديد.';

  @override
  String get authCodeChangeNumber => 'تغيير الرقم';

  @override
  String get authCodeSafetyMessage =>
      'لن يطلب منك Tasky هذا الرمز أبدًا. لا تشاركه مع أي أحد.';

  @override
  String get authCodeVerify => 'تحقق';

  @override
  String get authDetailsTitle => 'معلوماتك';

  @override
  String get authDetailsSubtitle => 'هذا ما سيراه الآخرون في ملفك الشخصي.';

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
  String get authDetailsTerms =>
      'أوافق على شروط الاستخدام وسياسة الخصوصية الخاصة بـ Tasky.';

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
}

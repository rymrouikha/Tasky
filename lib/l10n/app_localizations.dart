import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('ar'),
    Locale('en'),
  ];

  /// Application display name shown in the OS switcher and root MaterialApp.
  ///
  /// In fr, this message translates to:
  /// **'Tasky'**
  String get appTitle;

  /// Short tagline describing Tasky's local task marketplace.
  ///
  /// In fr, this message translates to:
  /// **'L\'aide locale, à une tâche près'**
  String get appTagline;

  /// Task category label (shared by tiles, chips, cards).
  ///
  /// In fr, this message translates to:
  /// **'Design'**
  String get commonCategoryDesign;

  /// No description provided for @commonCategoryPhotoVideo.
  ///
  /// In fr, this message translates to:
  /// **'Photo & vidéo'**
  String get commonCategoryPhotoVideo;

  /// No description provided for @commonCategoryTranslation.
  ///
  /// In fr, this message translates to:
  /// **'Traduction'**
  String get commonCategoryTranslation;

  /// No description provided for @commonCategoryWriting.
  ///
  /// In fr, this message translates to:
  /// **'Rédaction'**
  String get commonCategoryWriting;

  /// No description provided for @commonCategoryPresentations.
  ///
  /// In fr, this message translates to:
  /// **'Présentations'**
  String get commonCategoryPresentations;

  /// No description provided for @commonCategoryTechCode.
  ///
  /// In fr, this message translates to:
  /// **'Tech & code'**
  String get commonCategoryTechCode;

  /// No description provided for @commonCategoryTutoring.
  ///
  /// In fr, this message translates to:
  /// **'Tutorat'**
  String get commonCategoryTutoring;

  /// No description provided for @commonCategoryOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get commonCategoryOther;

  /// No description provided for @commonStatusOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouverte'**
  String get commonStatusOpen;

  /// Task status label (status chip, tabs).
  ///
  /// In fr, this message translates to:
  /// **'Attribuée'**
  String get commonStatusAssigned;

  /// No description provided for @commonStatusCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get commonStatusCompleted;

  /// No description provided for @commonStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get commonStatusCancelled;

  /// Verification badge label.
  ///
  /// In fr, this message translates to:
  /// **'Étudiant vérifié'**
  String get commonBadgeStudent;

  /// No description provided for @commonBadgeId.
  ///
  /// In fr, this message translates to:
  /// **'ID vérifié'**
  String get commonBadgeId;

  /// Amount in Algerian dinars; amount is already formatted.
  ///
  /// In fr, this message translates to:
  /// **'{amount} DZD'**
  String commonAmountDzd(String amount);

  /// No description provided for @commonTimeJustNow.
  ///
  /// In fr, this message translates to:
  /// **'À l\'instant'**
  String get commonTimeJustNow;

  /// No description provided for @commonTimeMinutesAgo.
  ///
  /// In fr, this message translates to:
  /// **'il y a {count} min'**
  String commonTimeMinutesAgo(int count);

  /// No description provided for @commonTimeHoursAgo.
  ///
  /// In fr, this message translates to:
  /// **'il y a {count} h'**
  String commonTimeHoursAgo(int count);

  /// No description provided for @commonTimeDaysAgo.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{hier} other{il y a {count} jours}}'**
  String commonTimeDaysAgo(int count);

  /// No description provided for @commonTimeToday.
  ///
  /// In fr, this message translates to:
  /// **'aujourd\'hui'**
  String get commonTimeToday;

  /// Time left before a deadline.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{demain} other{dans {count} jours}}'**
  String commonTimeDaysLeft(int count);

  /// No description provided for @commonTimeOverdue.
  ///
  /// In fr, this message translates to:
  /// **'en retard'**
  String get commonTimeOverdue;

  /// No description provided for @commonErrorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue'**
  String get commonErrorTitle;

  /// No description provided for @commonErrorMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre connexion puis réessayez.'**
  String get commonErrorMessage;

  /// No description provided for @commonRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// A1 welcome screen, under the Tasky name.
  ///
  /// In fr, this message translates to:
  /// **'Trouvez de l\'aide près de chez vous, ou proposez vos compétences.'**
  String get authWelcomeSubtitle;

  /// No description provided for @authWelcomeChooseLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre langue'**
  String get authWelcomeChooseLanguage;

  /// Language name in its own script; same in every locale.
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get authLanguageArabic;

  /// No description provided for @authLanguageFrench.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get authLanguageFrench;

  /// Language name in its own script; same in every locale.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get authLanguageEnglish;

  /// No description provided for @authPhoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur Tasky'**
  String get authPhoneTitle;

  /// No description provided for @authPhoneSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous ou créez un compte avec votre numéro de téléphone.'**
  String get authPhoneSubtitle;

  /// No description provided for @authPhoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone'**
  String get authPhoneLabel;

  /// No description provided for @authPhoneHint.
  ///
  /// In fr, this message translates to:
  /// **'5XX XXX XXX'**
  String get authPhoneHint;

  /// No description provided for @authPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez les 9 chiffres après +213.'**
  String get authPhoneInvalid;

  /// No description provided for @authCodeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre numéro'**
  String get authCodeTitle;

  /// A3; the phone number is shown in bold on the next line.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le code à 6 chiffres envoyé au'**
  String get authCodeSubtitle;

  /// No description provided for @authCodeFieldLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code SMS'**
  String get authCodeFieldLabel;

  /// No description provided for @authCodeWrong.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect. Vérifiez-le et réessayez.'**
  String get authCodeWrong;

  /// No description provided for @authCodeResend.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code'**
  String get authCodeResend;

  /// A3 countdown; time is mm:ss, e.g. 00:30.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code dans {time}'**
  String authCodeResendIn(String time);

  /// No description provided for @authCodeResent.
  ///
  /// In fr, this message translates to:
  /// **'Un nouveau code a été envoyé.'**
  String get authCodeResent;

  /// No description provided for @authCodeChangeNumber.
  ///
  /// In fr, this message translates to:
  /// **'Changer de numéro'**
  String get authCodeChangeNumber;

  /// No description provided for @authCodeSafetyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Tasky ne vous demandera jamais ce code par téléphone.'**
  String get authCodeSafetyMessage;

  /// No description provided for @authCodeVerify.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier et continuer'**
  String get authCodeVerify;

  /// No description provided for @authDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un profil, et c\'est parti'**
  String get authDetailsTitle;

  /// No description provided for @authDetailsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre numéro est vérifié. Présentez-vous à la communauté Tasky.'**
  String get authDetailsSubtitle;

  /// No description provided for @authDetailsNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get authDetailsNameLabel;

  /// No description provided for @authDetailsNameHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. Amina Belkacem'**
  String get authDetailsNameHint;

  /// No description provided for @authDetailsNameTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre nom (2 caractères minimum).'**
  String get authDetailsNameTooShort;

  /// No description provided for @authDetailsCityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get authDetailsCityLabel;

  /// No description provided for @authDetailsCityHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre ville'**
  String get authDetailsCityHint;

  /// No description provided for @authDetailsCityRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une ville.'**
  String get authDetailsCityRequired;

  /// No description provided for @authDetailsTermsRequired.
  ///
  /// In fr, this message translates to:
  /// **'Acceptez les conditions pour continuer.'**
  String get authDetailsTermsRequired;

  /// No description provided for @authDetailsCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get authDetailsCreate;

  /// No description provided for @authModeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Comment allez-vous utiliser Tasky ?'**
  String get authModeTitle;

  /// No description provided for @authModeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez changer à tout moment depuis l\'accueil.'**
  String get authModeSubtitle;

  /// No description provided for @authModeClientTitle.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai besoin d\'aide'**
  String get authModeClientTitle;

  /// No description provided for @authModeClientMessage.
  ///
  /// In fr, this message translates to:
  /// **'Publiez une tâche et recevez des candidatures.'**
  String get authModeClientMessage;

  /// No description provided for @authModeProviderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Je propose mes compétences'**
  String get authModeProviderTitle;

  /// No description provided for @authModeProviderMessage.
  ///
  /// In fr, this message translates to:
  /// **'Trouvez des tâches près de chez vous et gagnez de l\'argent.'**
  String get authModeProviderMessage;

  /// No description provided for @authModeLater.
  ///
  /// In fr, this message translates to:
  /// **'Je déciderai plus tard'**
  String get authModeLater;

  /// No description provided for @authSkillsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez vos compétences'**
  String get authSkillsTitle;

  /// No description provided for @authSkillsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Nous vous montrerons d\'abord les tâches de ces catégories. Vous pourrez les modifier depuis votre profil.'**
  String get authSkillsSubtitle;

  /// No description provided for @authSkillsContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get authSkillsContinue;

  /// No description provided for @authSkillsSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get authSkillsSkip;

  /// No description provided for @authPhoneHelper.
  ///
  /// In fr, this message translates to:
  /// **'Un code de vérification vous sera envoyé par SMS.'**
  String get authPhoneHelper;

  /// No description provided for @authPhoneSafeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Simple et sécurisé'**
  String get authPhoneSafeTitle;

  /// No description provided for @authPhoneSafeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun mot de passe à retenir. Votre numéro reste privé.'**
  String get authPhoneSafeMessage;

  /// No description provided for @authPhoneNewQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau sur Tasky ?'**
  String get authPhoneNewQuestion;

  /// No description provided for @authPhoneCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get authPhoneCreateAccount;

  /// No description provided for @authPhoneContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get authPhoneContinue;

  /// No description provided for @authCodeNetworkHint.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez aussi que votre téléphone capte le réseau.'**
  String get authCodeNetworkHint;

  /// No description provided for @authCodeSafetyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gardez votre code secret'**
  String get authCodeSafetyTitle;

  /// No description provided for @authDetailsPhotoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get authDetailsPhotoTitle;

  /// No description provided for @authDetailsPhotoSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif · À compléter plus tard'**
  String get authDetailsPhotoSubtitle;

  /// A4 terms sentence = Before + TermsLink + Between + PrivacyLink + After; the two links are underlined.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte les '**
  String get authDetailsTermsBefore;

  /// No description provided for @authDetailsTermsLink.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get authDetailsTermsLink;

  /// No description provided for @authDetailsTermsBetween.
  ///
  /// In fr, this message translates to:
  /// **' et la '**
  String get authDetailsTermsBetween;

  /// No description provided for @authDetailsPrivacyLink.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get authDetailsPrivacyLink;

  /// No description provided for @authDetailsTermsAfter.
  ///
  /// In fr, this message translates to:
  /// **'.'**
  String get authDetailsTermsAfter;

  /// No description provided for @authDetailsHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ?'**
  String get authDetailsHaveAccount;

  /// No description provided for @authDetailsSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get authDetailsSignIn;

  /// Shown when a button leads to something not built yet.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible.'**
  String get authComingSoon;

  /// Shown when a button leads to a screen that is not built yet.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible.'**
  String get commonComingSoon;

  /// No description provided for @profileMyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get profileMyTitle;

  /// No description provided for @profilePublicTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profilePublicTitle;

  /// No description provided for @profileSettingsTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get profileSettingsTooltip;

  /// No description provided for @profileMoreTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'options'**
  String get profileMoreTooltip;

  /// No description provided for @profileDeletedAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte supprimé'**
  String get profileDeletedAccount;

  /// No description provided for @profileEditButton.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get profileEditButton;

  /// No description provided for @profileGetVerified.
  ///
  /// In fr, this message translates to:
  /// **'Faire vérifier mon profil'**
  String get profileGetVerified;

  /// No description provided for @profileGetVerifiedInReview.
  ///
  /// In fr, this message translates to:
  /// **'Une demande est en cours de vérification.'**
  String get profileGetVerifiedInReview;

  /// No description provided for @profileStatRating.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get profileStatRating;

  /// No description provided for @profileStatTasks.
  ///
  /// In fr, this message translates to:
  /// **'Tâches réalisées'**
  String get profileStatTasks;

  /// No description provided for @profileStatReviews.
  ///
  /// In fr, this message translates to:
  /// **'Avis'**
  String get profileStatReviews;

  /// No description provided for @profileNoRating.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get profileNoRating;

  /// No description provided for @profileSkillsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Compétences'**
  String get profileSkillsTitle;

  /// No description provided for @profileNoSkills.
  ///
  /// In fr, this message translates to:
  /// **'Aucune compétence pour le moment.'**
  String get profileNoSkills;

  /// No description provided for @profilePortfolioTitle.
  ///
  /// In fr, this message translates to:
  /// **'Portfolio'**
  String get profilePortfolioTitle;

  /// No description provided for @profileReviewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avis'**
  String get profileReviewsTitle;

  /// No description provided for @profileRoleProvider.
  ///
  /// In fr, this message translates to:
  /// **'En tant que prestataire'**
  String get profileRoleProvider;

  /// No description provided for @profileRoleClient.
  ///
  /// In fr, this message translates to:
  /// **'En tant que client'**
  String get profileRoleClient;

  /// No description provided for @profileReviewsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{(1 avis)} other{({count} avis)}}'**
  String profileReviewsCount(int count);

  /// No description provided for @profileNoReviewsAsProvider.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore d\'avis en tant que prestataire.'**
  String get profileNoReviewsAsProvider;

  /// No description provided for @profileNoReviewsAsClient.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore d\'avis en tant que client.'**
  String get profileNoReviewsAsClient;

  /// P2 main button.
  ///
  /// In fr, this message translates to:
  /// **'Engager'**
  String get profileHire;

  /// No description provided for @profileReport.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get profileReport;

  /// No description provided for @profileBlock.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer'**
  String get profileBlock;

  /// No description provided for @profileEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get profileEditTitle;

  /// No description provided for @profileEditChangePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Changer la photo'**
  String get profileEditChangePhoto;

  /// No description provided for @profileEditNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get profileEditNameLabel;

  /// No description provided for @profileEditNameError.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre nom (2 caractères minimum).'**
  String get profileEditNameError;

  /// No description provided for @profileEditCityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get profileEditCityLabel;

  /// No description provided for @profileEditBioLabel.
  ///
  /// In fr, this message translates to:
  /// **'Bio'**
  String get profileEditBioLabel;

  /// No description provided for @profileEditBioHint.
  ///
  /// In fr, this message translates to:
  /// **'Présentez-vous en quelques mots.'**
  String get profileEditBioHint;

  /// No description provided for @profileEditTelegramLabel.
  ///
  /// In fr, this message translates to:
  /// **'Telegram (facultatif)'**
  String get profileEditTelegramLabel;

  /// No description provided for @profileEditTelegramHint.
  ///
  /// In fr, this message translates to:
  /// **'nom_utilisateur'**
  String get profileEditTelegramHint;

  /// No description provided for @profileEditTelegramHelper.
  ///
  /// In fr, this message translates to:
  /// **'Partagé seulement après l\'attribution d\'une tâche.'**
  String get profileEditTelegramHelper;

  /// No description provided for @profileEditTelegramError.
  ///
  /// In fr, this message translates to:
  /// **'5 à 32 lettres, chiffres ou « _ ».'**
  String get profileEditTelegramError;

  /// No description provided for @profileEditSkillsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Compétences'**
  String get profileEditSkillsTitle;

  /// No description provided for @profileEditSkillsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les catégories dans lesquelles vous proposez votre aide.'**
  String get profileEditSkillsSubtitle;

  /// No description provided for @profileEditTagsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mots-clés'**
  String get profileEditTagsTitle;

  /// No description provided for @profileEditTagsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à {max} mots-clés, par exemple Canva ou Excel.'**
  String profileEditTagsSubtitle(int max);

  /// No description provided for @profileEditTagHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un mot-clé'**
  String get profileEditTagHint;

  /// No description provided for @profileEditTagAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get profileEditTagAdd;

  /// No description provided for @profileEditRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get profileEditRemove;

  /// No description provided for @profileEditPortfolioSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à {max} réalisations.'**
  String profileEditPortfolioSubtitle(int max);

  /// No description provided for @profileEditPortfolioAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get profileEditPortfolioAdd;

  /// No description provided for @profileEditPortfolioAddTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle réalisation'**
  String get profileEditPortfolioAddTitle;

  /// No description provided for @profileEditPortfolioItemLabel.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get profileEditPortfolioItemLabel;

  /// No description provided for @profileEditPortfolioItemHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. Affiche pour le club photo'**
  String get profileEditPortfolioItemHint;

  /// No description provided for @profileEditSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get profileEditSave;

  /// No description provided for @profileEditSaved.
  ///
  /// In fr, this message translates to:
  /// **'Profil enregistré.'**
  String get profileEditSaved;

  /// No description provided for @profileEditDiscardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quitter sans enregistrer ?'**
  String get profileEditDiscardTitle;

  /// No description provided for @profileEditDiscardMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vos modifications seront perdues.'**
  String get profileEditDiscardMessage;

  /// No description provided for @profileEditDiscardConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get profileEditDiscardConfirm;

  /// No description provided for @profileEditDiscardCancel.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get profileEditDiscardCancel;

  /// No description provided for @profileVerifyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérification du profil'**
  String get profileVerifyTitle;

  /// No description provided for @profileVerifyIntro.
  ///
  /// In fr, this message translates to:
  /// **'Faites vérifier votre statut étudiant ou votre identité pour rassurer les autres utilisateurs.'**
  String get profileVerifyIntro;

  /// No description provided for @profileVerifyStudentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Badge étudiant'**
  String get profileVerifyStudentTitle;

  /// No description provided for @profileVerifyStudentDescription.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez que vous êtes étudiant pour afficher le badge étudiant sur votre profil.'**
  String get profileVerifyStudentDescription;

  /// No description provided for @profileVerifyIdTitle.
  ///
  /// In fr, this message translates to:
  /// **'Badge identité'**
  String get profileVerifyIdTitle;

  /// No description provided for @profileVerifyIdDescription.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre identité pour renforcer la confiance sur votre profil.'**
  String get profileVerifyIdDescription;

  /// No description provided for @profileVerificationNotVerified.
  ///
  /// In fr, this message translates to:
  /// **'Non vérifié'**
  String get profileVerificationNotVerified;

  /// No description provided for @profileVerificationInReview.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get profileVerificationInReview;

  /// No description provided for @profileVerificationVerified.
  ///
  /// In fr, this message translates to:
  /// **'Vérifié'**
  String get profileVerificationVerified;

  /// No description provided for @profileVerificationRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusé'**
  String get profileVerificationRejected;

  /// No description provided for @profileVerifyVerifiedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce badge apparaît sur votre profil.'**
  String get profileVerifyVerifiedMessage;

  /// No description provided for @profileVerifyInReviewMessage.
  ///
  /// In fr, this message translates to:
  /// **'Nous vérifions votre demande. Vous recevrez une notification.'**
  String get profileVerifyInReviewMessage;

  /// reason is one of the profileRejection* sentences.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée : {reason} Vous pouvez réessayer.'**
  String profileVerifyRejectedMessage(String reason);

  /// No description provided for @profileRejectionUnreadablePhoto.
  ///
  /// In fr, this message translates to:
  /// **'la photo était illisible.'**
  String get profileRejectionUnreadablePhoto;

  /// No description provided for @profileRejectionNameMismatch.
  ///
  /// In fr, this message translates to:
  /// **'le nom ne correspond pas à votre profil.'**
  String get profileRejectionNameMismatch;

  /// No description provided for @profileRejectionExpiredDocument.
  ///
  /// In fr, this message translates to:
  /// **'le document a expiré.'**
  String get profileRejectionExpiredDocument;

  /// No description provided for @profileRejectionOther.
  ///
  /// In fr, this message translates to:
  /// **'le document n\'a pas pu être vérifié.'**
  String get profileRejectionOther;

  /// No description provided for @profileVerifyMethodEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail universitaire'**
  String get profileVerifyMethodEmail;

  /// No description provided for @profileVerifyMethodCard.
  ///
  /// In fr, this message translates to:
  /// **'Carte étudiant'**
  String get profileVerifyMethodCard;

  /// No description provided for @profileVerifyEmailLabel.
  ///
  /// In fr, this message translates to:
  /// **'E-mail universitaire'**
  String get profileVerifyEmailLabel;

  /// No description provided for @profileVerifyEmailHint.
  ///
  /// In fr, this message translates to:
  /// **'prenom.nom@univ.dz'**
  String get profileVerifyEmailHint;

  /// No description provided for @profileVerifyEmailError.
  ///
  /// In fr, this message translates to:
  /// **'Entrez une adresse e-mail valide.'**
  String get profileVerifyEmailError;

  /// No description provided for @profileVerifySendEmail.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien de vérification'**
  String get profileVerifySendEmail;

  /// No description provided for @profileVerifySent.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée.'**
  String get profileVerifySent;

  /// No description provided for @profileVerifyPrivacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos documents ne sont pas conservés'**
  String get profileVerifyPrivacyTitle;

  /// No description provided for @profileVerifyPrivacyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les photos sont supprimées après la vérification. Seul le badge est gardé.'**
  String get profileVerifyPrivacyMessage;

  /// No description provided for @profileAboutTitle.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get profileAboutTitle;

  /// No description provided for @profileCityCountry.
  ///
  /// In fr, this message translates to:
  /// **'{city}, Algérie'**
  String profileCityCountry(String city);

  /// Portfolio header counter, e.g. 2 / 6.
  ///
  /// In fr, this message translates to:
  /// **'{count} / {max}'**
  String profilePortfolioCount(int count, int max);

  /// value is already formatted, e.g. 4,95.
  ///
  /// In fr, this message translates to:
  /// **'{value} / 5'**
  String profileRatingOutOf5(String value);

  /// Reviews summary line, e.g. 48 avis · 4,95 / 5.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 avis · {rating} / 5} other{{count} avis · {rating} / 5}}'**
  String profileReviewsSummary(int count, String rating);

  /// No description provided for @profileSeeAllReviews.
  ///
  /// In fr, this message translates to:
  /// **'Voir les {count} avis'**
  String profileSeeAllReviews(int count);

  /// A review comment between quotation marks.
  ///
  /// In fr, this message translates to:
  /// **'« {comment} »'**
  String profileReviewQuote(String comment);

  /// No description provided for @profileVerifyCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Faites vérifier votre profil'**
  String get profileVerifyCardTitle;

  /// No description provided for @profileVerifyCardMessage.
  ///
  /// In fr, this message translates to:
  /// **'Obtenez les badges Étudiant et ID pour renforcer la confiance dans votre profil.'**
  String get profileVerifyCardMessage;

  /// No description provided for @profileVerifyHeading.
  ///
  /// In fr, this message translates to:
  /// **'Renforcez la confiance sur Tasky'**
  String get profileVerifyHeading;

  /// No description provided for @profileVerifyOneMethod.
  ///
  /// In fr, this message translates to:
  /// **'Une seule méthode suffit.'**
  String get profileVerifyOneMethod;

  /// No description provided for @profileVerifyIdDocument.
  ///
  /// In fr, this message translates to:
  /// **'Un document d\'identité'**
  String get profileVerifyIdDocument;

  /// No description provided for @profileVerifyChoosePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une photo'**
  String get profileVerifyChoosePhoto;

  /// H4 Find a provider.
  ///
  /// In fr, this message translates to:
  /// **'Trouver un prestataire'**
  String get providerSearchTitle;

  /// No description provided for @providerSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom ou compétence'**
  String get providerSearchHint;

  /// No description provided for @providerSearchCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get providerSearchCategory;

  /// No description provided for @providerSearchCity.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get providerSearchCity;

  /// No description provided for @providerSearchBadge.
  ///
  /// In fr, this message translates to:
  /// **'Badge'**
  String get providerSearchBadge;

  /// No description provided for @providerSearchRating4.
  ///
  /// In fr, this message translates to:
  /// **'Note 4+'**
  String get providerSearchRating4;

  /// No description provided for @providerSearchAllCategories.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les catégories'**
  String get providerSearchAllCategories;

  /// No description provided for @providerSearchAllCities.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les villes'**
  String get providerSearchAllCities;

  /// No description provided for @providerSearchAnyBadge.
  ///
  /// In fr, this message translates to:
  /// **'Tous les profils'**
  String get providerSearchAnyBadge;

  /// No description provided for @providerSearchResults.
  ///
  /// In fr, this message translates to:
  /// **'Résultats'**
  String get providerSearchResults;

  /// No description provided for @providerSearchNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get providerSearchNew;

  /// No description provided for @providerSearchTasksDone.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune tâche réalisée} =1{1 tâche réalisée} other{{count} tâches réalisées}}'**
  String providerSearchTasksDone(int count);

  /// No description provided for @providerSearchPage.
  ///
  /// In fr, this message translates to:
  /// **'Page {page} sur {total}'**
  String providerSearchPage(int page, int total);

  /// No description provided for @providerSearchPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Page précédente'**
  String get providerSearchPrevious;

  /// No description provided for @providerSearchNext.
  ///
  /// In fr, this message translates to:
  /// **'Page suivante'**
  String get providerSearchNext;

  /// No description provided for @providerSearchEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun prestataire trouvé'**
  String get providerSearchEmptyTitle;

  /// No description provided for @providerSearchEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre mot-clé ou retirez des filtres.'**
  String get providerSearchEmptyMessage;

  /// No description provided for @providerSearchReset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser les filtres'**
  String get providerSearchReset;

  /// Bottom bar tabs (H1/H2 shell).
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get homeTabHome;

  /// No description provided for @homeTabTasks.
  ///
  /// In fr, this message translates to:
  /// **'Mes Missions'**
  String get homeTabTasks;

  /// No description provided for @homeTabMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get homeTabMessages;

  /// No description provided for @homeTabProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get homeTabProfile;

  /// No description provided for @homeModeClient.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get homeModeClient;

  /// No description provided for @homeModeProvider.
  ///
  /// In fr, this message translates to:
  /// **'Prestataire'**
  String get homeModeProvider;

  /// No description provided for @homeNotificationsTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get homeNotificationsTooltip;

  /// No description provided for @homeProfileTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get homeProfileTooltip;

  /// No description provided for @homeClientBadge.
  ///
  /// In fr, this message translates to:
  /// **'Vue Client'**
  String get homeClientBadge;

  /// No description provided for @homeClientTitle.
  ///
  /// In fr, this message translates to:
  /// **'Que souhaitez-vous déléguer aujourd\'hui ?'**
  String get homeClientTitle;

  /// No description provided for @homeClientSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Publiez votre mission en 2 minutes et recevez des propositions d\'étudiants et prestataires qualifiés.'**
  String get homeClientSubtitle;

  /// No description provided for @homePostTask.
  ///
  /// In fr, this message translates to:
  /// **'Poster une mission'**
  String get homePostTask;

  /// No description provided for @homeStatActiveTasks.
  ///
  /// In fr, this message translates to:
  /// **'Missions actives'**
  String get homeStatActiveTasks;

  /// No description provided for @homeStatApplications.
  ///
  /// In fr, this message translates to:
  /// **'Candidatures'**
  String get homeStatApplications;

  /// No description provided for @homeStatNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelles'**
  String get homeStatNew;

  /// No description provided for @homeCategoriesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get homeCategoriesTitle;

  /// No description provided for @homeCategoriesAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les spécialités'**
  String get homeCategoriesAll;

  /// No description provided for @homeProvidersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Trouver un prestataire'**
  String get homeProvidersTitle;

  /// No description provided for @homeProvidersSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Talents certifiés et vérifiés en Algérie'**
  String get homeProvidersSubtitle;

  /// No description provided for @homeSeeAll.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout'**
  String get homeSeeAll;

  /// No description provided for @homeViewProfile.
  ///
  /// In fr, this message translates to:
  /// **'Voir profil'**
  String get homeViewProfile;

  /// No description provided for @homeNoProviders.
  ///
  /// In fr, this message translates to:
  /// **'Aucun prestataire pour le moment.'**
  String get homeNoProviders;

  /// No description provided for @homeActiveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Missions actives'**
  String get homeActiveTitle;

  /// No description provided for @homeSeeAllCount.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout ({count})'**
  String homeSeeAllCount(int count);

  /// No description provided for @homeNoActiveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mission active'**
  String get homeNoActiveTitle;

  /// No description provided for @homeNoActiveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Publiez une mission pour recevoir des propositions.'**
  String get homeNoActiveMessage;

  /// time comes from AppFormat.timeAgo, e.g. il y a 2 h.
  ///
  /// In fr, this message translates to:
  /// **'Publiée {time}'**
  String homePostedAgo(String time);

  /// No description provided for @homeRemote.
  ///
  /// In fr, this message translates to:
  /// **'À distance'**
  String get homeRemote;

  /// No description provided for @homeInPerson.
  ///
  /// In fr, this message translates to:
  /// **'Sur place'**
  String get homeInPerson;

  /// date = short date, left = AppFormat.daysLeft.
  ///
  /// In fr, this message translates to:
  /// **'{date} ({left})'**
  String homeDeadline(String date, String left);

  /// No description provided for @homeApplicationsReceived.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune candidature} =1{1 candidature reçue} other{{count} candidatures reçues}}'**
  String homeApplicationsReceived(int count);

  /// No description provided for @homeTaskProvider.
  ///
  /// In fr, this message translates to:
  /// **'Prestataire : {name}'**
  String homeTaskProvider(String name);

  /// No description provided for @homeOpenTask.
  ///
  /// In fr, this message translates to:
  /// **'Consulter'**
  String get homeOpenTask;

  /// No description provided for @homeFollowTask.
  ///
  /// In fr, this message translates to:
  /// **'Suivre'**
  String get homeFollowTask;

  /// No description provided for @homeProviderBadge.
  ///
  /// In fr, this message translates to:
  /// **'Espace Prestataire'**
  String get homeProviderBadge;

  /// No description provided for @homeProviderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Trouvez des missions adaptées à vos compétences'**
  String get homeProviderTitle;

  /// No description provided for @homeProviderSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Découvrez des opportunités vérifiées de clients à travers toute l\'Algérie et postulez en quelques clics.'**
  String get homeProviderSubtitle;

  /// No description provided for @homeBrowseTasks.
  ///
  /// In fr, this message translates to:
  /// **'Parcourir les missions'**
  String get homeBrowseTasks;

  /// No description provided for @homeSearchTasksHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher par titre, compétence, wilaya…'**
  String get homeSearchTasksHint;

  /// count is already formatted.
  ///
  /// In fr, this message translates to:
  /// **'Toutes ({count})'**
  String homeAllCount(String count);

  /// No description provided for @homeDirectRequestLabel.
  ///
  /// In fr, this message translates to:
  /// **'Demande directe reçue'**
  String get homeDirectRequestLabel;

  /// No description provided for @homeDirectIgnore.
  ///
  /// In fr, this message translates to:
  /// **'Ignorer'**
  String get homeDirectIgnore;

  /// No description provided for @homeDirectView.
  ///
  /// In fr, this message translates to:
  /// **'Voir l\'offre'**
  String get homeDirectView;

  /// No description provided for @homeDirectDeclineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ignorer cette demande ?'**
  String get homeDirectDeclineTitle;

  /// No description provided for @homeDirectDeclineMessage.
  ///
  /// In fr, this message translates to:
  /// **'{name} sera informé(e) que vous ne prenez pas cette mission.'**
  String homeDirectDeclineMessage(String name);

  /// No description provided for @homeDirectDeclineCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get homeDirectDeclineCancel;

  /// No description provided for @homeDirectDeclined.
  ///
  /// In fr, this message translates to:
  /// **'Demande ignorée.'**
  String get homeDirectDeclined;

  /// No description provided for @homeCompleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Complétez votre profil'**
  String get homeCompleteTitle;

  /// No description provided for @homeCompletePercent.
  ///
  /// In fr, this message translates to:
  /// **'{percent} %'**
  String homeCompletePercent(int percent);

  /// No description provided for @homeCompleteSkills.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez vos compétences pour recevoir des missions adaptées.'**
  String get homeCompleteSkills;

  /// No description provided for @homeCompleteBio.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une bio pour vous présenter aux clients.'**
  String get homeCompleteBio;

  /// No description provided for @homeCompletePortfolio.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Ajoutez 1 exemple de réalisation pour augmenter vos chances d\'acceptation par les clients.} other{Ajoutez {count} exemples de réalisations pour augmenter vos chances d\'acceptation par les clients.}}'**
  String homeCompletePortfolio(int count);

  /// No description provided for @homeCompleteBadge.
  ///
  /// In fr, this message translates to:
  /// **'Faites vérifier votre profil pour rassurer les clients.'**
  String get homeCompleteBadge;

  /// No description provided for @homeCompleteProfileButton.
  ///
  /// In fr, this message translates to:
  /// **'Compléter mon profil'**
  String get homeCompleteProfileButton;

  /// No description provided for @homeCompletePortfolioButton.
  ///
  /// In fr, this message translates to:
  /// **'Compléter le portfolio'**
  String get homeCompletePortfolioButton;

  /// No description provided for @homeCompleteVerifyButton.
  ///
  /// In fr, this message translates to:
  /// **'Faire vérifier mon profil'**
  String get homeCompleteVerifyButton;

  /// No description provided for @homeTasksInProgress.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 mission en cours} other{{count} missions en cours}}'**
  String homeTasksInProgress(int count);

  /// No description provided for @homeApplicationsSent.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 candidature} other{{count} candidatures}}'**
  String homeApplicationsSent(int count);

  /// No description provided for @homeNextStep.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine étape : livrable le {date}'**
  String homeNextStep(String date);

  /// No description provided for @homeManage.
  ///
  /// In fr, this message translates to:
  /// **'Gérer'**
  String get homeManage;

  /// No description provided for @homeRecommendedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Missions selon vos compétences'**
  String get homeRecommendedTitle;

  /// No description provided for @homeRecommendedSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Basé sur vos compétences : {skills}'**
  String homeRecommendedSubtitle(String skills);

  /// No description provided for @homeRecommendedLatest.
  ///
  /// In fr, this message translates to:
  /// **'Les missions les plus récentes'**
  String get homeRecommendedLatest;

  /// No description provided for @homeDue.
  ///
  /// In fr, this message translates to:
  /// **'Échéance {date}'**
  String homeDue(String date);

  /// No description provided for @homeOffers.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune offre} =1{1 offre} other{{count} offres}}'**
  String homeOffers(int count);

  /// No description provided for @homeBudgetLabel.
  ///
  /// In fr, this message translates to:
  /// **'Budget proposé'**
  String get homeBudgetLabel;

  /// No description provided for @homeNoTasksTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mission pour le moment'**
  String get homeNoTasksTitle;

  /// No description provided for @homeNoTasksMessage.
  ///
  /// In fr, this message translates to:
  /// **'Revenez bientôt ou ajoutez des compétences à votre profil.'**
  String get homeNoTasksMessage;

  /// T1 task details.
  ///
  /// In fr, this message translates to:
  /// **'Détails de la mission'**
  String get taskDetailsTitle;

  /// No description provided for @taskDetailsReference.
  ///
  /// In fr, this message translates to:
  /// **'Réf. #{reference}'**
  String taskDetailsReference(String reference);

  /// No description provided for @taskDetailsBudget.
  ///
  /// In fr, this message translates to:
  /// **'Budget'**
  String get taskDetailsBudget;

  /// No description provided for @taskDetailsDeadline.
  ///
  /// In fr, this message translates to:
  /// **'Échéance'**
  String get taskDetailsDeadline;

  /// No description provided for @taskDetailsPlace.
  ///
  /// In fr, this message translates to:
  /// **'Lieu'**
  String get taskDetailsPlace;

  /// No description provided for @taskDetailsDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get taskDetailsDescription;

  /// No description provided for @taskDetailsReadMore.
  ///
  /// In fr, this message translates to:
  /// **'Lire la suite'**
  String get taskDetailsReadMore;

  /// No description provided for @taskDetailsReadLess.
  ///
  /// In fr, this message translates to:
  /// **'Réduire'**
  String get taskDetailsReadLess;

  /// No description provided for @taskDetailsClient.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get taskDetailsClient;

  /// No description provided for @taskDetailsAssignedProvider.
  ///
  /// In fr, this message translates to:
  /// **'Prestataire assigné'**
  String get taskDetailsAssignedProvider;

  /// No description provided for @taskDetailsTasksPosted.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune mission publiée} =1{1 mission publiée} other{{count} missions publiées}}'**
  String taskDetailsTasksPosted(int count);

  /// No description provided for @taskDetailsTasksDone.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune tâche réalisée} =1{1 tâche réalisée} other{{count} tâches réalisées}}'**
  String taskDetailsTasksDone(int count);

  /// No description provided for @taskDetailsStatusWaiting.
  ///
  /// In fr, this message translates to:
  /// **'À confirmer'**
  String get taskDetailsStatusWaiting;

  /// No description provided for @taskDetailsSafetyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Conseil de sécurité'**
  String get taskDetailsSafetyTitle;

  /// No description provided for @taskDetailsSafetyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Rencontrez-vous dans un lieu public et prévenez un proche avant de vous déplacer.'**
  String get taskDetailsSafetyMessage;

  /// No description provided for @taskDetailsCancelReasonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mission annulée'**
  String get taskDetailsCancelReasonTitle;

  /// No description provided for @taskDetailsViewApplications.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Voir les candidatures} other{Voir les candidatures ({count})}}'**
  String taskDetailsViewApplications(int count);

  /// No description provided for @taskDetailsOpenChat.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le chat'**
  String get taskDetailsOpenChat;

  /// No description provided for @taskDetailsContact.
  ///
  /// In fr, this message translates to:
  /// **'Coordonnées'**
  String get taskDetailsContact;

  /// No description provided for @taskDetailsConfirmDone.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la fin'**
  String get taskDetailsConfirmDone;

  /// name = first name of the other person.
  ///
  /// In fr, this message translates to:
  /// **'Noter {name}'**
  String taskDetailsRate(String name);

  /// No description provided for @taskDetailsReviewed.
  ///
  /// In fr, this message translates to:
  /// **'Avis envoyé'**
  String get taskDetailsReviewed;

  /// No description provided for @taskDetailsHireAgain.
  ///
  /// In fr, this message translates to:
  /// **'Engager à nouveau'**
  String get taskDetailsHireAgain;

  /// No description provided for @taskDetailsApply.
  ///
  /// In fr, this message translates to:
  /// **'Postuler'**
  String get taskDetailsApply;

  /// No description provided for @taskDetailsApplied.
  ///
  /// In fr, this message translates to:
  /// **'Candidature envoyée'**
  String get taskDetailsApplied;

  /// No description provided for @taskDetailsAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get taskDetailsAccept;

  /// No description provided for @taskDetailsDecline.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get taskDetailsDecline;

  /// No description provided for @taskDetailsWithdraw.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ma candidature'**
  String get taskDetailsWithdraw;

  /// No description provided for @taskDetailsWithdrawTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer votre candidature ?'**
  String get taskDetailsWithdrawTitle;

  /// No description provided for @taskDetailsWithdrawMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client ne la verra plus. Vous pourrez postuler de nouveau tant que la mission est ouverte.'**
  String get taskDetailsWithdrawMessage;

  /// No description provided for @taskDetailsWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Candidature retirée.'**
  String get taskDetailsWithdrawn;

  /// No description provided for @taskDetailsMarkDone.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme terminée'**
  String get taskDetailsMarkDone;

  /// No description provided for @taskDetailsAwaitingConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'En attente de confirmation'**
  String get taskDetailsAwaitingConfirmation;

  /// No description provided for @taskDetailsUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Mission plus disponible'**
  String get taskDetailsUnavailable;

  /// No description provided for @taskDetailsEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get taskDetailsEdit;

  /// No description provided for @taskDetailsClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer la mission'**
  String get taskDetailsClose;

  /// No description provided for @taskDetailsCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la mission'**
  String get taskDetailsCancel;

  /// No description provided for @taskDetailsReport.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get taskDetailsReport;

  /// No description provided for @taskDetailsBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get taskDetailsBack;

  /// No description provided for @taskDetailsMarkDoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme terminée ?'**
  String get taskDetailsMarkDoneTitle;

  /// No description provided for @taskDetailsMarkDoneMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client devra confirmer la fin de la mission.'**
  String get taskDetailsMarkDoneMessage;

  /// No description provided for @taskDetailsConfirmDoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la fin ?'**
  String get taskDetailsConfirmDoneTitle;

  /// No description provided for @taskDetailsConfirmDoneMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous confirmez que {name} a terminé la mission. Vous pourrez ensuite noter votre échange.'**
  String taskDetailsConfirmDoneMessage(String name);

  /// No description provided for @taskDetailsCloseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fermer la mission ?'**
  String get taskDetailsCloseTitle;

  /// No description provided for @taskDetailsCloseMessage.
  ///
  /// In fr, this message translates to:
  /// **'Elle ne sera plus visible et les candidats seront informés.'**
  String get taskDetailsCloseMessage;

  /// No description provided for @taskDetailsCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la mission'**
  String get taskDetailsCancelTitle;

  /// No description provided for @taskDetailsCancelMessage.
  ///
  /// In fr, this message translates to:
  /// **'L\'autre personne sera informée. Expliquez brièvement pourquoi.'**
  String get taskDetailsCancelMessage;

  /// No description provided for @taskDetailsCancelReasonLabel.
  ///
  /// In fr, this message translates to:
  /// **'Raison'**
  String get taskDetailsCancelReasonLabel;

  /// No description provided for @taskDetailsCancelReasonHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. Je ne suis plus disponible à cette date.'**
  String get taskDetailsCancelReasonHint;

  /// No description provided for @taskDetailsDeclineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser cette demande ?'**
  String get taskDetailsDeclineTitle;

  /// No description provided for @taskDetailsDeclineMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client sera informé que vous ne prenez pas cette mission.'**
  String get taskDetailsDeclineMessage;

  /// No description provided for @taskDetailsMarkedDone.
  ///
  /// In fr, this message translates to:
  /// **'Mission marquée comme terminée.'**
  String get taskDetailsMarkedDone;

  /// No description provided for @taskDetailsConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Mission terminée. Merci !'**
  String get taskDetailsConfirmed;

  /// No description provided for @taskDetailsCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Mission annulée.'**
  String get taskDetailsCancelled;

  /// No description provided for @taskDetailsClosed.
  ///
  /// In fr, this message translates to:
  /// **'Mission fermée.'**
  String get taskDetailsClosed;

  /// No description provided for @taskDetailsAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Demande acceptée. La mission vous est attribuée.'**
  String get taskDetailsAccepted;

  /// No description provided for @taskDetailsDeclined.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée.'**
  String get taskDetailsDeclined;

  /// T3 post a task.
  ///
  /// In fr, this message translates to:
  /// **'Publier une tâche'**
  String get postTaskTitle;

  /// No description provided for @postTaskEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la tâche'**
  String get postTaskEditTitle;

  /// No description provided for @postTaskStepOf.
  ///
  /// In fr, this message translates to:
  /// **'Étape {step} sur {total}'**
  String postTaskStepOf(int step, int total);

  /// step = postTaskStepOf text.
  ///
  /// In fr, this message translates to:
  /// **'Demande directe · {step}'**
  String postTaskDirectSubtitle(String step);

  /// No description provided for @postTaskStepDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get postTaskStepDescription;

  /// No description provided for @postTaskStepDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails'**
  String get postTaskStepDetails;

  /// No description provided for @postTaskStepBudget.
  ///
  /// In fr, this message translates to:
  /// **'Budget et délai'**
  String get postTaskStepBudget;

  /// No description provided for @postTaskSelectedProvider.
  ///
  /// In fr, this message translates to:
  /// **'Prestataire sélectionné'**
  String get postTaskSelectedProvider;

  /// No description provided for @postTaskDirectHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande sera envoyée uniquement à ce prestataire.'**
  String get postTaskDirectHint;

  /// No description provided for @postTaskStep1Title.
  ///
  /// In fr, this message translates to:
  /// **'De quoi avez-vous besoin ?'**
  String get postTaskStep1Title;

  /// No description provided for @postTaskStep1Subtitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une catégorie et donnez un titre à votre tâche.'**
  String get postTaskStep1Subtitle;

  /// No description provided for @postTaskCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get postTaskCategory;

  /// No description provided for @postTaskCategoryRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une catégorie.'**
  String get postTaskCategoryRequired;

  /// No description provided for @postTaskTaskTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre de la tâche'**
  String get postTaskTaskTitle;

  /// No description provided for @postTaskTaskTitleHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. Cours de maths à Alger'**
  String get postTaskTaskTitleHint;

  /// No description provided for @postTaskTaskTitleHelper.
  ///
  /// In fr, this message translates to:
  /// **'Un titre court et précis.'**
  String get postTaskTaskTitleHelper;

  /// No description provided for @postTaskTaskTitleRequired.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un titre à votre tâche.'**
  String get postTaskTaskTitleRequired;

  /// No description provided for @postTaskStep2Title.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez les détails'**
  String get postTaskStep2Title;

  /// No description provided for @postTaskDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get postTaskDescription;

  /// No description provided for @postTaskDescriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez ce que vous attendez et ce qui doit être livré.'**
  String get postTaskDescriptionHint;

  /// No description provided for @postTaskDescriptionRequired.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez votre tâche.'**
  String get postTaskDescriptionRequired;

  /// No description provided for @postTaskMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode de réalisation'**
  String get postTaskMode;

  /// No description provided for @postTaskCity.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get postTaskCity;

  /// No description provided for @postTaskCityHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez la ville'**
  String get postTaskCityHint;

  /// No description provided for @postTaskCityRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une ville pour une tâche sur place.'**
  String get postTaskCityRequired;

  /// No description provided for @postTaskUseLocation.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser ma position'**
  String get postTaskUseLocation;

  /// No description provided for @postTaskLocationDenied.
  ///
  /// In fr, this message translates to:
  /// **'Autorisation de localisation refusée.'**
  String get postTaskLocationDenied;

  /// No description provided for @postTaskLocationUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Position indisponible. Choisissez la ville manuellement.'**
  String get postTaskLocationUnavailable;

  /// No description provided for @postTaskStep3Title.
  ///
  /// In fr, this message translates to:
  /// **'Budget et délai'**
  String get postTaskStep3Title;

  /// No description provided for @postTaskBudget.
  ///
  /// In fr, this message translates to:
  /// **'Votre budget'**
  String get postTaskBudget;

  /// No description provided for @postTaskBudgetHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. 2000'**
  String get postTaskBudgetHint;

  /// No description provided for @postTaskBudgetRequired.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez un budget.'**
  String get postTaskBudgetRequired;

  /// No description provided for @postTaskDeadline.
  ///
  /// In fr, this message translates to:
  /// **'Date limite'**
  String get postTaskDeadline;

  /// No description provided for @postTaskDeadlineHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une date'**
  String get postTaskDeadlineHint;

  /// left = AppFormat.daysLeft, e.g. dans 4 jours.
  ///
  /// In fr, this message translates to:
  /// **'{left} · À partir d\'aujourd\'hui'**
  String postTaskDeadlineHelper(String left);

  /// No description provided for @postTaskDeadlineRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une date à partir d\'aujourd\'hui.'**
  String get postTaskDeadlineRequired;

  /// No description provided for @postTaskSummary.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif'**
  String get postTaskSummary;

  /// No description provided for @postTaskEditStep.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get postTaskEditStep;

  /// No description provided for @postTaskContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get postTaskContinue;

  /// No description provided for @postTaskPublish.
  ///
  /// In fr, this message translates to:
  /// **'Publier la tâche'**
  String get postTaskPublish;

  /// No description provided for @postTaskSendRequest.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get postTaskSendRequest;

  /// No description provided for @postTaskSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get postTaskSave;

  /// No description provided for @postTaskPublished.
  ///
  /// In fr, this message translates to:
  /// **'Tâche publiée.'**
  String get postTaskPublished;

  /// No description provided for @postTaskSent.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée.'**
  String get postTaskSent;

  /// No description provided for @postTaskSaved.
  ///
  /// In fr, this message translates to:
  /// **'Tâche modifiée.'**
  String get postTaskSaved;

  /// No description provided for @postTaskDraftRestored.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon restauré.'**
  String get postTaskDraftRestored;

  /// No description provided for @postTaskDiscardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner le brouillon ?'**
  String get postTaskDiscardTitle;

  /// No description provided for @postTaskDiscardMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce que vous avez saisi sera perdu.'**
  String get postTaskDiscardMessage;

  /// No description provided for @postTaskDiscardConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get postTaskDiscardConfirm;

  /// No description provided for @postTaskDiscardCancel.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get postTaskDiscardCancel;

  /// T7 rate and review.
  ///
  /// In fr, this message translates to:
  /// **'Noter et donner un avis'**
  String get rateTitle;

  /// No description provided for @rateSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Tâche terminée'**
  String get rateSubtitle;

  /// No description provided for @rateQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Comment était la tâche avec {name} ?'**
  String rateQuestion(String name);

  /// No description provided for @rateChoose.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une note de 1 à 5'**
  String get rateChoose;

  /// word = rateLabel1..5.
  ///
  /// In fr, this message translates to:
  /// **'{stars} / 5 · {word}'**
  String rateChosen(int stars, String word);

  /// Screen-reader label of one star.
  ///
  /// In fr, this message translates to:
  /// **'{stars} sur 5'**
  String rateStarLabel(int stars);

  /// No description provided for @rateLabel1.
  ///
  /// In fr, this message translates to:
  /// **'Mauvais'**
  String get rateLabel1;

  /// No description provided for @rateLabel2.
  ///
  /// In fr, this message translates to:
  /// **'Moyen'**
  String get rateLabel2;

  /// No description provided for @rateLabel3.
  ///
  /// In fr, this message translates to:
  /// **'Bien'**
  String get rateLabel3;

  /// No description provided for @rateLabel4.
  ///
  /// In fr, this message translates to:
  /// **'Très bien'**
  String get rateLabel4;

  /// No description provided for @rateLabel5.
  ///
  /// In fr, this message translates to:
  /// **'Excellent'**
  String get rateLabel5;

  /// No description provided for @rateCommentLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre avis (facultatif)'**
  String get rateCommentLabel;

  /// No description provided for @rateCommentHint.
  ///
  /// In fr, this message translates to:
  /// **'Partagez votre expérience…'**
  String get rateCommentHint;

  /// No description provided for @rateVisibilityRule.
  ///
  /// In fr, this message translates to:
  /// **'Votre avis apparaît une fois que vous avez tous les deux donné une note.'**
  String get rateVisibilityRule;

  /// No description provided for @rateSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer mon avis'**
  String get rateSend;

  /// No description provided for @rateLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get rateLater;

  /// No description provided for @rateThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci pour votre avis !'**
  String get rateThanks;

  /// No description provided for @rateSaved.
  ///
  /// In fr, this message translates to:
  /// **'Votre note de {stars} / 5 pour {name} a bien été enregistrée.'**
  String rateSaved(int stars, String name);

  /// No description provided for @rateAlreadySent.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà noté cette tâche.'**
  String get rateAlreadySent;

  /// No description provided for @rateVisibleLater.
  ///
  /// In fr, this message translates to:
  /// **'Votre avis apparaîtra quand {name} aura aussi donné sa note.'**
  String rateVisibleLater(String name);

  /// No description provided for @rateNowVisible.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez tous les deux donné une note : vos avis sont maintenant visibles.'**
  String get rateNowVisible;

  /// No description provided for @rateSeeMyTasks.
  ///
  /// In fr, this message translates to:
  /// **'Voir mes tâches'**
  String get rateSeeMyTasks;

  /// P5 settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// No description provided for @settingsPreferences.
  ///
  /// In fr, this message translates to:
  /// **'Préférences'**
  String get settingsPreferences;

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// No description provided for @settingsReminders.
  ///
  /// In fr, this message translates to:
  /// **'Rappels d\'échéance'**
  String get settingsReminders;

  /// No description provided for @settingsRemindersSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Une notification la veille de chaque échéance.'**
  String get settingsRemindersSubtitle;

  /// No description provided for @settingsAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get settingsAccount;

  /// No description provided for @settingsBadges.
  ///
  /// In fr, this message translates to:
  /// **'Badges de vérification'**
  String get settingsBadges;

  /// No description provided for @settingsBlockedUsers.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs bloqués'**
  String get settingsBlockedUsers;

  /// No description provided for @settingsSignOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get settingsSignOutTitle;

  /// No description provided for @settingsSignOutMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez vous reconnecter avec votre numéro de téléphone.'**
  String get settingsSignOutMessage;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer votre compte ?'**
  String get settingsDeleteTitle;

  /// No description provided for @settingsDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom, votre photo, vos compétences, vos badges et votre numéro seront effacés. Vos tâches ouvertes et vos candidatures en attente seront fermées. Cette action est définitive.'**
  String get settingsDeleteMessage;

  /// No description provided for @settingsDeleteConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get settingsDeleteConfirm;

  /// No description provided for @settingsCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get settingsCancel;

  /// No description provided for @settingsVersion.
  ///
  /// In fr, this message translates to:
  /// **'Tasky · version {version}'**
  String settingsVersion(String version);

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonCopy.
  ///
  /// In fr, this message translates to:
  /// **'Copier'**
  String get commonCopy;

  /// No description provided for @commonCopied.
  ///
  /// In fr, this message translates to:
  /// **'Copié dans le presse-papiers.'**
  String get commonCopied;

  /// No description provided for @commonSeeMore.
  ///
  /// In fr, this message translates to:
  /// **'Afficher plus'**
  String get commonSeeMore;

  /// No description provided for @commonOfflineBanner.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne · données enregistrées'**
  String get commonOfflineBanner;

  /// H3 browse tasks.
  ///
  /// In fr, this message translates to:
  /// **'Parcourir les tâches'**
  String get tasksBrowseTitle;

  /// No description provided for @tasksBrowseHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une mission…'**
  String get tasksBrowseHint;

  /// No description provided for @tasksBrowseFilters.
  ///
  /// In fr, this message translates to:
  /// **'Filtres'**
  String get tasksBrowseFilters;

  /// No description provided for @tasksBrowseAllCategories.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get tasksBrowseAllCategories;

  /// No description provided for @tasksBrowseResults.
  ///
  /// In fr, this message translates to:
  /// **'Résultats'**
  String get tasksBrowseResults;

  /// No description provided for @tasksBrowseEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mission trouvée'**
  String get tasksBrowseEmptyTitle;

  /// No description provided for @tasksBrowseEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre mot-clé ou retirez des filtres.'**
  String get tasksBrowseEmptyMessage;

  /// No description provided for @tasksBrowseShowMore.
  ///
  /// In fr, this message translates to:
  /// **'Afficher plus de missions'**
  String get tasksBrowseShowMore;

  /// No description provided for @tasksBrowseFilterTitle.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer les missions'**
  String get tasksBrowseFilterTitle;

  /// No description provided for @tasksBrowseCategories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get tasksBrowseCategories;

  /// No description provided for @tasksBrowseBudget.
  ///
  /// In fr, this message translates to:
  /// **'Budget (DZD)'**
  String get tasksBrowseBudget;

  /// No description provided for @tasksBrowseBudgetMin.
  ///
  /// In fr, this message translates to:
  /// **'Minimum'**
  String get tasksBrowseBudgetMin;

  /// No description provided for @tasksBrowseBudgetMax.
  ///
  /// In fr, this message translates to:
  /// **'Maximum'**
  String get tasksBrowseBudgetMax;

  /// No description provided for @tasksBrowseMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode de travail'**
  String get tasksBrowseMode;

  /// No description provided for @tasksBrowseAllModes.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get tasksBrowseAllModes;

  /// No description provided for @tasksBrowseCity.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get tasksBrowseCity;

  /// No description provided for @tasksBrowseDeadline.
  ///
  /// In fr, this message translates to:
  /// **'Échéance'**
  String get tasksBrowseDeadline;

  /// No description provided for @tasksBrowseDeadlineAny.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get tasksBrowseDeadlineAny;

  /// No description provided for @tasksBrowseDeadlineWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get tasksBrowseDeadlineWeek;

  /// No description provided for @tasksBrowseDeadlineMonth.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois-ci'**
  String get tasksBrowseDeadlineMonth;

  /// No description provided for @tasksBrowseReset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get tasksBrowseReset;

  /// No description provided for @tasksBrowseShowResults.
  ///
  /// In fr, this message translates to:
  /// **'Afficher les résultats'**
  String get tasksBrowseShowResults;

  /// No description provided for @tasksBrowseResultCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune mission} =1{1 mission} other{{count} missions}}'**
  String tasksBrowseResultCount(int count);

  /// No description provided for @tasksBrowsePostedBy.
  ///
  /// In fr, this message translates to:
  /// **'Publiée par {name}'**
  String tasksBrowsePostedBy(String name);

  /// H5 notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get notificationsToday;

  /// No description provided for @notificationsEarlier.
  ///
  /// In fr, this message translates to:
  /// **'Plus tôt'**
  String get notificationsEarlier;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les nouvelles candidatures et les rappels apparaîtront ici.'**
  String get notificationsEmptyMessage;

  /// No description provided for @notificationsSomeone.
  ///
  /// In fr, this message translates to:
  /// **'Quelqu\'un'**
  String get notificationsSomeone;

  /// No description provided for @notificationsUnknownTask.
  ///
  /// In fr, this message translates to:
  /// **'une mission'**
  String get notificationsUnknownTask;

  /// No description provided for @notificationsNewApplication.
  ///
  /// In fr, this message translates to:
  /// **'{actor} a postulé à « {task} ».'**
  String notificationsNewApplication(String actor, String task);

  /// No description provided for @notificationsApplicationAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Votre candidature pour « {task} » a été acceptée.'**
  String notificationsApplicationAccepted(String task);

  /// No description provided for @notificationsApplicationNotSelected.
  ///
  /// In fr, this message translates to:
  /// **'Votre candidature pour « {task} » n\'a pas été retenue.'**
  String notificationsApplicationNotSelected(String task);

  /// No description provided for @notificationsDirectRequest.
  ///
  /// In fr, this message translates to:
  /// **'{actor} vous a envoyé une demande directe pour « {task} ».'**
  String notificationsDirectRequest(String actor, String task);

  /// No description provided for @notificationsDirectRequestAccepted.
  ///
  /// In fr, this message translates to:
  /// **'{actor} a accepté votre demande pour « {task} ».'**
  String notificationsDirectRequestAccepted(String actor, String task);

  /// No description provided for @notificationsTaskMarkedDone.
  ///
  /// In fr, this message translates to:
  /// **'{actor} a marqué « {task} » comme terminée.'**
  String notificationsTaskMarkedDone(String actor, String task);

  /// No description provided for @notificationsTaskCancelled.
  ///
  /// In fr, this message translates to:
  /// **'« {task} » a été annulée.'**
  String notificationsTaskCancelled(String task);

  /// No description provided for @notificationsReviewReminder.
  ///
  /// In fr, this message translates to:
  /// **'Pensez à noter {actor} pour « {task} ».'**
  String notificationsReviewReminder(String actor, String task);

  /// No description provided for @notificationsDeadlineReminder.
  ///
  /// In fr, this message translates to:
  /// **'« {task} » arrive à échéance.'**
  String notificationsDeadlineReminder(String task);

  /// No description provided for @notificationsUnansweredApplications.
  ///
  /// In fr, this message translates to:
  /// **'Des candidatures attendent votre réponse pour « {task} ».'**
  String notificationsUnansweredApplications(String task);

  /// T2 apply bottom sheet.
  ///
  /// In fr, this message translates to:
  /// **'Postuler à cette mission'**
  String get applyTitle;

  /// No description provided for @applyMessageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre message'**
  String get applyMessageLabel;

  /// No description provided for @applyMessageHint.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez en quelques mots comment vous allez réaliser la mission.'**
  String get applyMessageHint;

  /// No description provided for @applyMessageHelper.
  ///
  /// In fr, this message translates to:
  /// **'Entre 10 et 300 caractères.'**
  String get applyMessageHelper;

  /// No description provided for @applySend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer ma candidature'**
  String get applySend;

  /// No description provided for @applySent.
  ///
  /// In fr, this message translates to:
  /// **'Candidature envoyée.'**
  String get applySent;

  /// T4 applications received by the task owner.
  ///
  /// In fr, this message translates to:
  /// **'Candidatures'**
  String get applicationsTitle;

  /// No description provided for @applicationsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune candidature} =1{1 candidature} other{{count} candidatures}}'**
  String applicationsCount(int count);

  /// No description provided for @applicationsSortNewest.
  ///
  /// In fr, this message translates to:
  /// **'Plus récentes'**
  String get applicationsSortNewest;

  /// No description provided for @applicationsSortBest.
  ///
  /// In fr, this message translates to:
  /// **'Mieux notées'**
  String get applicationsSortBest;

  /// No description provided for @applicationsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune candidature'**
  String get applicationsEmptyTitle;

  /// No description provided for @applicationsEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucune candidature pour le moment. Nous vous préviendrons.'**
  String get applicationsEmptyMessage;

  /// No description provided for @applicationsAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get applicationsAccept;

  /// No description provided for @applicationsAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Candidature acceptée. La mission est attribuée.'**
  String get applicationsAccepted;

  /// No description provided for @applicationsAssigned.
  ///
  /// In fr, this message translates to:
  /// **'Mission attribuée'**
  String get applicationsAssigned;

  /// No description provided for @applicationsAlreadyHandled.
  ///
  /// In fr, this message translates to:
  /// **'Cette candidature a déjà été traitée.'**
  String get applicationsAlreadyHandled;

  /// T5 accept application dialog.
  ///
  /// In fr, this message translates to:
  /// **'Accepter {name} ?'**
  String acceptTitle(String name);

  /// No description provided for @acceptMessage.
  ///
  /// In fr, this message translates to:
  /// **'La mission sera attribuée à {name}, les autres candidats seront informés et vous verrez vos coordonnées respectives.'**
  String acceptMessage(String name);

  /// No description provided for @acceptConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get acceptConfirm;

  /// No description provided for @myTasksSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivez vos missions, de la publication à l\'avis.'**
  String get myTasksSubtitle;

  /// No description provided for @myTasksTabOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvertes'**
  String get myTasksTabOpen;

  /// No description provided for @myTasksTabAssigned.
  ///
  /// In fr, this message translates to:
  /// **'Attribuées'**
  String get myTasksTabAssigned;

  /// No description provided for @myTasksTabCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get myTasksTabCompleted;

  /// No description provided for @myTasksTabCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulées'**
  String get myTasksTabCancelled;

  /// No description provided for @myTasksEmptyOpenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mission ouverte'**
  String get myTasksEmptyOpenTitle;

  /// No description provided for @myTasksEmptyOpenClient.
  ///
  /// In fr, this message translates to:
  /// **'Publiez une mission pour recevoir des candidatures.'**
  String get myTasksEmptyOpenClient;

  /// No description provided for @myTasksEmptyOpenProvider.
  ///
  /// In fr, this message translates to:
  /// **'Parcourez les missions et postulez à celles qui vous plaisent.'**
  String get myTasksEmptyOpenProvider;

  /// No description provided for @myTasksEmptyAssignedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mission attribuée'**
  String get myTasksEmptyAssignedTitle;

  /// No description provided for @myTasksEmptyAssignedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les missions en cours apparaîtront ici.'**
  String get myTasksEmptyAssignedMessage;

  /// No description provided for @myTasksEmptyCompletedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mission terminée'**
  String get myTasksEmptyCompletedTitle;

  /// No description provided for @myTasksEmptyCompletedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vos missions terminées apparaîtront ici.'**
  String get myTasksEmptyCompletedMessage;

  /// No description provided for @myTasksEmptyCancelledTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mission annulée'**
  String get myTasksEmptyCancelledTitle;

  /// No description provided for @myTasksEmptyCancelledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les missions annulées apparaîtront ici.'**
  String get myTasksEmptyCancelledMessage;

  /// No description provided for @myTasksApplicationsShort.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune candidature} =1{1 candidature} other{{count} candidatures}}'**
  String myTasksApplicationsShort(int count);

  /// No description provided for @myTasksAssigned.
  ///
  /// In fr, this message translates to:
  /// **'Mission attribuée'**
  String get myTasksAssigned;

  /// No description provided for @myTasksApplied.
  ///
  /// In fr, this message translates to:
  /// **'Candidature envoyée'**
  String get myTasksApplied;

  /// No description provided for @myTasksDirectRequest.
  ///
  /// In fr, this message translates to:
  /// **'Demande directe'**
  String get myTasksDirectRequest;

  /// No description provided for @myTasksNotSelected.
  ///
  /// In fr, this message translates to:
  /// **'Non retenue'**
  String get myTasksNotSelected;

  /// No description provided for @myTasksDeadline.
  ///
  /// In fr, this message translates to:
  /// **'Échéance le {date}'**
  String myTasksDeadline(String date);

  /// No description provided for @messagesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos conversations par mission.'**
  String get messagesSubtitle;

  /// No description provided for @messagesEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune conversation'**
  String get messagesEmptyTitle;

  /// No description provided for @messagesEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Une conversation s\'ouvre dès qu\'une mission est attribuée.'**
  String get messagesEmptyMessage;

  /// No description provided for @messagesNoMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun message pour le moment.'**
  String get messagesNoMessage;

  /// No description provided for @messagesYou.
  ///
  /// In fr, this message translates to:
  /// **'Vous : {text}'**
  String messagesYou(String text);

  /// No description provided for @chatFallbackTitle.
  ///
  /// In fr, this message translates to:
  /// **'Conversation'**
  String get chatFallbackTitle;

  /// No description provided for @chatViewTask.
  ///
  /// In fr, this message translates to:
  /// **'Voir la mission'**
  String get chatViewTask;

  /// No description provided for @chatInputHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrire un message…'**
  String get chatInputHint;

  /// No description provided for @chatSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get chatSend;

  /// No description provided for @chatClosed.
  ///
  /// In fr, this message translates to:
  /// **'Cette conversation est fermée : la mission est terminée ou annulée.'**
  String get chatClosed;

  /// No description provided for @chatEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Dites bonjour pour démarrer la conversation.'**
  String get chatEmpty;

  /// No description provided for @chatBlock.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer'**
  String get chatBlock;

  /// No description provided for @chatReport.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get chatReport;

  /// No description provided for @chatViewProfile.
  ///
  /// In fr, this message translates to:
  /// **'Voir le profil'**
  String get chatViewProfile;

  /// No description provided for @chatContact.
  ///
  /// In fr, this message translates to:
  /// **'Coordonnées'**
  String get chatContact;

  /// No description provided for @contactSheetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Coordonnées'**
  String get contactSheetTitle;

  /// No description provided for @contactPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Ces coordonnées sont visibles uniquement par les deux personnes de la mission.'**
  String get contactPrivacy;

  /// No description provided for @contactCall.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get contactCall;

  /// No description provided for @contactWhatsapp.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp'**
  String get contactWhatsapp;

  /// No description provided for @contactTelegram.
  ///
  /// In fr, this message translates to:
  /// **'Telegram'**
  String get contactTelegram;

  /// No description provided for @contactCopyNumber.
  ///
  /// In fr, this message translates to:
  /// **'Copier le numéro'**
  String get contactCopyNumber;

  /// No description provided for @contactCopyLink.
  ///
  /// In fr, this message translates to:
  /// **'Copier le lien'**
  String get contactCopyLink;

  /// No description provided for @contactCopied.
  ///
  /// In fr, this message translates to:
  /// **'Copié dans le presse-papiers.'**
  String get contactCopied;

  /// No description provided for @contactUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucune coordonnée n\'est disponible.'**
  String get contactUnavailable;

  /// No description provided for @reportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get reportTitle;

  /// No description provided for @reportTitleUser.
  ///
  /// In fr, this message translates to:
  /// **'Signaler {name}'**
  String reportTitleUser(String name);

  /// No description provided for @reportReasonScam.
  ///
  /// In fr, this message translates to:
  /// **'Arnaque ou fraude'**
  String get reportReasonScam;

  /// No description provided for @reportReasonFakeProfile.
  ///
  /// In fr, this message translates to:
  /// **'Faux profil'**
  String get reportReasonFakeProfile;

  /// No description provided for @reportReasonInappropriate.
  ///
  /// In fr, this message translates to:
  /// **'Contenu inapproprié'**
  String get reportReasonInappropriate;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In fr, this message translates to:
  /// **'Harcèlement'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonUnsafe.
  ///
  /// In fr, this message translates to:
  /// **'Rencontre dangereuse'**
  String get reportReasonUnsafe;

  /// No description provided for @reportReasonOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get reportReasonOther;

  /// No description provided for @reportNoteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Précisions (optionnel)'**
  String get reportNoteLabel;

  /// No description provided for @reportNoteHint.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez le problème…'**
  String get reportNoteHint;

  /// No description provided for @reportAlsoBlock.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer aussi cette personne'**
  String get reportAlsoBlock;

  /// No description provided for @reportSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le signalement'**
  String get reportSend;

  /// No description provided for @reportSent.
  ///
  /// In fr, this message translates to:
  /// **'Signalement envoyé. Merci.'**
  String get reportSent;

  /// No description provided for @reportChooseReason.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une raison.'**
  String get reportChooseReason;

  /// No description provided for @reportBlockedToo.
  ///
  /// In fr, this message translates to:
  /// **'La personne a aussi été bloquée.'**
  String get reportBlockedToo;

  /// No description provided for @blockTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer {name} ?'**
  String blockTitle(String name);

  /// No description provided for @blockMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne verrez plus ses missions, ses candidatures ni ses messages, et elle ne verra plus les vôtres. Vous pouvez la débloquer dans les paramètres.'**
  String get blockMessage;

  /// No description provided for @blockConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer'**
  String get blockConfirm;

  /// No description provided for @blockedMessage.
  ///
  /// In fr, this message translates to:
  /// **'{name} est bloqué.'**
  String blockedMessage(String name);

  /// No description provided for @blockedUsersEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun utilisateur bloqué'**
  String get blockedUsersEmptyTitle;

  /// No description provided for @blockedUsersEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les personnes que vous bloquez apparaîtront ici.'**
  String get blockedUsersEmptyMessage;

  /// No description provided for @blockedUsersUnblock.
  ///
  /// In fr, this message translates to:
  /// **'Débloquer'**
  String get blockedUsersUnblock;

  /// No description provided for @blockedUsersUnblocked.
  ///
  /// In fr, this message translates to:
  /// **'{name} est débloqué.'**
  String blockedUsersUnblocked(String name);

  /// No description provided for @blockedUsersCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun utilisateur} =1{1 utilisateur} other{{count} utilisateurs}}'**
  String blockedUsersCount(int count);

  /// No description provided for @tasksBrowseShowCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Afficher les résultats} =1{Afficher 1 mission} other{Afficher {count} missions}}'**
  String tasksBrowseShowCount(int count);

  /// No description provided for @myTasksTabApplied.
  ///
  /// In fr, this message translates to:
  /// **'Candidatures'**
  String get myTasksTabApplied;

  /// No description provided for @myTasksEmptyAppliedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune candidature'**
  String get myTasksEmptyAppliedTitle;

  /// No description provided for @myTasksEmptyAppliedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Parcourez les missions et postulez à celles qui vous plaisent.'**
  String get myTasksEmptyAppliedMessage;

  /// No description provided for @contactTitleName.
  ///
  /// In fr, this message translates to:
  /// **'Contacter {name}'**
  String contactTitleName(String name);

  /// No description provided for @myTasksRequestChip.
  ///
  /// In fr, this message translates to:
  /// **'Demande'**
  String get myTasksRequestChip;

  /// No description provided for @settingsSafetyTips.
  ///
  /// In fr, this message translates to:
  /// **'Conseils de sécurité'**
  String get settingsSafetyTips;

  /// No description provided for @settingsSafetyBody.
  ///
  /// In fr, this message translates to:
  /// **'Rencontrez-vous dans un lieu public. Prévenez un proche avant un rendez-vous. Ne payez jamais à l\'avance en dehors de l\'application. Signalez tout comportement suspect depuis le menu ⋮.'**
  String get settingsSafetyBody;

  /// No description provided for @settingsTerms.
  ///
  /// In fr, this message translates to:
  /// **'Conditions et confidentialité'**
  String get settingsTerms;

  /// No description provided for @settingsTermsBody.
  ///
  /// In fr, this message translates to:
  /// **'Tasky est un projet académique de l\'ENSIA. Les données de démonstration sont stockées localement sur cet appareil. En utilisant l\'application, vous acceptez de respecter les autres utilisateurs et de ne pas publier de contenu illégal ou dangereux.'**
  String get settingsTermsBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

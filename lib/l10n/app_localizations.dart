import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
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

  /// No description provided for @authPhoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre numéro de téléphone'**
  String get authPhoneTitle;

  /// No description provided for @authPhoneSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Nous vous enverrons un code à 6 chiffres par SMS.'**
  String get authPhoneSubtitle;

  /// No description provided for @authPhoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone'**
  String get authPhoneLabel;

  /// No description provided for @authPhoneHint.
  ///
  /// In fr, this message translates to:
  /// **'5XX XX XX XX'**
  String get authPhoneHint;

  /// No description provided for @authPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez les 9 chiffres après +213.'**
  String get authPhoneInvalid;

  /// No description provided for @authPhonePrivacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre numéro reste privé'**
  String get authPhonePrivacyTitle;

  /// No description provided for @authPhonePrivacyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il n\'apparaît jamais sur votre profil. Il est partagé uniquement avec la personne avec qui vous travaillez, une fois la tâche attribuée.'**
  String get authPhonePrivacyMessage;

  /// No description provided for @authPhoneSendCode.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir le code'**
  String get authPhoneSendCode;

  /// No description provided for @authCodeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code'**
  String get authCodeTitle;

  /// A3 subtitle; phone is already formatted, e.g. +213 555 12 34 56.
  ///
  /// In fr, this message translates to:
  /// **'Nous avons envoyé un code à 6 chiffres au {phone}.'**
  String authCodeSubtitle(String phone);

  /// No description provided for @authCodeFieldLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code à 6 chiffres'**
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

  /// A3 resend link during the cooldown.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code dans {seconds} s'**
  String authCodeResendIn(int seconds);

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
  /// **'Tasky ne vous demandera jamais ce code. Ne le partagez avec personne.'**
  String get authCodeSafetyMessage;

  /// No description provided for @authCodeVerify.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get authCodeVerify;

  /// No description provided for @authDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos informations'**
  String get authDetailsTitle;

  /// No description provided for @authDetailsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'C\'est ce que les autres verront sur votre profil.'**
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

  /// No description provided for @authDetailsTerms.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte les conditions d\'utilisation et la politique de confidentialité de Tasky.'**
  String get authDetailsTerms;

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
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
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

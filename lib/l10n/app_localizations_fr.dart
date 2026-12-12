// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Tasky';

  @override
  String get appTagline => 'L\'aide locale, à une tâche près';

  @override
  String get commonCategoryDesign => 'Design';

  @override
  String get commonCategoryPhotoVideo => 'Photo & vidéo';

  @override
  String get commonCategoryTranslation => 'Traduction';

  @override
  String get commonCategoryWriting => 'Rédaction';

  @override
  String get commonCategoryPresentations => 'Présentations';

  @override
  String get commonCategoryTechCode => 'Tech & code';

  @override
  String get commonCategoryTutoring => 'Tutorat';

  @override
  String get commonCategoryOther => 'Autre';

  @override
  String get commonStatusOpen => 'Ouverte';

  @override
  String get commonStatusAssigned => 'Attribuée';

  @override
  String get commonStatusCompleted => 'Terminée';

  @override
  String get commonStatusCancelled => 'Annulée';

  @override
  String get commonBadgeStudent => 'Étudiant vérifié';

  @override
  String get commonBadgeId => 'ID vérifié';

  @override
  String commonAmountDzd(String amount) {
    return '$amount DZD';
  }

  @override
  String get commonTimeJustNow => 'À l\'instant';

  @override
  String commonTimeMinutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String commonTimeHoursAgo(int count) {
    return 'il y a $count h';
  }

  @override
  String commonTimeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'hier',
    );
    return '$_temp0';
  }

  @override
  String get commonTimeToday => 'aujourd\'hui';

  @override
  String commonTimeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count jours',
      one: 'demain',
    );
    return '$_temp0';
  }

  @override
  String get commonTimeOverdue => 'en retard';

  @override
  String get commonErrorTitle => 'Une erreur est survenue';

  @override
  String get commonErrorMessage => 'Vérifiez votre connexion puis réessayez.';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get authWelcomeSubtitle =>
      'Trouvez de l\'aide près de chez vous, ou proposez vos compétences.';

  @override
  String get authWelcomeChooseLanguage => 'Choisissez votre langue';

  @override
  String get authLanguageArabic => 'العربية';

  @override
  String get authLanguageFrench => 'Français';

  @override
  String get authLanguageEnglish => 'English';

  @override
  String get authPhoneTitle => 'Bienvenue sur Tasky';

  @override
  String get authPhoneSubtitle =>
      'Connectez-vous ou créez un compte avec votre numéro de téléphone.';

  @override
  String get authPhoneLabel => 'Numéro de téléphone';

  @override
  String get authPhoneHint => '5XX XXX XXX';

  @override
  String get authPhoneInvalid => 'Entrez les 9 chiffres après +213.';

  @override
  String get authCodeTitle => 'Vérifiez votre numéro';

  @override
  String get authCodeSubtitle => 'Saisissez le code à 6 chiffres envoyé au';

  @override
  String get authCodeFieldLabel => 'Code SMS';

  @override
  String get authCodeWrong => 'Code incorrect. Vérifiez-le et réessayez.';

  @override
  String get authCodeResend => 'Renvoyer le code';

  @override
  String authCodeResendIn(String time) {
    return 'Renvoyer le code dans $time';
  }

  @override
  String get authCodeResent => 'Un nouveau code a été envoyé.';

  @override
  String get authCodeChangeNumber => 'Changer de numéro';

  @override
  String get authCodeSafetyMessage =>
      'Tasky ne vous demandera jamais ce code par téléphone.';

  @override
  String get authCodeVerify => 'Vérifier et continuer';

  @override
  String get authDetailsTitle => 'Un profil, et c\'est parti';

  @override
  String get authDetailsSubtitle =>
      'Votre numéro est vérifié. Présentez-vous à la communauté Tasky.';

  @override
  String get authDetailsNameLabel => 'Nom complet';

  @override
  String get authDetailsNameHint => 'ex. Amina Belkacem';

  @override
  String get authDetailsNameTooShort =>
      'Entrez votre nom (2 caractères minimum).';

  @override
  String get authDetailsCityLabel => 'Ville';

  @override
  String get authDetailsCityHint => 'Choisissez votre ville';

  @override
  String get authDetailsCityRequired => 'Choisissez une ville.';

  @override
  String get authDetailsTermsRequired =>
      'Acceptez les conditions pour continuer.';

  @override
  String get authDetailsCreate => 'Créer mon compte';

  @override
  String get authModeTitle => 'Comment allez-vous utiliser Tasky ?';

  @override
  String get authModeSubtitle =>
      'Vous pourrez changer à tout moment depuis l\'accueil.';

  @override
  String get authModeClientTitle => 'J\'ai besoin d\'aide';

  @override
  String get authModeClientMessage =>
      'Publiez une tâche et recevez des candidatures.';

  @override
  String get authModeProviderTitle => 'Je propose mes compétences';

  @override
  String get authModeProviderMessage =>
      'Trouvez des tâches près de chez vous et gagnez de l\'argent.';

  @override
  String get authModeLater => 'Je déciderai plus tard';

  @override
  String get authSkillsTitle => 'Choisissez vos compétences';

  @override
  String get authSkillsSubtitle =>
      'Nous vous montrerons d\'abord les tâches de ces catégories. Vous pourrez les modifier depuis votre profil.';

  @override
  String get authSkillsContinue => 'Continuer';

  @override
  String get authSkillsSkip => 'Passer';

  @override
  String get authPhoneHelper =>
      'Un code de vérification vous sera envoyé par SMS.';

  @override
  String get authPhoneSafeTitle => 'Simple et sécurisé';

  @override
  String get authPhoneSafeMessage =>
      'Aucun mot de passe à retenir. Votre numéro reste privé.';

  @override
  String get authPhoneNewQuestion => 'Nouveau sur Tasky ?';

  @override
  String get authPhoneCreateAccount => 'Créer un compte';

  @override
  String get authPhoneContinue => 'Continuer';

  @override
  String get authCodeNetworkHint =>
      'Vérifiez aussi que votre téléphone capte le réseau.';

  @override
  String get authCodeSafetyTitle => 'Gardez votre code secret';

  @override
  String get authDetailsPhotoTitle => 'Ajouter une photo';

  @override
  String get authDetailsPhotoSubtitle => 'Facultatif · À compléter plus tard';

  @override
  String get authDetailsTermsBefore => 'J\'accepte les ';

  @override
  String get authDetailsTermsLink => 'Conditions d\'utilisation';

  @override
  String get authDetailsTermsBetween => ' et la ';

  @override
  String get authDetailsPrivacyLink => 'Politique de confidentialité';

  @override
  String get authDetailsTermsAfter => '.';

  @override
  String get authDetailsHaveAccount => 'Déjà un compte ?';

  @override
  String get authDetailsSignIn => 'Se connecter';

  @override
  String get authComingSoon => 'Bientôt disponible.';

  @override
  String get commonComingSoon => 'Bientôt disponible.';

  @override
  String get profileMyTitle => 'Mon profil';

  @override
  String get profilePublicTitle => 'Profil';

  @override
  String get profileSettingsTooltip => 'Paramètres';

  @override
  String get profileMoreTooltip => 'Plus d\'options';

  @override
  String get profileDeletedAccount => 'Compte supprimé';

  @override
  String get profileEditButton => 'Modifier le profil';

  @override
  String get profileGetVerified => 'Faire vérifier mon profil';

  @override
  String get profileGetVerifiedInReview =>
      'Une demande est en cours de vérification.';

  @override
  String get profileStatRating => 'Note';

  @override
  String get profileStatTasks => 'Tâches réalisées';

  @override
  String get profileStatReviews => 'Avis';

  @override
  String get profileNoRating => 'Nouveau';

  @override
  String get profileSkillsTitle => 'Compétences';

  @override
  String get profileNoSkills => 'Aucune compétence pour le moment.';

  @override
  String get profilePortfolioTitle => 'Portfolio';

  @override
  String get profileReviewsTitle => 'Avis';

  @override
  String get profileRoleProvider => 'En tant que prestataire';

  @override
  String get profileRoleClient => 'En tant que client';

  @override
  String profileReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count avis)',
      one: '(1 avis)',
    );
    return '$_temp0';
  }

  @override
  String get profileNoReviewsAsProvider =>
      'Pas encore d\'avis en tant que prestataire.';

  @override
  String get profileNoReviewsAsClient =>
      'Pas encore d\'avis en tant que client.';

  @override
  String get profileHire => 'Engager';

  @override
  String get profileReport => 'Signaler';

  @override
  String get profileBlock => 'Bloquer';

  @override
  String get profileEditTitle => 'Modifier le profil';

  @override
  String get profileEditChangePhoto => 'Changer la photo';

  @override
  String get profileEditNameLabel => 'Nom complet';

  @override
  String get profileEditNameError => 'Entrez votre nom (2 caractères minimum).';

  @override
  String get profileEditCityLabel => 'Ville';

  @override
  String get profileEditBioLabel => 'Bio';

  @override
  String get profileEditBioHint => 'Présentez-vous en quelques mots.';

  @override
  String get profileEditTelegramLabel => 'Telegram (facultatif)';

  @override
  String get profileEditTelegramHint => 'nom_utilisateur';

  @override
  String get profileEditTelegramHelper =>
      'Partagé seulement après l\'attribution d\'une tâche.';

  @override
  String get profileEditTelegramError => '5 à 32 lettres, chiffres ou « _ ».';

  @override
  String get profileEditSkillsTitle => 'Compétences';

  @override
  String get profileEditSkillsSubtitle =>
      'Les catégories dans lesquelles vous proposez votre aide.';

  @override
  String get profileEditTagsTitle => 'Mots-clés';

  @override
  String profileEditTagsSubtitle(int max) {
    return 'Jusqu\'à $max mots-clés, par exemple Canva ou Excel.';
  }

  @override
  String get profileEditTagHint => 'Ajouter un mot-clé';

  @override
  String get profileEditTagAdd => 'Ajouter';

  @override
  String get profileEditRemove => 'Retirer';

  @override
  String profileEditPortfolioSubtitle(int max) {
    return 'Jusqu\'à $max réalisations.';
  }

  @override
  String get profileEditPortfolioAdd => 'Ajouter';

  @override
  String get profileEditPortfolioAddTitle => 'Nouvelle réalisation';

  @override
  String get profileEditPortfolioItemLabel => 'Titre';

  @override
  String get profileEditPortfolioItemHint => 'ex. Affiche pour le club photo';

  @override
  String get profileEditSave => 'Enregistrer';

  @override
  String get profileEditSaved => 'Profil enregistré.';

  @override
  String get profileEditDiscardTitle => 'Quitter sans enregistrer ?';

  @override
  String get profileEditDiscardMessage => 'Vos modifications seront perdues.';

  @override
  String get profileEditDiscardConfirm => 'Quitter';

  @override
  String get profileEditDiscardCancel => 'Continuer';

  @override
  String get profileVerifyTitle => 'Vérification du profil';

  @override
  String get profileVerifyIntro =>
      'Faites vérifier votre statut étudiant ou votre identité pour rassurer les autres utilisateurs.';

  @override
  String get profileVerifyStudentTitle => 'Badge étudiant';

  @override
  String get profileVerifyStudentDescription =>
      'Confirmez que vous êtes étudiant pour afficher le badge étudiant sur votre profil.';

  @override
  String get profileVerifyIdTitle => 'Badge identité';

  @override
  String get profileVerifyIdDescription =>
      'Confirmez votre identité pour renforcer la confiance sur votre profil.';

  @override
  String get profileVerificationNotVerified => 'Non vérifié';

  @override
  String get profileVerificationInReview => 'En cours';

  @override
  String get profileVerificationVerified => 'Vérifié';

  @override
  String get profileVerificationRejected => 'Refusé';

  @override
  String get profileVerifyVerifiedMessage =>
      'Ce badge apparaît sur votre profil.';

  @override
  String get profileVerifyInReviewMessage =>
      'Nous vérifions votre demande. Vous recevrez une notification.';

  @override
  String profileVerifyRejectedMessage(String reason) {
    return 'Demande refusée : $reason Vous pouvez réessayer.';
  }

  @override
  String get profileRejectionUnreadablePhoto => 'la photo était illisible.';

  @override
  String get profileRejectionNameMismatch =>
      'le nom ne correspond pas à votre profil.';

  @override
  String get profileRejectionExpiredDocument => 'le document a expiré.';

  @override
  String get profileRejectionOther => 'le document n\'a pas pu être vérifié.';

  @override
  String get profileVerifyMethodEmail => 'E-mail universitaire';

  @override
  String get profileVerifyMethodCard => 'Carte étudiant';

  @override
  String get profileVerifyEmailLabel => 'E-mail universitaire';

  @override
  String get profileVerifyEmailHint => 'prenom.nom@univ.dz';

  @override
  String get profileVerifyEmailError => 'Entrez une adresse e-mail valide.';

  @override
  String get profileVerifySendEmail => 'Envoyer le lien de vérification';

  @override
  String get profileVerifySent => 'Demande envoyée.';

  @override
  String get profileVerifyPrivacyTitle => 'Vos documents ne sont pas conservés';

  @override
  String get profileVerifyPrivacyMessage =>
      'Les photos sont supprimées après la vérification. Seul le badge est gardé.';

  @override
  String get profileAboutTitle => 'À propos';

  @override
  String profileCityCountry(String city) {
    return '$city, Algérie';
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
      other: '$count avis · $rating / 5',
      one: '1 avis · $rating / 5',
    );
    return '$_temp0';
  }

  @override
  String profileSeeAllReviews(int count) {
    return 'Voir les $count avis';
  }

  @override
  String profileReviewQuote(String comment) {
    return '« $comment »';
  }

  @override
  String get profileVerifyCardTitle => 'Faites vérifier votre profil';

  @override
  String get profileVerifyCardMessage =>
      'Obtenez les badges Étudiant et ID pour renforcer la confiance dans votre profil.';

  @override
  String get profileVerifyHeading => 'Renforcez la confiance sur Tasky';

  @override
  String get profileVerifyOneMethod => 'Une seule méthode suffit.';

  @override
  String get profileVerifyIdDocument => 'Un document d\'identité';

  @override
  String get profileVerifyChoosePhoto => 'Choisir une photo';

  @override
  String get providerSearchTitle => 'Trouver un prestataire';

  @override
  String get providerSearchHint => 'Nom ou compétence';

  @override
  String get providerSearchCategory => 'Catégorie';

  @override
  String get providerSearchCity => 'Ville';

  @override
  String get providerSearchBadge => 'Badge';

  @override
  String get providerSearchRating4 => 'Note 4+';

  @override
  String get providerSearchAllCategories => 'Toutes les catégories';

  @override
  String get providerSearchAllCities => 'Toutes les villes';

  @override
  String get providerSearchAnyBadge => 'Tous les profils';

  @override
  String get providerSearchResults => 'Résultats';

  @override
  String get providerSearchNew => 'Nouveau';

  @override
  String providerSearchTasksDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches réalisées',
      one: '1 tâche réalisée',
      zero: 'Aucune tâche réalisée',
    );
    return '$_temp0';
  }

  @override
  String providerSearchPage(int page, int total) {
    return 'Page $page sur $total';
  }

  @override
  String get providerSearchPrevious => 'Page précédente';

  @override
  String get providerSearchNext => 'Page suivante';

  @override
  String get providerSearchEmptyTitle => 'Aucun prestataire trouvé';

  @override
  String get providerSearchEmptyMessage =>
      'Essayez un autre mot-clé ou retirez des filtres.';

  @override
  String get providerSearchReset => 'Réinitialiser les filtres';

  @override
  String get homeTabHome => 'Accueil';

  @override
  String get homeTabTasks => 'Mes Missions';

  @override
  String get homeTabMessages => 'Messages';

  @override
  String get homeTabProfile => 'Profil';

  @override
  String get homeModeClient => 'Client';

  @override
  String get homeModeProvider => 'Prestataire';

  @override
  String get homeNotificationsTooltip => 'Notifications';

  @override
  String get homeProfileTooltip => 'Mon profil';

  @override
  String get homeClientBadge => 'Vue Client';

  @override
  String get homeClientTitle => 'Que souhaitez-vous déléguer aujourd\'hui ?';

  @override
  String get homeClientSubtitle =>
      'Publiez votre mission en 2 minutes et recevez des propositions d\'étudiants et prestataires qualifiés.';

  @override
  String get homePostTask => 'Poster une mission';

  @override
  String get homeStatActiveTasks => 'Missions actives';

  @override
  String get homeStatApplications => 'Candidatures';

  @override
  String get homeStatNew => 'Nouvelles';

  @override
  String get homeCategoriesTitle => 'Catégories';

  @override
  String get homeCategoriesAll => 'Toutes les spécialités';

  @override
  String get homeProvidersTitle => 'Trouver un prestataire';

  @override
  String get homeProvidersSubtitle =>
      'Talents certifiés et vérifiés en Algérie';

  @override
  String get homeSeeAll => 'Voir tout';

  @override
  String get homeViewProfile => 'Voir profil';

  @override
  String get homeNoProviders => 'Aucun prestataire pour le moment.';

  @override
  String get homeActiveTitle => 'Missions actives';

  @override
  String homeSeeAllCount(int count) {
    return 'Voir tout ($count)';
  }

  @override
  String get homeNoActiveTitle => 'Aucune mission active';

  @override
  String get homeNoActiveMessage =>
      'Publiez une mission pour recevoir des propositions.';

  @override
  String homePostedAgo(String time) {
    return 'Publiée $time';
  }

  @override
  String get homeRemote => 'À distance';

  @override
  String get homeInPerson => 'Sur place';

  @override
  String homeDeadline(String date, String left) {
    return '$date ($left)';
  }

  @override
  String homeApplicationsReceived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count candidatures reçues',
      one: '1 candidature reçue',
      zero: 'Aucune candidature',
    );
    return '$_temp0';
  }

  @override
  String homeTaskProvider(String name) {
    return 'Prestataire : $name';
  }

  @override
  String get homeOpenTask => 'Consulter';

  @override
  String get homeFollowTask => 'Suivre';

  @override
  String get homeProviderBadge => 'Espace Prestataire';

  @override
  String get homeProviderTitle =>
      'Trouvez des missions adaptées à vos compétences';

  @override
  String get homeProviderSubtitle =>
      'Découvrez des opportunités vérifiées de clients à travers toute l\'Algérie et postulez en quelques clics.';

  @override
  String get homeBrowseTasks => 'Parcourir les missions';

  @override
  String get homeSearchTasksHint => 'Rechercher par titre, compétence, wilaya…';

  @override
  String homeAllCount(String count) {
    return 'Toutes ($count)';
  }

  @override
  String get homeDirectRequestLabel => 'Demande directe reçue';

  @override
  String get homeDirectIgnore => 'Ignorer';

  @override
  String get homeDirectView => 'Voir l\'offre';

  @override
  String get homeDirectDeclineTitle => 'Ignorer cette demande ?';

  @override
  String homeDirectDeclineMessage(String name) {
    return '$name sera informé(e) que vous ne prenez pas cette mission.';
  }

  @override
  String get homeDirectDeclineCancel => 'Annuler';

  @override
  String get homeDirectDeclined => 'Demande ignorée.';

  @override
  String get homeCompleteTitle => 'Complétez votre profil';

  @override
  String homeCompletePercent(int percent) {
    return '$percent %';
  }

  @override
  String get homeCompleteSkills =>
      'Choisissez vos compétences pour recevoir des missions adaptées.';

  @override
  String get homeCompleteBio =>
      'Ajoutez une bio pour vous présenter aux clients.';

  @override
  String homeCompletePortfolio(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ajoutez $count exemples de réalisations pour augmenter vos chances d\'acceptation par les clients.',
      one: 'Ajoutez 1 exemple de réalisation pour augmenter vos chances d\'acceptation par les clients.',
    );
    return '$_temp0';
  }

  @override
  String get homeCompleteBadge =>
      'Faites vérifier votre profil pour rassurer les clients.';

  @override
  String get homeCompleteProfileButton => 'Compléter mon profil';

  @override
  String get homeCompletePortfolioButton => 'Compléter le portfolio';

  @override
  String get homeCompleteVerifyButton => 'Faire vérifier mon profil';

  @override
  String homeTasksInProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missions en cours',
      one: '1 mission en cours',
    );
    return '$_temp0';
  }

  @override
  String homeApplicationsSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count candidatures',
      one: '1 candidature',
    );
    return '$_temp0';
  }

  @override
  String homeNextStep(String date) {
    return 'Prochaine étape : livrable le $date';
  }

  @override
  String get homeManage => 'Gérer';

  @override
  String get homeRecommendedTitle => 'Missions selon vos compétences';

  @override
  String homeRecommendedSubtitle(String skills) {
    return 'Basé sur vos compétences : $skills';
  }

  @override
  String get homeRecommendedLatest => 'Les missions les plus récentes';

  @override
  String homeDue(String date) {
    return 'Échéance $date';
  }

  @override
  String homeOffers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offres',
      one: '1 offre',
      zero: 'Aucune offre',
    );
    return '$_temp0';
  }

  @override
  String get homeBudgetLabel => 'Budget proposé';

  @override
  String get homeNoTasksTitle => 'Aucune mission pour le moment';

  @override
  String get homeNoTasksMessage =>
      'Revenez bientôt ou ajoutez des compétences à votre profil.';

  @override
  String get taskDetailsTitle => 'Détails de la mission';

  @override
  String taskDetailsReference(String reference) {
    return 'Réf. #$reference';
  }

  @override
  String get taskDetailsBudget => 'Budget';

  @override
  String get taskDetailsDeadline => 'Échéance';

  @override
  String get taskDetailsPlace => 'Lieu';

  @override
  String get taskDetailsDescription => 'Description';

  @override
  String get taskDetailsReadMore => 'Lire la suite';

  @override
  String get taskDetailsReadLess => 'Réduire';

  @override
  String get taskDetailsClient => 'Client';

  @override
  String get taskDetailsAssignedProvider => 'Prestataire assigné';

  @override
  String taskDetailsTasksPosted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missions publiées',
      one: '1 mission publiée',
      zero: 'Aucune mission publiée',
    );
    return '$_temp0';
  }

  @override
  String taskDetailsTasksDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches réalisées',
      one: '1 tâche réalisée',
      zero: 'Aucune tâche réalisée',
    );
    return '$_temp0';
  }

  @override
  String get taskDetailsStatusWaiting => 'À confirmer';

  @override
  String get taskDetailsSafetyTitle => 'Conseil de sécurité';

  @override
  String get taskDetailsSafetyMessage =>
      'Rencontrez-vous dans un lieu public et prévenez un proche avant de vous déplacer.';

  @override
  String get taskDetailsCancelReasonTitle => 'Mission annulée';

  @override
  String taskDetailsViewApplications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir les candidatures ($count)',
      zero: 'Voir les candidatures',
    );
    return '$_temp0';
  }

  @override
  String get taskDetailsOpenChat => 'Ouvrir le chat';

  @override
  String get taskDetailsContact => 'Coordonnées';

  @override
  String get taskDetailsConfirmDone => 'Confirmer la fin';

  @override
  String taskDetailsRate(String name) {
    return 'Noter $name';
  }

  @override
  String get taskDetailsReviewed => 'Avis envoyé';

  @override
  String get taskDetailsHireAgain => 'Engager à nouveau';

  @override
  String get taskDetailsApply => 'Postuler';

  @override
  String get taskDetailsApplied => 'Candidature envoyée';

  @override
  String get taskDetailsAccept => 'Accepter';

  @override
  String get taskDetailsDecline => 'Refuser';

  @override
  String get taskDetailsWithdraw => 'Retirer ma candidature';

  @override
  String get taskDetailsWithdrawTitle => 'Retirer votre candidature ?';

  @override
  String get taskDetailsWithdrawMessage =>
      'Le client ne la verra plus. Vous pourrez postuler de nouveau tant que la mission est ouverte.';

  @override
  String get taskDetailsWithdrawn => 'Candidature retirée.';

  @override
  String get taskDetailsMarkDone => 'Marquer comme terminée';

  @override
  String get taskDetailsAwaitingConfirmation => 'En attente de confirmation';

  @override
  String get taskDetailsUnavailable => 'Mission plus disponible';

  @override
  String get taskDetailsEdit => 'Modifier';

  @override
  String get taskDetailsClose => 'Fermer la mission';

  @override
  String get taskDetailsCancel => 'Annuler la mission';

  @override
  String get taskDetailsReport => 'Signaler';

  @override
  String get taskDetailsBack => 'Retour';

  @override
  String get taskDetailsMarkDoneTitle => 'Marquer comme terminée ?';

  @override
  String get taskDetailsMarkDoneMessage =>
      'Le client devra confirmer la fin de la mission.';

  @override
  String get taskDetailsConfirmDoneTitle => 'Confirmer la fin ?';

  @override
  String taskDetailsConfirmDoneMessage(String name) {
    return 'Vous confirmez que $name a terminé la mission. Vous pourrez ensuite noter votre échange.';
  }

  @override
  String get taskDetailsCloseTitle => 'Fermer la mission ?';

  @override
  String get taskDetailsCloseMessage =>
      'Elle ne sera plus visible et les candidats seront informés.';

  @override
  String get taskDetailsCancelTitle => 'Annuler la mission';

  @override
  String get taskDetailsCancelMessage =>
      'L\'autre personne sera informée. Expliquez brièvement pourquoi.';

  @override
  String get taskDetailsCancelReasonLabel => 'Raison';

  @override
  String get taskDetailsCancelReasonHint =>
      'ex. Je ne suis plus disponible à cette date.';

  @override
  String get taskDetailsDeclineTitle => 'Refuser cette demande ?';

  @override
  String get taskDetailsDeclineMessage =>
      'Le client sera informé que vous ne prenez pas cette mission.';

  @override
  String get taskDetailsMarkedDone => 'Mission marquée comme terminée.';

  @override
  String get taskDetailsConfirmed => 'Mission terminée. Merci !';

  @override
  String get taskDetailsCancelled => 'Mission annulée.';

  @override
  String get taskDetailsClosed => 'Mission fermée.';

  @override
  String get taskDetailsAccepted =>
      'Demande acceptée. La mission vous est attribuée.';

  @override
  String get taskDetailsDeclined => 'Demande refusée.';

  @override
  String get postTaskTitle => 'Publier une tâche';

  @override
  String get postTaskEditTitle => 'Modifier la tâche';

  @override
  String postTaskStepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String postTaskDirectSubtitle(String step) {
    return 'Demande directe · $step';
  }

  @override
  String get postTaskStepDescription => 'Description';

  @override
  String get postTaskStepDetails => 'Détails';

  @override
  String get postTaskStepBudget => 'Budget et délai';

  @override
  String get postTaskSelectedProvider => 'Prestataire sélectionné';

  @override
  String get postTaskDirectHint =>
      'Votre demande sera envoyée uniquement à ce prestataire.';

  @override
  String get postTaskStep1Title => 'De quoi avez-vous besoin ?';

  @override
  String get postTaskStep1Subtitle =>
      'Choisissez une catégorie et donnez un titre à votre tâche.';

  @override
  String get postTaskCategory => 'Catégorie';

  @override
  String get postTaskCategoryRequired => 'Choisissez une catégorie.';

  @override
  String get postTaskTaskTitle => 'Titre de la tâche';

  @override
  String get postTaskTaskTitleHint => 'ex. Cours de maths à Alger';

  @override
  String get postTaskTaskTitleHelper => 'Un titre court et précis.';

  @override
  String get postTaskTaskTitleRequired => 'Donnez un titre à votre tâche.';

  @override
  String get postTaskStep2Title => 'Ajoutez les détails';

  @override
  String get postTaskDescription => 'Description';

  @override
  String get postTaskDescriptionHint =>
      'Décrivez ce que vous attendez et ce qui doit être livré.';

  @override
  String get postTaskDescriptionRequired => 'Décrivez votre tâche.';

  @override
  String get postTaskMode => 'Mode de réalisation';

  @override
  String get postTaskCity => 'Ville';

  @override
  String get postTaskCityHint => 'Choisissez la ville';

  @override
  String get postTaskCityRequired =>
      'Choisissez une ville pour une tâche sur place.';

  @override
  String get postTaskUseLocation => 'Utiliser ma position';

  @override
  String get postTaskLocationDenied => 'Autorisation de localisation refusée.';

  @override
  String get postTaskLocationUnavailable =>
      'Position indisponible. Choisissez la ville manuellement.';

  @override
  String get postTaskStep3Title => 'Budget et délai';

  @override
  String get postTaskBudget => 'Votre budget';

  @override
  String get postTaskBudgetHint => 'ex. 2000';

  @override
  String get postTaskBudgetRequired => 'Indiquez un budget.';

  @override
  String get postTaskDeadline => 'Date limite';

  @override
  String get postTaskDeadlineHint => 'Choisissez une date';

  @override
  String postTaskDeadlineHelper(String left) {
    return '$left · À partir d\'aujourd\'hui';
  }

  @override
  String get postTaskDeadlineRequired =>
      'Choisissez une date à partir d\'aujourd\'hui.';

  @override
  String get postTaskSummary => 'Récapitulatif';

  @override
  String get postTaskEditStep => 'Modifier';

  @override
  String get postTaskContinue => 'Continuer';

  @override
  String get postTaskPublish => 'Publier la tâche';

  @override
  String get postTaskSendRequest => 'Envoyer la demande';

  @override
  String get postTaskSave => 'Enregistrer';

  @override
  String get postTaskPublished => 'Tâche publiée.';

  @override
  String get postTaskSent => 'Demande envoyée.';

  @override
  String get postTaskSaved => 'Tâche modifiée.';

  @override
  String get postTaskDraftRestored => 'Brouillon restauré.';

  @override
  String get postTaskDiscardTitle => 'Abandonner le brouillon ?';

  @override
  String get postTaskDiscardMessage => 'Ce que vous avez saisi sera perdu.';

  @override
  String get postTaskDiscardConfirm => 'Abandonner';

  @override
  String get postTaskDiscardCancel => 'Continuer';

  @override
  String get rateTitle => 'Noter et donner un avis';

  @override
  String get rateSubtitle => 'Tâche terminée';

  @override
  String rateQuestion(String name) {
    return 'Comment était la tâche avec $name ?';
  }

  @override
  String get rateChoose => 'Choisissez une note de 1 à 5';

  @override
  String rateChosen(int stars, String word) {
    return '$stars / 5 · $word';
  }

  @override
  String rateStarLabel(int stars) {
    return '$stars sur 5';
  }

  @override
  String get rateLabel1 => 'Mauvais';

  @override
  String get rateLabel2 => 'Moyen';

  @override
  String get rateLabel3 => 'Bien';

  @override
  String get rateLabel4 => 'Très bien';

  @override
  String get rateLabel5 => 'Excellent';

  @override
  String get rateCommentLabel => 'Votre avis (facultatif)';

  @override
  String get rateCommentHint => 'Partagez votre expérience…';

  @override
  String get rateVisibilityRule =>
      'Votre avis apparaît une fois que vous avez tous les deux donné une note.';

  @override
  String get rateSend => 'Envoyer mon avis';

  @override
  String get rateLater => 'Plus tard';

  @override
  String get rateThanks => 'Merci pour votre avis !';

  @override
  String rateSaved(int stars, String name) {
    return 'Votre note de $stars / 5 pour $name a bien été enregistrée.';
  }

  @override
  String get rateAlreadySent => 'Vous avez déjà noté cette tâche.';

  @override
  String rateVisibleLater(String name) {
    return 'Votre avis apparaîtra quand $name aura aussi donné sa note.';
  }

  @override
  String get rateNowVisible =>
      'Vous avez tous les deux donné une note : vos avis sont maintenant visibles.';

  @override
  String get rateSeeMyTasks => 'Voir mes tâches';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsPreferences => 'Préférences';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsReminders => 'Rappels d\'échéance';

  @override
  String get settingsRemindersSubtitle =>
      'Une notification la veille de chaque échéance.';

  @override
  String get settingsAccount => 'Compte';

  @override
  String get settingsBadges => 'Badges de vérification';

  @override
  String get settingsBlockedUsers => 'Utilisateurs bloqués';

  @override
  String get settingsSignOut => 'Se déconnecter';

  @override
  String get settingsSignOutTitle => 'Se déconnecter ?';

  @override
  String get settingsSignOutMessage =>
      'Vous pourrez vous reconnecter avec votre numéro de téléphone.';

  @override
  String get settingsDeleteAccount => 'Supprimer mon compte';

  @override
  String get settingsDeleteTitle => 'Supprimer votre compte ?';

  @override
  String get settingsDeleteMessage =>
      'Votre nom, votre photo, vos compétences, vos badges et votre numéro seront effacés. Vos tâches ouvertes et vos candidatures en attente seront fermées. Cette action est définitive.';

  @override
  String get settingsDeleteConfirm => 'Supprimer';

  @override
  String get settingsCancel => 'Annuler';

  @override
  String settingsVersion(String version) {
    return 'Tasky · version $version';
  }

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonCopy => 'Copier';

  @override
  String get commonCopied => 'Copié dans le presse-papiers.';

  @override
  String get commonSeeMore => 'Afficher plus';

  @override
  String get commonOfflineBanner => 'Hors ligne · données enregistrées';

  @override
  String get tasksBrowseTitle => 'Parcourir les tâches';

  @override
  String get tasksBrowseHint => 'Rechercher une mission…';

  @override
  String get tasksBrowseFilters => 'Filtres';

  @override
  String get tasksBrowseAllCategories => 'Toutes';

  @override
  String get tasksBrowseResults => 'Résultats';

  @override
  String get tasksBrowseEmptyTitle => 'Aucune mission trouvée';

  @override
  String get tasksBrowseEmptyMessage =>
      'Essayez un autre mot-clé ou retirez des filtres.';

  @override
  String get tasksBrowseShowMore => 'Afficher plus de missions';

  @override
  String get tasksBrowseFilterTitle => 'Filtrer les missions';

  @override
  String get tasksBrowseCategories => 'Catégories';

  @override
  String get tasksBrowseBudget => 'Budget (DZD)';

  @override
  String get tasksBrowseBudgetMin => 'Minimum';

  @override
  String get tasksBrowseBudgetMax => 'Maximum';

  @override
  String get tasksBrowseMode => 'Mode de travail';

  @override
  String get tasksBrowseAllModes => 'Tous';

  @override
  String get tasksBrowseCity => 'Ville';

  @override
  String get tasksBrowseDeadline => 'Échéance';

  @override
  String get tasksBrowseDeadlineAny => 'Toutes';

  @override
  String get tasksBrowseDeadlineWeek => 'Cette semaine';

  @override
  String get tasksBrowseDeadlineMonth => 'Ce mois-ci';

  @override
  String get tasksBrowseReset => 'Réinitialiser';

  @override
  String get tasksBrowseShowResults => 'Afficher les résultats';

  @override
  String tasksBrowseResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missions',
      one: '1 mission',
      zero: 'Aucune mission',
    );
    return '$_temp0';
  }

  @override
  String tasksBrowsePostedBy(String name) {
    return 'Publiée par $name';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Tout marquer comme lu';

  @override
  String get notificationsToday => 'Aujourd\'hui';

  @override
  String get notificationsEarlier => 'Plus tôt';

  @override
  String get notificationsEmptyTitle => 'Aucune notification';

  @override
  String get notificationsEmptyMessage =>
      'Les nouvelles candidatures et les rappels apparaîtront ici.';

  @override
  String get notificationsSomeone => 'Quelqu\'un';

  @override
  String get notificationsUnknownTask => 'une mission';

  @override
  String notificationsNewApplication(String actor, String task) {
    return '$actor a postulé à « $task ».';
  }

  @override
  String notificationsApplicationAccepted(String task) {
    return 'Votre candidature pour « $task » a été acceptée.';
  }

  @override
  String notificationsApplicationNotSelected(String task) {
    return 'Votre candidature pour « $task » n\'a pas été retenue.';
  }

  @override
  String notificationsDirectRequest(String actor, String task) {
    return '$actor vous a envoyé une demande directe pour « $task ».';
  }

  @override
  String notificationsDirectRequestAccepted(String actor, String task) {
    return '$actor a accepté votre demande pour « $task ».';
  }

  @override
  String notificationsTaskMarkedDone(String actor, String task) {
    return '$actor a marqué « $task » comme terminée.';
  }

  @override
  String notificationsTaskCancelled(String task) {
    return '« $task » a été annulée.';
  }

  @override
  String notificationsReviewReminder(String actor, String task) {
    return 'Pensez à noter $actor pour « $task ».';
  }

  @override
  String notificationsDeadlineReminder(String task) {
    return '« $task » arrive à échéance.';
  }

  @override
  String notificationsUnansweredApplications(String task) {
    return 'Des candidatures attendent votre réponse pour « $task ».';
  }

  @override
  String get applyTitle => 'Postuler à cette mission';

  @override
  String get applyMessageLabel => 'Votre message';

  @override
  String get applyMessageHint =>
      'Expliquez en quelques mots comment vous allez réaliser la mission.';

  @override
  String get applyMessageHelper => 'Entre 10 et 300 caractères.';

  @override
  String get applySend => 'Envoyer ma candidature';

  @override
  String get applySent => 'Candidature envoyée.';

  @override
  String get applicationsTitle => 'Candidatures';

  @override
  String applicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count candidatures',
      one: '1 candidature',
      zero: 'Aucune candidature',
    );
    return '$_temp0';
  }

  @override
  String get applicationsSortNewest => 'Plus récentes';

  @override
  String get applicationsSortBest => 'Mieux notées';

  @override
  String get applicationsEmptyTitle => 'Aucune candidature';

  @override
  String get applicationsEmptyMessage =>
      'Aucune candidature pour le moment. Nous vous préviendrons.';

  @override
  String get applicationsAccept => 'Accepter';

  @override
  String get applicationsAccepted =>
      'Candidature acceptée. La mission est attribuée.';

  @override
  String get applicationsAssigned => 'Mission attribuée';

  @override
  String get applicationsAlreadyHandled =>
      'Cette candidature a déjà été traitée.';

  @override
  String acceptTitle(String name) {
    return 'Accepter $name ?';
  }

  @override
  String acceptMessage(String name) {
    return 'La mission sera attribuée à $name, les autres candidats seront informés et vous verrez vos coordonnées respectives.';
  }

  @override
  String get acceptConfirm => 'Confirmer';

  @override
  String get myTasksSubtitle =>
      'Suivez vos missions, de la publication à l\'avis.';

  @override
  String get myTasksTabOpen => 'Ouvertes';

  @override
  String get myTasksTabAssigned => 'Attribuées';

  @override
  String get myTasksTabCompleted => 'Terminées';

  @override
  String get myTasksTabCancelled => 'Annulées';

  @override
  String get myTasksEmptyOpenTitle => 'Aucune mission ouverte';

  @override
  String get myTasksEmptyOpenClient =>
      'Publiez une mission pour recevoir des candidatures.';

  @override
  String get myTasksEmptyOpenProvider =>
      'Parcourez les missions et postulez à celles qui vous plaisent.';

  @override
  String get myTasksEmptyAssignedTitle => 'Aucune mission attribuée';

  @override
  String get myTasksEmptyAssignedMessage =>
      'Les missions en cours apparaîtront ici.';

  @override
  String get myTasksEmptyCompletedTitle => 'Aucune mission terminée';

  @override
  String get myTasksEmptyCompletedMessage =>
      'Vos missions terminées apparaîtront ici.';

  @override
  String get myTasksEmptyCancelledTitle => 'Aucune mission annulée';

  @override
  String get myTasksEmptyCancelledMessage =>
      'Les missions annulées apparaîtront ici.';

  @override
  String myTasksApplicationsShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count candidatures',
      one: '1 candidature',
      zero: 'Aucune candidature',
    );
    return '$_temp0';
  }

  @override
  String get myTasksAssigned => 'Mission attribuée';

  @override
  String get myTasksApplied => 'Candidature envoyée';

  @override
  String get myTasksDirectRequest => 'Demande directe';

  @override
  String get myTasksNotSelected => 'Non retenue';

  @override
  String myTasksDeadline(String date) {
    return 'Échéance le $date';
  }

  @override
  String get messagesSubtitle => 'Vos conversations par mission.';

  @override
  String get messagesEmptyTitle => 'Aucune conversation';

  @override
  String get messagesEmptyMessage =>
      'Une conversation s\'ouvre dès qu\'une mission est attribuée.';

  @override
  String get messagesNoMessage => 'Aucun message pour le moment.';

  @override
  String messagesYou(String text) {
    return 'Vous : $text';
  }

  @override
  String get chatFallbackTitle => 'Conversation';

  @override
  String get chatViewTask => 'Voir la mission';

  @override
  String get chatInputHint => 'Écrire un message…';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatClosed =>
      'Cette conversation est fermée : la mission est terminée ou annulée.';

  @override
  String get chatEmpty => 'Dites bonjour pour démarrer la conversation.';

  @override
  String get chatBlock => 'Bloquer';

  @override
  String get chatReport => 'Signaler';

  @override
  String get chatViewProfile => 'Voir le profil';

  @override
  String get chatContact => 'Coordonnées';

  @override
  String get contactSheetTitle => 'Coordonnées';

  @override
  String get contactPrivacy =>
      'Ces coordonnées sont visibles uniquement par les deux personnes de la mission.';

  @override
  String get contactCall => 'Appeler';

  @override
  String get contactWhatsapp => 'WhatsApp';

  @override
  String get contactTelegram => 'Telegram';

  @override
  String get contactCopyNumber => 'Copier le numéro';

  @override
  String get contactCopyLink => 'Copier le lien';

  @override
  String get contactCopied => 'Copié dans le presse-papiers.';

  @override
  String get contactUnavailable => 'Aucune coordonnée n\'est disponible.';

  @override
  String get reportTitle => 'Signaler';

  @override
  String reportTitleUser(String name) {
    return 'Signaler $name';
  }

  @override
  String get reportReasonScam => 'Arnaque ou fraude';

  @override
  String get reportReasonFakeProfile => 'Faux profil';

  @override
  String get reportReasonInappropriate => 'Contenu inapproprié';

  @override
  String get reportReasonHarassment => 'Harcèlement';

  @override
  String get reportReasonUnsafe => 'Rencontre dangereuse';

  @override
  String get reportReasonOther => 'Autre';

  @override
  String get reportNoteLabel => 'Précisions (optionnel)';

  @override
  String get reportNoteHint => 'Décrivez le problème…';

  @override
  String get reportAlsoBlock => 'Bloquer aussi cette personne';

  @override
  String get reportSend => 'Envoyer le signalement';

  @override
  String get reportSent => 'Signalement envoyé. Merci.';

  @override
  String get reportChooseReason => 'Choisissez une raison.';

  @override
  String get reportBlockedToo => 'La personne a aussi été bloquée.';

  @override
  String blockTitle(String name) {
    return 'Bloquer $name ?';
  }

  @override
  String get blockMessage =>
      'Vous ne verrez plus ses missions, ses candidatures ni ses messages, et elle ne verra plus les vôtres. Vous pouvez la débloquer dans les paramètres.';

  @override
  String get blockConfirm => 'Bloquer';

  @override
  String blockedMessage(String name) {
    return '$name est bloqué.';
  }

  @override
  String get blockedUsersEmptyTitle => 'Aucun utilisateur bloqué';

  @override
  String get blockedUsersEmptyMessage =>
      'Les personnes que vous bloquez apparaîtront ici.';

  @override
  String get blockedUsersUnblock => 'Débloquer';

  @override
  String blockedUsersUnblocked(String name) {
    return '$name est débloqué.';
  }

  @override
  String blockedUsersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count utilisateurs',
      one: '1 utilisateur',
      zero: 'Aucun utilisateur',
    );
    return '$_temp0';
  }

  @override
  String tasksBrowseShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count missions',
      one: 'Afficher 1 mission',
      zero: 'Afficher les résultats',
    );
    return '$_temp0';
  }

  @override
  String get myTasksTabApplied => 'Candidatures';

  @override
  String get myTasksEmptyAppliedTitle => 'Aucune candidature';

  @override
  String get myTasksEmptyAppliedMessage =>
      'Parcourez les missions et postulez à celles qui vous plaisent.';

  @override
  String contactTitleName(String name) {
    return 'Contacter $name';
  }

  @override
  String get myTasksRequestChip => 'Demande';

  @override
  String get settingsSafetyTips => 'Conseils de sécurité';

  @override
  String get settingsSafetyBody =>
      'Rencontrez-vous dans un lieu public. Prévenez un proche avant un rendez-vous. Ne payez jamais à l\'avance en dehors de l\'application. Signalez tout comportement suspect depuis le menu ⋮.';

  @override
  String get settingsTerms => 'Conditions et confidentialité';

  @override
  String get settingsTermsBody =>
      'Tasky est un projet académique de l\'ENSIA. Les données de démonstration sont stockées localement sur cet appareil. En utilisant l\'application, vous acceptez de respecter les autres utilisateurs et de ne pas publier de contenu illégal ou dangereux.';
}

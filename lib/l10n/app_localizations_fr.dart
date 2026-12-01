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
  String get authPhoneTitle => 'Votre numéro de téléphone';

  @override
  String get authPhoneSubtitle =>
      'Nous vous enverrons un code à 6 chiffres par SMS.';

  @override
  String get authPhoneLabel => 'Numéro de téléphone';

  @override
  String get authPhoneHint => '5XX XX XX XX';

  @override
  String get authPhoneInvalid => 'Entrez les 9 chiffres après +213.';

  @override
  String get authPhonePrivacyTitle => 'Votre numéro reste privé';

  @override
  String get authPhonePrivacyMessage =>
      'Il n\'apparaît jamais sur votre profil. Il est partagé uniquement avec la personne avec qui vous travaillez, une fois la tâche attribuée.';

  @override
  String get authPhoneSendCode => 'Recevoir le code';

  @override
  String get authCodeTitle => 'Entrez le code';

  @override
  String authCodeSubtitle(String phone) {
    return 'Nous avons envoyé un code à 6 chiffres au $phone.';
  }

  @override
  String get authCodeFieldLabel => 'Code à 6 chiffres';

  @override
  String get authCodeWrong => 'Code incorrect. Vérifiez-le et réessayez.';

  @override
  String get authCodeResend => 'Renvoyer le code';

  @override
  String authCodeResendIn(int seconds) {
    return 'Renvoyer le code dans $seconds s';
  }

  @override
  String get authCodeResent => 'Un nouveau code a été envoyé.';

  @override
  String get authCodeChangeNumber => 'Changer de numéro';

  @override
  String get authCodeSafetyMessage =>
      'Tasky ne vous demandera jamais ce code. Ne le partagez avec personne.';

  @override
  String get authCodeVerify => 'Vérifier';

  @override
  String get authDetailsTitle => 'Vos informations';

  @override
  String get authDetailsSubtitle =>
      'C\'est ce que les autres verront sur votre profil.';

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
  String get authDetailsTerms =>
      'J\'accepte les conditions d\'utilisation et la politique de confidentialité de Tasky.';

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
}

import 'package:tasky/data/data.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Translated texts for profile data that the data layer stores as codes.
extension ProfileLabels on AppLocalizations {
  /// The name, or "Compte supprimé" for a deleted account.
  String displayName(AppUser user) =>
      user.isDeleted ? profileDeletedAccount : user.name;

  /// "Amina Belkacem" -> "Amina B." (review cards, as in Figma).
  String shortName(AppUser user) {
    if (user.isDeleted) return profileDeletedAccount;
    final parts = user.name.trim().split(RegExp(r'\s+'));
    if (parts.length < 2) return user.name.trim();
    return '${parts.first} ${parts.last[0]}.';
  }

  String reviewRole(ReviewRole role) => switch (role) {
    ReviewRole.asProvider => profileRoleProvider,
    ReviewRole.asClient => profileRoleClient,
  };

  String rejectionReason(VerificationRejection reason) => switch (reason) {
    VerificationRejection.unreadablePhoto => profileRejectionUnreadablePhoto,
    VerificationRejection.nameMismatch => profileRejectionNameMismatch,
    VerificationRejection.expiredDocument => profileRejectionExpiredDocument,
    VerificationRejection.other => profileRejectionOther,
  };

  String verificationStatus(VerificationStatus status) => switch (status) {
    VerificationStatus.notVerified => profileVerificationNotVerified,
    VerificationStatus.inReview => profileVerificationInReview,
    VerificationStatus.verified => profileVerificationVerified,
    VerificationStatus.rejected => profileVerificationRejected,
  };
}

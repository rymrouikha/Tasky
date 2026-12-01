import 'package:flutter/material.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Display text and icon for the report reasons of the S1 sheet.
extension ReportReasonUi on ReportReason {
  String label(AppLocalizations l10n) => switch (this) {
    ReportReason.scamOrFraud => l10n.reportReasonScam,
    ReportReason.fakeProfile => l10n.reportReasonFakeProfile,
    ReportReason.inappropriateContent => l10n.reportReasonInappropriate,
    ReportReason.harassment => l10n.reportReasonHarassment,
    ReportReason.unsafeInPerson => l10n.reportReasonUnsafe,
    ReportReason.other => l10n.reportReasonOther,
  };

  IconData get icon => switch (this) {
    ReportReason.scamOrFraud => Icons.gpp_maybe_outlined,
    ReportReason.fakeProfile => Icons.person_off_outlined,
    ReportReason.inappropriateContent => Icons.visibility_off_outlined,
    ReportReason.harassment => Icons.report_gmailerrorred_outlined,
    ReportReason.unsafeInPerson => Icons.shield_outlined,
    ReportReason.other => Icons.more_horiz_rounded,
  };
}

import 'package:flutter/material.dart';
import 'package:tasky/core/widgets/app_status_chip.dart';
import 'package:tasky/core/widgets/app_verification_badge.dart';
import 'package:tasky/data/models/enums.dart';
import 'package:tasky/l10n/app_localizations.dart';

// Bridges between data-layer enums and the shared widgets.
//
// The data layer never holds display text and the widgets use their own
// enums, so screens go through these extensions:
//
// ```dart
// AppStatusChip(status: task.status.toApp(), label: task.status.label(l10n));
// AppCategoryTile(icon: c.icon, label: c.label(l10n), onTap: ...);
// for (final b in user.badges)
//   AppVerificationBadge(type: b.toApp(), label: b.label(l10n)),
// ```
//
// Import with `package:tasky/core/utils/utils.dart`.

extension TaskStatusUi on TaskStatus {
  AppTaskStatus toApp() => switch (this) {
    TaskStatus.open => AppTaskStatus.open,
    TaskStatus.assigned => AppTaskStatus.assigned,
    TaskStatus.completed => AppTaskStatus.completed,
    TaskStatus.cancelled => AppTaskStatus.cancelled,
  };

  String label(AppLocalizations l10n) => switch (this) {
    TaskStatus.open => l10n.commonStatusOpen,
    TaskStatus.assigned => l10n.commonStatusAssigned,
    TaskStatus.completed => l10n.commonStatusCompleted,
    TaskStatus.cancelled => l10n.commonStatusCancelled,
  };
}

extension BadgeTypeUi on BadgeType {
  AppVerificationType toApp() => switch (this) {
    BadgeType.student => AppVerificationType.student,
    BadgeType.id => AppVerificationType.id,
  };

  /// "Étudiant vérifié" / "ID vérifié".
  String label(AppLocalizations l10n) => switch (this) {
    BadgeType.student => l10n.commonBadgeStudent,
    BadgeType.id => l10n.commonBadgeId,
  };
}

extension TaskCategoryUi on TaskCategory {
  IconData get icon => switch (this) {
    TaskCategory.design => Icons.palette_outlined,
    TaskCategory.photoVideo => Icons.photo_camera_outlined,
    TaskCategory.translation => Icons.translate_rounded,
    TaskCategory.writing => Icons.edit_outlined,
    TaskCategory.presentations => Icons.slideshow_outlined,
    TaskCategory.techCode => Icons.code_rounded,
    TaskCategory.tutoring => Icons.school_outlined,
    TaskCategory.other => Icons.more_horiz_rounded,
  };

  String label(AppLocalizations l10n) => switch (this) {
    TaskCategory.design => l10n.commonCategoryDesign,
    TaskCategory.photoVideo => l10n.commonCategoryPhotoVideo,
    TaskCategory.translation => l10n.commonCategoryTranslation,
    TaskCategory.writing => l10n.commonCategoryWriting,
    TaskCategory.presentations => l10n.commonCategoryPresentations,
    TaskCategory.techCode => l10n.commonCategoryTechCode,
    TaskCategory.tutoring => l10n.commonCategoryTutoring,
    TaskCategory.other => l10n.commonCategoryOther,
  };
}

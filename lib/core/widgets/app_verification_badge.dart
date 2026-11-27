import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Kind of verification shown by [AppVerificationBadge].
enum AppVerificationType {
  /// Cyan pill with a graduation-cap icon ("Étudiant Vérifié").
  student,

  /// Green pill with a shield icon ("ID Vérifié").
  id,
}

/// Verification pill (H1, H4, T1b, T4, M2, P4).
///
/// - default: 11px Bold, padding 11×3, 1px tinted border (T1b person card).
/// - [compact]: 10px SemiBold, padding 8×2, no border (H1 provider cards).
///
/// The label is passed in so it can be localized.
class AppVerificationBadge extends StatelessWidget {
  const AppVerificationBadge({
    super.key,
    required this.type,
    required this.label,
    this.compact = false,
  });

  final AppVerificationType type;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isStudent = type == AppVerificationType.student;
    final fg = isStudent ? AppColors.accent700 : AppColors.success;
    final bg = isStudent ? AppColors.accent50 : AppColors.success50;
    final icon = isStudent ? Icons.school_rounded : Icons.verified_user_rounded;

    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2)
          : const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: compact ? null : Border.all(color: fg.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 11 : 13, color: fg),
          SizedBox(width: compact ? 2 : 4),
          Text(
            label,
            style: compact
                ? AppTextStyles.micro.copyWith(color: fg)
                : AppTextStyles.micro.copyWith(
                    color: fg,
                    fontSize: 11,
                    height: 16.5 / 11,
                    fontWeight: FontWeight.w700,
                  ),
          ),
        ],
      ),
    );
  }
}

/// Small cyan circle with a white check, shown next to a verified name
/// (T1b "Lina Hamidi ✓").
class AppVerifiedTick extends StatelessWidget {
  const AppVerifiedTick({super.key, this.size = 16});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.accent,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.check_rounded,
        size: size * 0.65,
        color: AppColors.surface,
      ),
    );
  }
}

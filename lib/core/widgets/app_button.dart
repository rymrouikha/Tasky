import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Visual style of an [AppButton].
enum AppButtonVariant {
  /// Orange fill, white text ("Poster une mission", "Continuer", "Accepter").
  primary,

  /// White fill, line-strong border, ink text ("Voir profil", "Annuler").
  secondary,

  /// White fill, line-strong border, orange-700 text ("Afficher plus de tâches").
  outlinedAccent,
}

/// Full-height Tasky button (52px, radius 12, label-l text).
///
/// Passing a null [onPressed] renders the disabled state seen on T7
/// ("Envoyer mon avis"): line-grey fill and ink-500 text.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expanded = true,
    this.height = AppDimensions.buttonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// Optional leading icon (e.g. `Icons.add_rounded`).
  final IconData? icon;

  /// When true the button fills the available width.
  final bool expanded;
  final double height;

  bool get _enabled => onPressed != null;

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color foreground;
    BorderSide border = BorderSide.none;

    if (!_enabled) {
      background = AppColors.line;
      foreground = AppColors.ink500;
    } else {
      switch (variant) {
        case AppButtonVariant.primary:
          background = AppColors.primary;
          foreground = AppColors.surface;
        case AppButtonVariant.secondary:
          background = AppColors.surface;
          foreground = AppColors.ink;
          border = const BorderSide(color: AppColors.lineStrong);
        case AppButtonVariant.outlinedAccent:
          background = AppColors.surface;
          foreground = AppColors.primary700;
          border = const BorderSide(color: AppColors.lineStrong);
      }
    }

    final textStyle = AppTextStyles.labelL.copyWith(color: foreground);

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppDimensions.iconM, color: foreground),
          const SizedBox(width: AppDimensions.spacingS),
        ],
        Flexible(
          child: Text(
            label,
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );

    return SizedBox(
      width: expanded ? double.infinity : null,
      height: height,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: background,
          disabledBackgroundColor: background,
          foregroundColor: foreground,
          disabledForegroundColor: foreground,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingM,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            side: border,
          ),
        ),
        child: content,
      ),
    );
  }
}

/// Inline text action ("Voir tout ›", "Lire la suite", "Plus tard",
/// "Créer un compte").
class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.primary700,
    this.style,
    this.showChevron = false,
    this.underline = false,
    this.dense = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;

  /// Defaults to label-m (14 / SemiBold).
  final TextStyle? style;

  /// Adds a trailing chevron that flips in RTL ("Voir tout ›").
  final bool showChevron;
  final bool underline;

  /// Drops the 40px minimum height (inline use inside cards).
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? AppTextStyles.label).copyWith(
      color: color,
      decoration: underline ? TextDecoration.underline : null,
      decorationColor: color,
    );
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppDimensions.radiusS),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: dense ? 0 : 40),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Flexible: long labels wrap instead of overflowing.
            Flexible(child: Text(label, style: base)),
            if (showChevron) ...[
              const SizedBox(width: 2),
              Icon(
                Icons.chevron_right_rounded,
                size: (base.fontSize ?? 14) + 2,
                color: color,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

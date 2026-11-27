import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';

/// Visual style of an [AppIconButton].
enum AppIconButtonVariant {
  /// Orange square with white icon (chat send button, M2).
  filled,

  /// White square with line-strong border (pagination, H4).
  outlined,
}

/// Square 48px icon button with radius 12.
///
/// A null [onPressed] renders the disabled state (greyed icon), as on the
/// "previous page" button in H4.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.variant = AppIconButtonVariant.outlined,
    this.size = AppDimensions.minTapTarget,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final filled = variant == AppIconButtonVariant.filled;

    final background = filled
        ? (enabled ? AppColors.primary : AppColors.line)
        : AppColors.surface;
    final foreground = filled
        ? (enabled ? AppColors.surface : AppColors.ink500)
        : (enabled ? AppColors.ink : AppColors.lineStrong);

    final button = Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        side: filled
            ? BorderSide.none
            : const BorderSide(color: AppColors.lineStrong),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, size: AppDimensions.iconL, color: foreground),
        ),
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

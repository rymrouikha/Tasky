import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Visual style of an [AppCategoryTile].
enum AppCategoryTileStyle {
  /// H1 grid: white tile, 1px line border, radius 12, 40px
  /// background-coloured icon box, 12px SemiBold label.
  browse,

  /// T3-1 picker: accent-50 tile, radius 16, 28px icon, 12px label.
  /// Selected = primary-50 fill + 2px primary border.
  picker,
}

/// Category tile used in category grids.
class AppCategoryTile extends StatelessWidget {
  const AppCategoryTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.style = AppCategoryTileStyle.browse,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final AppCategoryTileStyle style;

  /// Only used by [AppCategoryTileStyle.picker].
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final picker = style == AppCategoryTileStyle.picker;
    final radius = picker ? AppDimensions.radiusL : AppDimensions.radiusM;

    final Color bg;
    final BorderSide side;
    if (picker) {
      bg = selected ? AppColors.primary50 : AppColors.accent50;
      side = selected
          ? const BorderSide(color: AppColors.primary, width: 2)
          : BorderSide.none;
    } else {
      bg = AppColors.surface;
      side = const BorderSide(color: AppColors.line);
    }

    final iconWidget = picker
        ? Icon(icon, size: 28, color: AppColors.ink)
        : Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            ),
            child: Icon(icon, size: AppDimensions.iconM, color: AppColors.ink),
          );

    return Semantics(
      button: true,
      selected: picker ? selected : null,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: side,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: picker ? 88 : 84,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                iconWidget,
                SizedBox(height: picker ? AppDimensions.spacingS : 6),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: picker
                      ? AppTextStyles.captionM.copyWith(color: AppColors.ink)
                      : AppTextStyles.labelS,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

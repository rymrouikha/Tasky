import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Selectable pill used for filters and quick picks
/// (H3 categories, T4 sort, T3-3 budget presets, H4 dropdown filters).
///
/// 36px, fully rounded, label-m text.
/// - unselected: white, line-strong border, ink-600 text
/// - selected: primary-50 fill, primary border, primary-700 text, optional
///   leading check ([showCheck])
/// - [showDropdown] adds a trailing chevron (H4 "Catégorie ▾").
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.showCheck = false,
    this.showDropdown = false,
    this.expanded = false,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final bool showCheck;
  final bool showDropdown;

  /// Centres the label and lets the chip fill its parent (T4 sort chips,
  /// T3-3 budget presets).
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.primary700 : AppColors.ink600;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.primary50 : AppColors.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.lineStrong,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onSelected == null ? null : () => onSelected!(!selected),
          child: Container(
            height: AppDimensions.chipHeight,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: expanded ? Alignment.center : null,
            child: Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (showCheck && selected) ...[
                  Icon(
                    Icons.check_rounded,
                    size: AppDimensions.iconS,
                    color: fg,
                  ),
                  const SizedBox(width: AppDimensions.spacingS),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      color: showDropdown && !selected ? AppColors.ink : fg,
                    ),
                  ),
                ),
                if (showDropdown) ...[
                  const SizedBox(width: AppDimensions.spacingXS),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: AppDimensions.iconM,
                    color: selected ? fg : AppColors.ink,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

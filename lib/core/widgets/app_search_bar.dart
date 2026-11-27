import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Search field used on H3 (Parcourir les tâches) and H4 (Trouver un
/// prestataire): 52px, white, line-strong border, radius 12, leading search
/// icon.
///
/// When [onFilterTap] is set, a "Filtres · n" button is shown next to the
/// field, as on H3.
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onFilterTap,
    this.filterLabel,
    this.filterCount = 0,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Shows the filter button when non-null.
  final VoidCallback? onFilterTap;

  /// Filter button label, e.g. "Filtres". Rendered as "Filtres · 0".
  final String? filterLabel;
  final int filterCount;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      borderSide: const BorderSide(color: AppColors.lineStrong),
    );

    final field = SizedBox(
      height: AppDimensions.inputHeight,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: AppTextStyles.body,
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.body.copyWith(color: AppColors.ink500),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: AppDimensions.iconL,
            color: AppColors.ink600,
          ),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );

    if (onFilterTap == null) return field;

    return Row(
      children: [
        Expanded(child: field),
        const SizedBox(width: AppDimensions.spacingS),
        Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            side: const BorderSide(color: AppColors.lineStrong),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onFilterTap,
            child: SizedBox(
              height: AppDimensions.inputHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingS,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.tune_rounded,
                      size: AppDimensions.iconM,
                      color: AppColors.ink,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${filterLabel ?? ''} · $filterCount',
                      style: AppTextStyles.label,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

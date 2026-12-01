import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Tasky bottom sheet: white, radius 24 on the top corners, drag handle,
/// optional title (A4 city picker, T2 apply, M3 contact links, S1 report,
/// P5 language).
///
/// ```dart
/// final city = await AppBottomSheet.show<String>(
///   context,
///   title: l10n.authDetailsCityLabel,
///   builder: (sheetContext) => Column(
///     mainAxisSize: MainAxisSize.min,
///     children: [
///       for (final c in kLaunchCities)
///         AppSheetOption(
///           label: c,
///           selected: c == current,
///           onTap: () => Navigator.pop(sheetContext, c),
///         ),
///     ],
///   ),
/// );
/// ```
///
/// The content scrolls if taller than the screen and moves up with the
/// keyboard, so forms (T2, S1) work too.
class AppBottomSheet {
  const AppBottomSheet._();

  static const double radius = 24;

  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    String? title,
    bool isDismissible = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      isDismissible: isDismissible,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.screenPadding,
            0,
            AppDimensions.screenPadding,
            AppDimensions.spacingXL,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) ...[
                Text(title, style: AppTextStyles.titleM),
                const SizedBox(height: AppDimensions.spacingL),
              ],
              builder(sheetContext),
            ],
          ),
        ),
      ),
    );
  }

  /// Single-choice list (city, language): returns the picked option, or null
  /// when the sheet is dismissed. [selected] gets a check mark.
  ///
  /// ```dart
  /// final city = await AppBottomSheet.pickOne<String>(
  ///   context,
  ///   title: l10n.authDetailsCityLabel,
  ///   options: kLaunchCities,
  ///   labelOf: (c) => c,
  ///   selected: current,
  ///   icon: Icons.location_on_outlined,
  /// );
  /// ```
  static Future<T?> pickOne<T>(
    BuildContext context, {
    required String title,
    required List<T> options,
    required String Function(T option) labelOf,
    T? selected,
    IconData? icon,
  }) {
    return show<T>(
      context,
      title: title,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            AppSheetOption(
              label: labelOf(option),
              icon: icon,
              selected: option == selected,
              onTap: () => Navigator.of(sheetContext).pop(option),
            ),
        ],
      ),
    );
  }
}

/// One choice row in a sheet: label, and a check when [selected]
/// (city, language).
class AppSheetOption extends StatelessWidget {
  const AppSheetOption({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTapTarget + 4,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingS,
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: AppDimensions.iconM,
                    color: AppColors.ink600,
                  ),
                  const SizedBox(width: AppDimensions.spacingM),
                ],
                Expanded(
                  child: Text(
                    label,
                    style: selected ? AppTextStyles.label : AppTextStyles.body,
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_rounded,
                    size: AppDimensions.iconL,
                    color: AppColors.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Short feedback at the bottom of the screen ("Nouveau code envoyé",
/// errors after an action). Replaces any snackbar already shown.
///
/// ```dart
/// AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
/// ```
class AppSnackBar {
  const AppSnackBar._();

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? AppColors.primary700 : AppColors.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
          content: Text(
            message,
            style: AppTextStyles.bodyM.copyWith(color: AppColors.surface),
          ),
        ),
      );
  }
}

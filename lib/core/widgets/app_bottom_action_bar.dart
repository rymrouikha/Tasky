import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';

/// Sticky bottom bar holding the screen's main action
/// (T1b "Ouvrir le chat", T3-x "Continuer" / "Publier la tâche",
/// A1 "Continuer", T7 "Envoyer mon avis" + "Plus tard").
///
/// White, 1px top line border, soft upward shadow, padding 16 / 12 / 24.
/// Put it in `Scaffold.bottomNavigationBar`.
class AppBottomActionBar extends StatelessWidget {
  const AppBottomActionBar({super.key, required this.child, this.secondary});

  /// Usually an [AppButton] (or a `Row` of buttons).
  final Widget child;

  /// Optional widget under the main action (T7 "Plus tard" link).
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A0F172A), // ink @ 10%
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppDimensions.spacingL,
            AppDimensions.spacingM,
            AppDimensions.spacingL,
            secondary == null
                ? AppDimensions.spacingXL
                : AppDimensions.spacingS,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [child, ?secondary],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Underlined text tabs (T6 status tabs: Ouvertes · Attribuées · Terminées ·
/// Annulées). 48px high on white; the selected label is primary-700 with a
/// 3px orange indicator, the others ink-600. Scrolls horizontally when the
/// labels do not fit.
class AppTabBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Size get preferredSize => const Size.fromHeight(48);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: SizedBox(
        height: 48,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingS,
          ),
          itemCount: tabs.length,
          itemBuilder: (context, i) {
            final selected = i == selectedIndex;
            return InkWell(
              onTap: () => onChanged(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingS,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Spacer(),
                    Text(
                      tabs[i],
                      style: AppTextStyles.label.copyWith(
                        color: selected
                            ? AppColors.primary700
                            : AppColors.ink600,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      height: 3,
                      width: _textWidth(context, tabs[i]),
                      color: selected ? AppColors.primary : Colors.transparent,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  double _textWidth(BuildContext context, String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: AppTextStyles.label),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    return painter.width;
  }
}

/// Step indicator for multi-step forms (T3-1 … T3-3 "Publier une tâche"):
/// step labels in a row (current one ink-900, others ink-500) above a 4px
/// line track filled with accent cyan up to the current step.
class AppStepProgress extends StatelessWidget {
  const AppStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.onStepTap,
  });

  final List<String> steps;

  /// Zero-based index of the current step.
  final int currentStep;
  final ValueChanged<int>? onStepTap;

  @override
  Widget build(BuildContext context) {
    final progress = steps.isEmpty ? 0.0 : (currentStep + 1) / steps.length;
    return ColoredBox(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                for (var i = 0; i < steps.length; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: onStepTap == null ? null : () => onStepTap!(i),
                      child: Text(
                        steps[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: i == 0
                            ? TextAlign.start
                            : (i == steps.length - 1
                                  ? TextAlign.end
                                  : TextAlign.center),
                        style: AppTextStyles.captionM.copyWith(
                          color: i == currentStep
                              ? AppColors.ink
                              : AppColors.ink500,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingM),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: AppColors.line,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

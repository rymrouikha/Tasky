import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_button.dart';

/// Confirmation dialog (T5 "Accepter Amina ?").
///
/// White, radius 20, padding 24, title-m title, body-m ink-600 message,
/// then a secondary cancel button and a primary confirm button side by side.
///
/// Prefer [AppConfirmDialog.show], which resolves to `true` when confirmed.
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    this.onConfirm,
    this.onCancel,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;

  /// Called before the dialog closes with `true`.
  final VoidCallback? onConfirm;

  /// Called before the dialog closes with `false`.
  final VoidCallback? onCancel;

  /// Shows the dialog and returns `true` if confirmed, `false` if cancelled
  /// and `null` if dismissed by tapping outside.
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AppConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.titleM),
            const SizedBox(height: AppDimensions.spacingL),
            Text(
              message,
              style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
            ),
            const SizedBox(height: AppDimensions.spacingL),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: cancelLabel,
                    variant: AppButtonVariant.secondary,
                    onPressed: () {
                      onCancel?.call();
                      Navigator.of(context).pop(false);
                    },
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingM),
                Expanded(
                  child: AppButton(
                    label: confirmLabel,
                    onPressed: () {
                      onConfirm?.call();
                      Navigator.of(context).pop(true);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/l10n/app_localizations.dart';

const Color _danger = Color(0xFFDC2626);

/// S2: asks for confirmation, then blocks [user]. Returns true when blocked.
Future<bool> showBlockDialog(
  BuildContext context, {
  required AppUser user,
}) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => _BlockDialog(name: user.name),
  );
  if (confirmed != true || !context.mounted) return false;

  final repos = getIt<AppRepositories>();
  final me = repos.auth.currentUser;
  if (me == null) return false;

  try {
    await repos.safety.blockUser(actorId: me.id, targetId: user.id);
    if (context.mounted) {
      AppSnackBar.show(context, l10n.blockedMessage(user.name));
    }
    return true;
  } on RepositoryException {
    if (context.mounted) {
      AppSnackBar.show(
        context,
        AppLocalizations.of(context).commonErrorMessage,
        isError: true,
      );
    }
    return false;
  }
}

class _BlockDialog extends StatelessWidget {
  const _BlockDialog({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
            Text(l10n.blockTitle(name), style: AppTextStyles.titleM),
            const SizedBox(height: AppDimensions.spacingL),
            Text(
              l10n.blockMessage,
              style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
            ),
            const SizedBox(height: AppDimensions.spacingL),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.commonCancel,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingM),
                Expanded(
                  child: SizedBox(
                    height: AppDimensions.buttonHeight,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _danger,
                        foregroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusM,
                          ),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(l10n.blockConfirm),
                    ),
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

import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Full-width strip telling the user the app is offline and showing saved
/// data ("Hors ligne · données enregistrées").
///
/// Builds nothing while [isOffline] is false, so it can stay in the tree.
/// ink fill, surface label-s text, cloud-off icon, directional padding (the
/// icon sits at the start in French and Arabic alike). The strip also covers
/// the status bar area, so put it at the very top of a screen body.
class AppOfflineBanner extends StatelessWidget {
  const AppOfflineBanner({
    super.key,
    required this.isOffline,
    required this.message,
  });

  final bool isOffline;
  final String message;

  @override
  Widget build(BuildContext context) {
    if (!isOffline) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: AppColors.ink,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppDimensions.screenPadding,
              AppDimensions.spacingS,
              AppDimensions.screenPadding,
              AppDimensions.spacingS,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  size: AppDimensions.iconS,
                  color: AppColors.surface,
                ),
                const SizedBox(width: AppDimensions.spacingS),
                Expanded(
                  child: Text(
                    message,
                    style: AppTextStyles.labelS.copyWith(
                      color: AppColors.surface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

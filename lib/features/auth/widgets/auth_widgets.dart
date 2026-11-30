import 'package:flutter/material.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Big title and grey subtitle at the top of each onboarding step.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: AppTextStyles.title)),
        if (subtitle != null) ...[
          const SizedBox(height: AppDimensions.spacingS),
          Text(
            subtitle!,
            style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
          ),
        ],
      ],
    );
  }
}

/// Leaves the onboarding: clears the auth screens and lets
/// [AppStartScreen] open home for the now signed-in user.
void finishOnboarding(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const AppStartScreen()),
    (_) => false,
  );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';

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
        Semantics(
          header: true,
          child: Text(
            title,
            style: AppTextStyles.title.copyWith(
              fontSize: 26,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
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

/// Bold field label above an input ("Numéro de téléphone", "Code SMS").
class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingS),
      child: Text(text, style: AppTextStyles.label),
    );
  }
}

/// "Nouveau sur Tasky ?" + underlined link, centred near the bottom of A2
/// and A4.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.question,
    required this.linkLabel,
    required this.onTap,
  });

  final String question;
  final String linkLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          question,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
        ),
        AppTextButton(
          label: linkLabel,
          underline: true,
          color: AppColors.ink,
          onPressed: onTap,
        ),
      ],
    );
  }
}

/// Phone input formatting: digits only, no leading 0 (the +213 prefix is
/// shown), at most 9 digits, grouped 3-3-3 ("555 123 456").
class PhoneNumberFormatter extends TextInputFormatter {
  const PhoneNumberFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) digits = digits.substring(1);
    if (digits.length > 9) digits = digits.substring(0, 9);
    final grouped = groupPhoneDigits(digits);
    return TextEditingValue(
      text: grouped,
      selection: TextSelection.collapsed(offset: grouped.length),
    );
  }
}

/// "555123456" -> "555 123 456" (also works on a partial number).
String groupPhoneDigits(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && i % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

const _lri = '\u2066'; // left-to-right isolate
const _pdi = '\u2069'; // pop directional isolate

/// Normalised phone (9 digits) as "+213 555 123 456" (Figma A3), kept
/// left-to-right inside Arabic sentences.
String formatPhoneForDisplay(String normalized) =>
    '$_lri+213 ${groupPhoneDigits(normalized)}$_pdi';

/// Leaves the onboarding: clears the auth screens and lets
/// [AppStartScreen] open home for the now signed-in user.
void finishOnboarding(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const AppStartScreen()),
    (_) => false,
  );
}

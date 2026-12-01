import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Which Tasky logo to draw. Pick by the background it sits on.
enum AppLogoVariant {
  /// Bee + "tasky" in ink, orange "y", cyan bubble. For light backgrounds
  /// (A1, home headers).
  dark('logo_dark.svg', 738 / 232),

  /// Bee + "tasky" in white, orange "y", cyan bubble. For dark backgrounds.
  light('logo_light.svg', 738 / 232),

  /// Bee + "tasky" all white. For orange backgrounds (splash screen).
  white('logo_white.svg', 738 / 232),

  /// "tasky" only, white with an orange "y". For dark backgrounds.
  wordmarkLight('wordmark_light.svg', 500 / 184),

  /// "tasky" only, all white (splash screen bottom).
  wordmarkWhite('wordmark_white.svg', 500 / 184),

  /// The square app icon: white bee on an orange tile.
  icon('icon.svg', 1);

  const AppLogoVariant(this.file, this.aspectRatio);

  final String file;

  /// Width / height of the drawing.
  final double aspectRatio;

  String get assetPath => 'assets/images/branding/$file';
}

/// The Tasky logo, drawn from the SVG files in `assets/images/branding/`.
///
/// ```dart
/// const AppLogo(height: 48);                                  // A1
/// const AppLogo(variant: AppLogoVariant.white, height: 120);  // splash
/// const AppLogo(variant: AppLogoVariant.icon, height: 40);
/// ```
///
/// Give [height]; the width follows the logo's proportions. The logo is
/// announced as "Tasky" to screen readers.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.variant = AppLogoVariant.dark,
    this.height = 40,
    this.semanticLabel = 'Tasky',
  });

  final AppLogoVariant variant;
  final double height;

  /// The brand name is the same in every language, so it is not translated.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: height * variant.aspectRatio,
      child: SvgPicture.asset(variant.assetPath, semanticsLabel: semanticLabel),
    );
  }
}

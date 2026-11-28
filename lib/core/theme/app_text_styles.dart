import 'package:flutter/material.dart';

import 'package:tasky/core/theme/app_colors.dart';

class AppTextStyles {
  static const String fontFamily = 'ReadexPro';

  // Titles: 22 / 30 / SemiBold
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    height: 30 / 22,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  // Body: 16 / 24 / Regular
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  // Labels: 14 / 18 / SemiBold
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  // Additional useful styles
  static const TextStyle subtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.surface,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  // Figma "Tasky / Lifecycle" styles not covered above.
  // `title` = title-l, `body` = body-l and `label` = label-m.

  // title-m: 18 / 26 / SemiBold
  static const TextStyle titleM = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  // body-m: 14 / 22 / Regular
  static const TextStyle bodyM = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 22 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  // label-l: 16 / 20 / Bold (buttons)
  static const TextStyle labelL = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  // label-s: 12 / 16 / SemiBold (chips, nav labels, small links)
  static const TextStyle labelS = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  // caption-m: 12 / 16 / Regular (meta lines, helper text)
  static const TextStyle captionM = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    color: AppColors.ink500,
  );

  // micro: 10 / 15 / SemiBold (small badges, skill tags)
  static const TextStyle micro = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    height: 15 / 10,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
}

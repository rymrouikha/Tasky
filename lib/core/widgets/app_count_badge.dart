import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Style of an [AppCountBadge].
enum AppCountBadgeStyle {
  /// Solid orange circle, white Bold text (H1 bell "2", M1 unread "2").
  solid,

  /// Soft pill: primary-50 fill, primary-700 text (M1 header total "3").
  soft,
}

/// Numeric badge for unread / pending counts.
///
/// Use [AppCountBadge.overlay] to pin it to the top-end corner of an icon,
/// as on the H1 notification bell.
class AppCountBadge extends StatelessWidget {
  const AppCountBadge({
    super.key,
    required this.count,
    this.style = AppCountBadgeStyle.solid,
    this.size = 20,
    this.maxCount = 99,
  });

  final int count;
  final AppCountBadgeStyle style;

  /// Minimum diameter. 16 on the bell, 20 in message rows.
  final double size;

  /// Counts above this render as "99+".
  final int maxCount;

  /// Wraps [child] and pins a solid 16px badge to its top-end corner.
  /// Renders [child] alone when [count] is 0.
  static Widget overlay({Key? key, required Widget child, required int count}) {
    return Stack(
      key: key,
      clipBehavior: Clip.none,
      children: [
        child,
        if (count > 0)
          PositionedDirectional(
            top: 4,
            end: 4,
            child: AppCountBadge(count: count, size: 16),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final solid = style == AppCountBadgeStyle.solid;
    final text = count > maxCount ? '$maxCount+' : '$count';
    final fontSize = size <= 16 ? 10.0 : 12.0;

    return Container(
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      padding: EdgeInsets.symmetric(horizontal: solid ? 4 : 10),
      decoration: BoxDecoration(
        color: solid ? AppColors.primary : AppColors.primary50,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          text,
          style: AppTextStyles.labelS.copyWith(
            fontSize: fontSize,
            height: 1,
            fontWeight: FontWeight.w700,
            color: solid ? AppColors.surface : AppColors.primary700,
          ),
        ),
      ),
    );
  }
}

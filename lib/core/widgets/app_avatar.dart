import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Circular user avatar.
///
/// Shows [image] when given, otherwise [initials] on accent-50 with
/// accent-700 text (T4, M1, M2, T7, T1b). Figma sizes: 20 (task footer),
/// 32, 40 (H1 provider card), 56 (applicants, T1b, H4), 64.
///
/// [showOnline] adds the green online dot with a white ring (H1).
/// [bordered] adds the 1px line border seen around photos on H1.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.image,
    this.initials,
    this.size = 40,
    this.showOnline = false,
    this.bordered = false,
    this.semanticLabel,
  }) : assert(image != null || initials != null);

  /// Any image provider (`NetworkImage`, `AssetImage`, …).
  final ImageProvider? image;
  final String? initials;
  final double size;
  final bool showOnline;
  final bool bordered;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (image != null) {
      content = ClipOval(
        child: Image(
          image: image!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _initialsCircle(),
        ),
      );
    } else {
      content = _initialsCircle();
    }

    final dot = size * 0.25;

    return Semantics(
      label: semanticLabel,
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              padding: bordered ? const EdgeInsets.all(1) : EdgeInsets.zero,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: bordered ? Border.all(color: AppColors.line) : null,
              ),
              child: content,
            ),
            if (showOnline)
              PositionedDirectional(
                end: 0,
                bottom: 0,
                child: Container(
                  width: dot,
                  height: dot,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _initialsCircle() {
    final small = size <= 24;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        // The 20px footer avatar on H1 uses a neutral fill.
        color: small ? AppColors.line : AppColors.accent50,
        shape: BoxShape.circle,
      ),
      child: Text(
        (initials ?? '').toUpperCase(),
        style: AppTextStyles.titleM.copyWith(
          fontSize: small ? 10 : size * 0.32,
          height: 1,
          fontWeight: small ? FontWeight.w700 : FontWeight.w600,
          color: small ? AppColors.ink : AppColors.accent700,
        ),
      ),
    );
  }
}

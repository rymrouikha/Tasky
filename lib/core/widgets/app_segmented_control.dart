import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Two-or-more option switch.
///
/// - [compact] (H1/H2 "Client | Prestataire" mode toggle): pill track
///   surface-muted with 1px line border, selected segment filled ink with
///   white 12px text.
/// - default (P1 "En tant que prestataire | En tant que client"): full-width
///   rounded track, selected segment is a white card with ink text.
class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
    this.compact = false,
  });

  final List<String> segments;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = compact ? AppDimensions.radiusFull : AppDimensions.radiusM;
    final children = [
      for (var i = 0; i < segments.length; i++)
        _Segment(
          label: segments[i],
          selected: i == selectedIndex,
          compact: compact,
          radius: radius,
          onTap: () => onChanged(i),
        ),
    ];

    return Container(
      padding: EdgeInsets.all(compact ? 3 : 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(radius),
        border: compact ? Border.all(color: AppColors.line) : null,
      ),
      child: Row(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        children: compact
            ? children
            : [for (final c in children) Expanded(child: c)],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.compact,
    required this.radius,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool compact;
  final double radius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    if (compact) {
      bg = selected ? AppColors.ink : Colors.transparent;
      fg = selected ? AppColors.surface : AppColors.ink500;
    } else {
      bg = selected ? AppColors.surface : Colors.transparent;
      fg = selected ? AppColors.ink : AppColors.ink600;
    }

    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: compact
              ? const EdgeInsets.symmetric(horizontal: 10, vertical: 4)
              : const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: !compact && selected
                ? const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          alignment: compact ? null : Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.labelS.copyWith(color: fg),
          ),
        ),
      ),
    );
  }
}

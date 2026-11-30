import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_button.dart';

// The three non-content states every list needs: loading
// ([AppSkeletonList]), empty ([AppEmptyState]) and error ([AppErrorState]).
//
// Typical use in a screen:
//
// ```dart
// switch (state) {
//   Loading() => const AppSkeletonList(),
//   Failed() => AppErrorState(
//       title: l10n.commonErrorTitle,
//       retryLabel: l10n.commonRetry,
//       onRetry: cubit.load,
//     ),
//   Loaded(:final items) when items.isEmpty => AppEmptyState(
//       icon: Icons.search_off_rounded,
//       title: l10n.providersSearchEmptyTitle,
//     ),
//   Loaded(:final items) => ListView(...),
// }
// ```

/// Centred icon, title, optional message and optional action.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : assert((actionLabel == null) == (onAction == null));

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      iconBox: _IconCircle(
        icon: icon,
        background: AppColors.accent50,
        color: AppColors.accent700,
      ),
      title: title,
      message: message,
      action: actionLabel == null
          ? null
          : AppButton(
              label: actionLabel!,
              variant: AppButtonVariant.secondary,
              onPressed: onAction,
            ),
    );
  }
}

/// Error with a Retry button. Pass a friendly [title]; [message] can carry
/// the `RepositoryException` message when it is user-readable.
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.title,
    required this.retryLabel,
    required this.onRetry,
    this.message,
    this.icon = Icons.error_outline_rounded,
  });

  final String title;
  final String? message;
  final String retryLabel;
  final VoidCallback onRetry;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      iconBox: _IconCircle(
        icon: icon,
        background: AppColors.primary50,
        color: AppColors.primary700,
      ),
      title: title,
      message: message,
      action: AppButton(
        label: retryLabel,
        icon: Icons.refresh_rounded,
        variant: AppButtonVariant.secondary,
        onPressed: onRetry,
      ),
    );
  }
}

class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.iconBox,
    required this.title,
    this.message,
    this.action,
  });

  final Widget iconBox;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingXL,
          vertical: AppDimensions.spacingXXL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            iconBox,
            const SizedBox(height: AppDimensions.spacingL),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.titleM,
            ),
            if (message != null) ...[
              const SizedBox(height: AppDimensions.spacingS),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyM.copyWith(color: AppColors.ink500),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppDimensions.spacingXL),
              SizedBox(width: 220, child: action),
            ],
          ],
        ),
      ),
    );
  }
}

class _IconCircle extends StatelessWidget {
  const _IconCircle({
    required this.icon,
    required this.background,
    required this.color,
  });

  final IconData icon;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: AppDimensions.iconXL, color: color),
    );
  }
}

/// A grey placeholder block that pulses gently while data loads.
/// Compose several to mimic the shape of the real content.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppDimensions.radiusS,
    this.circle = false,
  });

  /// Null fills the available width.
  final double? width;
  final double height;
  final double radius;

  /// Draws a circle of diameter [height] (avatars).
  final bool circle;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: widget.circle ? widget.height : widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: AppColors.line,
          shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: widget.circle
              ? null
              : BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Generic loading list: [count] card-shaped skeletons (avatar + two lines).
/// Good enough for H4, T4, M1, P6; build a custom one when the real card
/// looks very different.
class AppSkeletonList extends StatelessWidget {
  const AppSkeletonList({
    super.key,
    this.count = 4,
    this.padding = const EdgeInsets.all(AppDimensions.screenPadding),
  });

  final int count;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: ListView.separated(
        padding: padding,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: count,
        separatorBuilder: (_, _) =>
            const SizedBox(height: AppDimensions.spacingM),
        itemBuilder: (_, _) => Container(
          padding: const EdgeInsets.all(AppDimensions.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            border: Border.all(color: AppColors.line),
          ),
          child: const Row(
            children: [
              AppSkeleton(height: 48, circle: true),
              SizedBox(width: AppDimensions.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeleton(width: 140, height: 14),
                    SizedBox(height: AppDimensions.spacingS),
                    AppSkeleton(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

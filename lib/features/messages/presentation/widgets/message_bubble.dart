import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// One text bubble of M2. Mine is orange on the end side, theirs is a white
/// card on the start side.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.text,
    required this.timeLabel,
    required this.isMine,
  });

  final String text;
  final String timeLabel;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final bg = isMine ? AppColors.primary : AppColors.surface;
    final fg = isMine ? AppColors.surface : AppColors.ink;
    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingM,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadiusDirectional.only(
              topStart: const Radius.circular(AppDimensions.radiusL),
              topEnd: const Radius.circular(AppDimensions.radiusL),
              bottomStart: Radius.circular(
                isMine ? AppDimensions.radiusL : AppDimensions.radiusXS,
              ),
              bottomEnd: Radius.circular(
                isMine ? AppDimensions.radiusXS : AppDimensions.radiusL,
              ),
            ),
            border: isMine ? null : Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, style: AppTextStyles.bodyM.copyWith(color: fg)),
              const SizedBox(height: 2),
              Text(
                timeLabel,
                style: AppTextStyles.micro.copyWith(
                  color: isMine
                      ? AppColors.surface.withValues(alpha: 0.8)
                      : AppColors.ink500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

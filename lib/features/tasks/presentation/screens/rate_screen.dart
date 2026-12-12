import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/tasks/logic/rate_cubit.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// T7 "Noter et donner un avis" (3 Figma states: no stars yet, stars
/// chosen, thank you). Pops with `true` once the review is sent.
///
/// [onDone] replaces the default "Voir mes tâches" (which just goes back),
/// e.g. to open the My Tasks tab.
class RateScreen extends StatelessWidget {
  const RateScreen({super.key, required this.taskId, this.onDone});

  final String taskId;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) =>
          RateCubit(repos, taskId: taskId, viewerId: repos.auth.currentUser!.id)
            ..load(),
      child: _RateView(onDone: onDone),
    );
  }
}

class _RateView extends StatelessWidget {
  const _RateView({this.onDone});

  final VoidCallback? onDone;

  String _ratingWord(AppLocalizations l10n, int stars) => switch (stars) {
    1 => l10n.rateLabel1,
    2 => l10n.rateLabel2,
    3 => l10n.rateLabel3,
    4 => l10n.rateLabel4,
    _ => l10n.rateLabel5,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<RateCubit, RateState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == RateStatus.failed) {
          AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
        }
      },
      builder: (context, state) {
        final cubit = context.read<RateCubit>();
        final sent = state.status == RateStatus.sent || state.alreadyReviewed;

        final Widget body;
        if (state.status == RateStatus.loadFailed) {
          body = AppErrorState(
            title: l10n.commonErrorTitle,
            message: l10n.commonErrorMessage,
            retryLabel: l10n.commonRetry,
            onRetry: cubit.load,
          );
        } else if (state.task == null) {
          body = const AppSkeletonList(count: 2);
        } else if (sent) {
          body = _ThankYou(state: state, ratingWord: _ratingWord);
        } else {
          body = _RateForm(state: state, ratingWord: _ratingWord);
        }

        final Widget? bottom;
        if (state.task == null) {
          bottom = null;
        } else if (sent) {
          bottom = AppBottomActionBar(
            child: AppButton(
              label: l10n.rateSeeMyTasks,
              onPressed:
                  onDone ??
                  () => Navigator.of(context).pop(!state.alreadyReviewed),
            ),
          );
        } else {
          bottom = AppBottomActionBar(
            secondary: AppTextButton(
              label: l10n.rateLater,
              onPressed: () async {
                await cubit.leaveForLater();
                if (context.mounted) Navigator.of(context).maybePop();
              },
            ),
            child: AppButton(
              label: l10n.rateSend,
              onPressed: state.canSend ? cubit.send : null,
            ),
          );
        }

        return Scaffold(
          appBar: AppAppBar(title: l10n.rateTitle, subtitle: l10n.rateSubtitle),
          body: body,
          bottomNavigationBar: bottom,
        );
      },
    );
  }
}

/// Person row, the question, the stars, the comment and the visibility rule.
class _RateForm extends StatelessWidget {
  const _RateForm({required this.state, required this.ratingWord});

  final RateState state;
  final String Function(AppLocalizations, int) ratingWord;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<RateCubit>();
    final other = state.other;
    final firstName = other == null
        ? ''
        : other.name.trim().split(RegExp(r'\s+')).first;

    return ListView(
      padding: const EdgeInsets.all(AppDimensions.screenPadding),
      children: [
        _PersonRow(user: other, taskTitle: state.task!.title),
        const SizedBox(height: 48),
        Text(
          l10n.rateQuestion(firstName),
          textAlign: TextAlign.center,
          style: AppTextStyles.title.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppDimensions.spacingL),
        Center(
          child: AppStarRating(
            rating: state.rating.toDouble(),
            size: 44,
            spacing: 6,
            onChanged: cubit.ratingChanged,
            semanticLabelBuilder: l10n.rateStarLabel,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingS),
        Text(
          state.rating == 0
              ? l10n.rateChoose
              : l10n.rateChosen(state.rating, ratingWord(l10n, state.rating)),
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
        ),
        const SizedBox(height: 48),
        AppTextField(
          label: l10n.rateCommentLabel,
          hint: l10n.rateCommentHint,
          maxLines: 4,
          maxLength: RateState.maxComment,
          showCounter: true,
          onChanged: cubit.commentChanged,
        ),
        const SizedBox(height: AppDimensions.spacingL),
        AppSafetyBanner(message: l10n.rateVisibilityRule),
      ],
    );
  }
}

/// Figma "Merci pour votre avis !".
class _ThankYou extends StatelessWidget {
  const _ThankYou({required this.state, required this.ratingWord});

  final RateState state;
  final String Function(AppLocalizations, int) ratingWord;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final firstName = state.other == null
        ? ''
        : state.other!.name.trim().split(RegExp(r'\s+')).first;
    final comment = state.comment.trim();

    return ListView(
      padding: const EdgeInsets.all(AppDimensions.screenPadding),
      children: [
        const SizedBox(height: 48),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              color: AppColors.accent50,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 48,
              color: AppColors.accent700,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spacingXL),
        Text(
          l10n.rateThanks,
          textAlign: TextAlign.center,
          style: AppTextStyles.title.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppDimensions.spacingM),
        Text(
          state.alreadyReviewed
              ? l10n.rateAlreadySent
              : l10n.rateSaved(state.rating, firstName),
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: AppColors.ink600),
        ),
        if (!state.alreadyReviewed) ...[
          const SizedBox(height: 48),
          AppCard(
            radius: AppDimensions.radiusL,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(state.task!.title, style: AppTextStyles.label),
                if (comment.isNotEmpty) ...[
                  const SizedBox(height: AppDimensions.spacingS),
                  Text(
                    comment,
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.ink600,
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: AppDimensions.spacingXS),
                  AppStarRating(rating: state.rating.toDouble()),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spacingL),
          Text(
            state.otherHasReviewed
                ? l10n.rateNowVisible
                : l10n.rateVisibleLater(firstName),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
          ),
        ],
      ],
    );
  }
}

/// Avatar, name and task title (Figma top row).
class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.user, required this.taskTitle});

  final AppUser? user;
  final String taskTitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppAvatar(initials: user?.initials ?? '?', size: 56),
        const SizedBox(width: AppDimensions.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user?.name ?? '', style: AppTextStyles.titleM),
              Text(taskTitle, style: AppTextStyles.captionM),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/logic/skills_cubit.dart';
import 'package:tasky/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// A6 "Pick your skills": the categories a new provider offers. Saved on
/// the profile; "Skip" leaves them empty (they can be added in P3).
class SkillsScreen extends StatelessWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) => SkillsCubit(repos.auth, repos.users),
      child: const _SkillsView(),
    );
  }
}

class _SkillsView extends StatelessWidget {
  const _SkillsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<SkillsCubit, SkillsState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == SkillsStatus.done) finishOnboarding(context);
        if (state.status == SkillsStatus.failed) {
          AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
        }
      },
      builder: (context, state) {
        final cubit = context.read<SkillsCubit>();
        return Scaffold(
          appBar: AppBar(backgroundColor: AppColors.background),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeader(
                  title: l10n.authSkillsTitle,
                  subtitle: l10n.authSkillsSubtitle,
                ),
                const SizedBox(height: AppDimensions.spacingXL),
                GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: AppDimensions.spacingM,
                  crossAxisSpacing: AppDimensions.spacingM,
                  childAspectRatio: 1.05,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final category in TaskCategory.values)
                      AppCategoryTile(
                        icon: category.icon,
                        label: category.label(l10n),
                        style: AppCategoryTileStyle.picker,
                        selected: state.selected.contains(category),
                        onTap: () => cubit.toggle(category),
                      ),
                  ],
                ),
              ],
            ),
          ),
          bottomNavigationBar: AppBottomActionBar(
            secondary: AppTextButton(
              label: l10n.authSkillsSkip,
              color: AppColors.ink600,
              onPressed: state.status == SkillsStatus.saving
                  ? null
                  : () => finishOnboarding(context),
            ),
            child: AppButton(
              label: l10n.authSkillsContinue,
              onPressed: state.canSave ? cubit.save : null,
            ),
          ),
        );
      },
    );
  }
}

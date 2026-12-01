import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Secondary top bar ("TopBar Secondary" in Figma): 56px, white, 1px bottom
/// border, back button, title (16 Bold) + optional subtitle (12 ink-500),
/// optional trailing actions.
///
/// Used on T1, T1b, H3, H4, H5, T3-x, T4, T7 and M2.
class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.showBack = true,
    this.leading,
    this.titleTrailing,
    this.onTitleTap,
    this.actions = const [],
    this.bottom,
  });

  final String title;
  final String? subtitle;

  /// Back button callback. Defaults to `Navigator.maybePop`.
  final VoidCallback? onBack;
  final bool showBack;

  /// Optional avatar shown after the back button (M2 chat header).
  final Widget? leading;

  /// Optional small mark after the title (verified tick on M2).
  final Widget? titleTrailing;

  /// Makes the title area tappable (M2: open P2).
  final VoidCallback? onTitleTap;

  /// Trailing 48px icon buttons (e.g. overflow menu, contact).
  final List<Widget> actions;

  /// Widget shown under the title row inside the bar (e.g. [AppTabBar]).
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(
    AppDimensions.appBarHeight + 1 + (bottom?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: SafeArea(
        bottom: false,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: AppDimensions.appBarHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingS,
                  ),
                  child: Row(
                    children: [
                      if (showBack)
                        IconButton(
                          onPressed:
                              onBack ?? () => Navigator.maybePop(context),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          iconSize: 20,
                          color: AppColors.ink,
                          tooltip: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                        )
                      else
                        const SizedBox(width: AppDimensions.spacingS),
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: AppDimensions.spacingS),
                      ],
                      Expanded(
                        child: InkWell(
                          onTap: onTitleTap,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusS,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.labelL.copyWith(
                                          height: 24 / 16,
                                        ),
                                      ),
                                    ),
                                    if (titleTrailing != null) ...[
                                      const SizedBox(width: 4),
                                      titleTrailing!,
                                    ],
                                  ],
                                ),
                                if (subtitle != null)
                                  Text(
                                    subtitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.captionM,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ...actions,
                    ],
                  ),
                ),
              ),
              ?bottom,
            ],
          ),
        ),
      ),
    );
  }
}

/// Large page heading used on tab root screens (T6 "Mes tâches",
/// M1 "Messages", P1 "Mon profil"): title-l + optional body-m subtitle and
/// an optional trailing widget (count badge, settings button).
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 12),
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.title),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppDimensions.spacingXS),
                      Text(
                        subtitle!,
                        style: AppTextStyles.bodyM.copyWith(
                          color: AppColors.ink600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppDimensions.spacingM),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_card.dart';

enum _TaskCardLayout { active, browse, owner }

/// Task summary card. Three layouts match the three places tasks are listed:
///
/// - [TaskCard.active] — H1 "Missions actives": category icon box + posted
///   time, status chip, 14px title, budget / location / deadline meta and a
///   footer row with a leading widget and a trailing action.
/// - [TaskCard.browse] — H3 "Parcourir les tâches": accent category label
///   and budget, 18px title, location · deadline line, poster and posted time.
/// - [TaskCard.owner] — T6 "Mes tâches": status chip and budget, 18px title,
///   orange applications line, caption meta line.
///
/// All text is passed in pre-formatted so it can be localized.
class TaskCard extends StatelessWidget {
  /// H1 layout.
  const TaskCard.active({
    super.key,
    required this.title,
    required IconData this.categoryIcon,
    required String this.postedAgo,
    required this.budget,
    this.statusChip,
    this.location,
    this.deadline,
    this.footerLeading,
    this.footerActionLabel,
    this.onFooterAction,
    this.onTap,
  }) : _layout = _TaskCardLayout.active,
       categoryLabel = null,
       highlight = null,
       meta = null,
       poster = null,
       badges = const [],
       locationIcon = Icons.location_on_outlined;

  /// H3 layout.
  const TaskCard.browse({
    super.key,
    required this.title,
    required IconData this.categoryIcon,
    required String this.categoryLabel,
    required this.budget,
    required String this.location,
    this.locationIcon = Icons.location_on_outlined,
    this.poster,
    this.postedAgo,
    this.badges = const [],
    this.onTap,
  }) : _layout = _TaskCardLayout.browse,
       statusChip = null,
       deadline = null,
       footerLeading = null,
       footerActionLabel = null,
       onFooterAction = null,
       highlight = null,
       meta = null;

  /// T6 layout.
  const TaskCard.owner({
    super.key,
    required this.title,
    required Widget this.statusChip,
    required this.budget,
    this.highlight,
    this.meta,
    this.onTap,
  }) : _layout = _TaskCardLayout.owner,
       categoryIcon = null,
       categoryLabel = null,
       postedAgo = null,
       location = null,
       locationIcon = Icons.location_on_outlined,
       deadline = null,
       poster = null,
       badges = const [],
       footerLeading = null,
       footerActionLabel = null,
       onFooterAction = null;

  final _TaskCardLayout _layout;

  final String title;

  /// Formatted budget, e.g. "45 000 DZD".
  final String budget;
  final IconData? categoryIcon;
  final String? categoryLabel;

  /// Usually an [AppStatusChip].
  final Widget? statusChip;

  /// "Publiée il y a 2h" (active) or "Il y a 20 min" (browse).
  final String? postedAgo;

  /// "À distance • Alger" (active) or "À distance · Dans 4 jours" (browse).
  final String? location;

  /// H3 uses a monitor icon for remote tasks and a pin for in-person ones.
  final IconData locationIcon;

  /// "15 Nov (4 jours)".
  final String? deadline;

  /// "Lina B. · Étudiant" (browse).
  final String? poster;

  /// Client badges on the H3 browse card.
  final List<Widget> badges;

  /// Orange line on T6, e.g. "2 candidatures · À distance".
  final String? highlight;

  /// Caption line on T6, e.g. "Design · Échéance le 16/11/2026".
  final String? meta;

  /// Footer start content on H1, e.g. a "3 candidatures reçues" row or an
  /// avatar + "Tasker: Yacine B." row.
  final Widget? footerLeading;

  /// Footer end action, e.g. "Consulter" or "Suivre".
  final String? footerActionLabel;
  final VoidCallback? onFooterAction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    switch (_layout) {
      case _TaskCardLayout.active:
        return _buildActive();
      case _TaskCardLayout.browse:
        return _buildBrowse();
      case _TaskCardLayout.owner:
        return _buildOwner();
    }
  }

  Widget _buildActive() {
    const metaStyle = AppTextStyles.captionM;
    Widget metaItem(IconData icon, String text, {bool strong = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: strong ? AppColors.ink : AppColors.ink500),
        const SizedBox(width: 4),
        Text(text, style: strong ? AppTextStyles.labelS : metaStyle),
      ],
    );
    const dot = Text('•', style: TextStyle(color: AppColors.lineStrong));

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                  border: Border.all(color: AppColors.line),
                ),
                child: Icon(categoryIcon, size: 16, color: AppColors.ink),
              ),
              const SizedBox(width: AppDimensions.spacingS),
              Expanded(child: Text(postedAgo!, style: metaStyle)),
              ?statusChip,
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(height: 22 / 14),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              metaItem(Icons.payments_outlined, budget, strong: true),
              if (location != null) ...[dot, metaItem(locationIcon, location!)],
              if (deadline != null) ...[
                dot,
                metaItem(Icons.calendar_today_outlined, deadline!),
              ],
            ],
          ),
          if (footerLeading != null || footerActionLabel != null) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, thickness: 1, color: AppColors.line),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(child: footerLeading ?? const SizedBox.shrink()),
                if (footerActionLabel != null)
                  InkWell(
                    onTap: onFooterAction,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          footerActionLabel!,
                          style: AppTextStyles.labelS.copyWith(
                            color: AppColors.ink600,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingS),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: AppColors.ink600,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBrowse() {
    return AppCard(
      onTap: onTap,
      radius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(categoryIcon, size: 20, color: AppColors.accent700),
              const SizedBox(width: AppDimensions.spacingS),
              Expanded(
                child: Text(
                  categoryLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.accent700,
                  ),
                ),
              ),
              Text(budget, style: AppTextStyles.label),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingS),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleM,
          ),
          const SizedBox(height: AppDimensions.spacingS),
          Row(
            children: [
              Icon(locationIcon, size: 18, color: AppColors.ink600),
              const SizedBox(width: AppDimensions.spacingS),
              Expanded(
                child: Text(
                  location!,
                  style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
                ),
              ),
            ],
          ),
          if (badges.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spacingS),
            Wrap(
              spacing: AppDimensions.spacingS,
              runSpacing: AppDimensions.spacingXS,
              children: badges,
            ),
          ],
          if (poster != null || postedAgo != null) ...[
            const SizedBox(height: AppDimensions.spacingS),
            Row(
              children: [
                Expanded(
                  child: Text(
                    poster ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.captionM.copyWith(
                      color: AppColors.accent700,
                    ),
                  ),
                ),
                if (postedAgo != null)
                  Text(
                    postedAgo!,
                    style: AppTextStyles.captionM.copyWith(
                      color: AppColors.ink600,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOwner() {
    return AppCard(
      onTap: onTap,
      radius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              statusChip!,
              const Spacer(),
              Text(budget, style: AppTextStyles.label),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingS),
          Text(title, style: AppTextStyles.titleM),
          if (highlight != null) ...[
            const SizedBox(height: AppDimensions.spacingS),
            Text(
              highlight!,
              style: AppTextStyles.bodyM.copyWith(color: AppColors.primary700),
            ),
          ],
          if (meta != null) ...[
            const SizedBox(height: AppDimensions.spacingS),
            Text(
              meta!,
              style: AppTextStyles.captionM.copyWith(color: AppColors.ink600),
            ),
          ],
        ],
      ),
    );
  }
}

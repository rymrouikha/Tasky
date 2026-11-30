import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// One tile of an [AppPortfolioGrid].
class AppPortfolioTile {
  const AppPortfolioTile({
    required this.title,
    this.subtitle,
    this.image,
    this.onTap,
    this.onRemove,
    this.removeLabel,
  });

  final String title;

  /// Second line, shown by [AppPortfolioGridStyle.cards] only.
  final String? subtitle;

  /// Null shows a neutral placeholder with an image icon (no upload yet).
  final ImageProvider? image;

  final VoidCallback? onTap;

  /// Shows a small ✕ on the corner (P3 edit mode).
  final VoidCallback? onRemove;

  /// Accessibility label of the ✕ button, e.g. "Retirer".
  final String? removeLabel;
}

/// Look of an [AppPortfolioGrid].
enum AppPortfolioGridStyle {
  /// Square thumbnails with the title below, 3 columns (P3 edit mode).
  grid,

  /// Square thumbnails only, 3 columns (Figma P2).
  thumbnails,

  /// White cards: picture on top, bold title and grey subtitle below,
  /// 2 columns (Figma P1).
  cards,
}

/// Portfolio grid, 8 dp gap (P1 cards, P2 thumbnails, P3 grid with [onAdd]
/// and `onRemove`).
///
/// Sizes itself to its content, so it can sit inside a scrolling Column.
/// The caller decides when to hide the add tile (max 6 items, feature F2).
class AppPortfolioGrid extends StatelessWidget {
  const AppPortfolioGrid({
    super.key,
    required this.items,
    this.style = AppPortfolioGridStyle.grid,
    this.onAdd,
    this.addLabel,
    this.columns,
    this.spacing = AppDimensions.spacingS,
  }) : assert(onAdd == null || addLabel != null);

  final List<AppPortfolioTile> items;
  final AppPortfolioGridStyle style;

  /// Adds a trailing "+" tile (P3).
  final VoidCallback? onAdd;
  final String? addLabel;

  /// Defaults to 2 for [AppPortfolioGridStyle.cards], 3 otherwise.
  final int? columns;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final columns =
        this.columns ?? (style == AppPortfolioGridStyle.cards ? 2 : 3);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: style == AppPortfolioGridStyle.cards
                    ? _CardTile(item: item, width: width)
                    : _Tile(
                        item: item,
                        size: width,
                        showTitle: style == AppPortfolioGridStyle.grid,
                      ),
              ),
            if (onAdd != null)
              SizedBox(
                width: width,
                child: _AddTile(label: addLabel!, size: width, onTap: onAdd!),
              ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.item,
    required this.size,
    required this.showTitle,
  });

  final AppPortfolioTile item;
  final double size;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimensions.radiusM);
    final thumb = Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.line),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox.square(
          dimension: size,
          child: item.image != null
              ? Image(
                  image: item.image!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _Placeholder(),
                )
              : const _Placeholder(),
        ),
      ),
    );

    return Semantics(
      button: item.onTap != null,
      label: item.title,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                thumb,
                if (item.onRemove != null)
                  PositionedDirectional(
                    top: 4,
                    end: 4,
                    child: _RemoveButton(
                      onTap: item.onRemove!,
                      label: item.removeLabel,
                    ),
                  ),
              ],
            ),
            if (showTitle) ...[
              const SizedBox(height: AppDimensions.spacingXS),
              ExcludeSemantics(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.captionM.copyWith(color: AppColors.ink),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Figma P1 portfolio card: picture on top, then title and subtitle.
class _CardTile extends StatelessWidget {
  const _CardTile({required this.item, required this.width});

  final AppPortfolioTile item;
  final double width;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimensions.radiusL);
    return Semantics(
      button: item.onTap != null,
      label: item.title,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: item.onTap,
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: width * 0.66,
                  child: item.image != null
                      ? Image(
                          image: item.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const _Placeholder(),
                        )
                      : const _Placeholder(),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppDimensions.spacingL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelS,
                      ),
                      if (item.subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.captionM.copyWith(
                            color: AppColors.ink600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: AppDimensions.iconL,
          color: AppColors.ink500,
        ),
      ),
    );
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onTap, this.label});

  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.ink.withValues(alpha: 0.6),
        shape: const CircleBorder(),
        child: InkResponse(
          onTap: onTap,
          radius: 16,
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(
              Icons.close_rounded,
              size: 14,
              color: AppColors.surface,
            ),
          ),
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({
    required this.label,
    required this.size,
    required this.onTap,
  });

  final String label;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          side: const BorderSide(color: AppColors.lineStrong),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: size,
            child: ExcludeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_rounded,
                    size: AppDimensions.iconL,
                    color: AppColors.ink600,
                  ),
                  const SizedBox(height: AppDimensions.spacingXS),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.captionM,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

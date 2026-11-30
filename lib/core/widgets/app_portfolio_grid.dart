import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// One tile of an [AppPortfolioGrid].
class AppPortfolioTile {
  const AppPortfolioTile({
    required this.title,
    this.image,
    this.onTap,
    this.onRemove,
    this.removeLabel,
  });

  final String title;

  /// Null shows a neutral placeholder with an image icon (no upload yet).
  final ImageProvider? image;

  final VoidCallback? onTap;

  /// Shows a small ✕ on the corner (P3 edit mode).
  final VoidCallback? onRemove;

  /// Accessibility label of the ✕ button, e.g. "Retirer".
  final String? removeLabel;
}

/// Portfolio grid: 3 columns, 8 dp gap, square thumbnails with the title
/// below (P1, P2 read-only; P3 with [onAdd] and `onRemove`).
///
/// Sizes itself to its content, so it can sit inside a scrolling Column.
/// The caller decides when to hide the add tile (max 6 items, feature F2).
class AppPortfolioGrid extends StatelessWidget {
  const AppPortfolioGrid({
    super.key,
    required this.items,
    this.onAdd,
    this.addLabel,
    this.columns = 3,
    this.spacing = AppDimensions.spacingS,
  }) : assert(onAdd == null || addLabel != null);

  final List<AppPortfolioTile> items;

  /// Adds a trailing "+" tile (P3).
  final VoidCallback? onAdd;
  final String? addLabel;

  final int columns;
  final double spacing;

  @override
  Widget build(BuildContext context) {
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
                child: _Tile(item: item, size: width),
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
  const _Tile({required this.item, required this.size});

  final AppPortfolioTile item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimensions.radiusM);
    final thumb = ClipRRect(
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

import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Set to false to go back to the full-width bar below; every screen reads
/// the clearance from [kNavClearance], so one line switches the look.
const bool useGlassNav = true;

/// Space a scrollable screen must leave at the bottom for the floating nav.
const double kNavClearance = 112;

/// Clearance for a screen that also carries a floating action button: the
/// button sits above the nav, so the list has to clear both.
const double kFabClearance = kNavClearance + 72;

class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// Bottom navigation with a pill indicator that slides between items.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.index,
    required this.onSelected,
    required this.items,
  });

  final int index;
  final ValueChanged<int> onSelected;
  final List<AppNavItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.sm,
            vertical: Space.sm,
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: items[i],
                    selected: i == index,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : AppColors.textFaint;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.md),
      child: AnimatedContainer(
        duration: Motion.normal,
        curve: Motion.curve,
        padding: const EdgeInsets.symmetric(vertical: Space.sm),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.md),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? item.activeIcon : item.icon,
              size: Sizes.iconMd,
              color: color,
            ),
            const SizedBox(height: Space.xs),
            Text(
              item.label,
              style: TypeScale.label.copyWith(
                color: color,
                fontSize: TypeScale.micro.fontSize,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating glass bar: a translucent pill over a blurred copy of the content,
/// detached from the edges, with the active item marked by a sliding accent
/// pill. Content scrolls underneath it.
class GlassBottomNav extends StatelessWidget {
  const GlassBottomNav({
    super.key,
    required this.index,
    required this.onSelected,
    required this.items,
  });

  final int index;
  final ValueChanged<int> onSelected;
  final List<AppNavItem> items;

  @override
  Widget build(BuildContext context) {
    final count = items.length;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.lg,
        Space.sm,
        Space.lg,
        Space.lg,
      ),
      child: Builder(
        builder: (context) {
          final dark = AppColors.palette.brightness == Brightness.dark;
          return DecoratedBox(
            // The shadow lives outside the clip, or it bleeds into the glass.
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Radii.pill),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: dark ? 0.22 : 0.09),
                  blurRadius: dark ? 28 : 16,
                  offset: Offset(0, dark ? 12 : 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Radii.pill),
              child: BackdropFilter(
                // Light glass blurs wider: a wider blur averages toward the
                // paper background instead of leaving grey ink blotches.
                filter: ImageFilter.blur(
                  sigmaX: dark ? 18 : 26,
                  sigmaY: dark ? 18 : 26,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: dark
                        ? AppColors.surface.withValues(alpha: 0.62)
                        : Colors.white.withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(Radii.pill),
                    border: Border.all(
                      color: dark
                          ? AppColors.borderStrong.withValues(alpha: 0.55)
                          : Colors.white.withValues(alpha: 0.95),
                    ),
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topCenter,
                      end: AlignmentDirectional.bottomCenter,
                      colors: dark
                          ? [
                              Colors.white.withValues(alpha: 0.10),
                              Colors.white.withValues(alpha: 0.02),
                            ]
                          // Light glass leans on a white veil, not the blur
                          // alone, or the blurred ink reads grey.
                          : [
                              Colors.white.withValues(alpha: 0.50),
                              Colors.white.withValues(alpha: 0.26),
                            ],
                    ),
                  ),
                  padding: const EdgeInsets.all(Space.sm),
                  child: SizedBox(
                    height: Sizes.navItem,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // The pill tracks the active item exactly: one slot per
                        // item, centred, at the icon's height. Placing it by
                        // alignment maths made it lag half a slot behind.
                        final slot = constraints.maxWidth / count;
                        final room = slot - Space.xs;
                        final width = room < Sizes.navIndicatorWidth
                            ? room
                            : Sizes.navIndicatorWidth;
                        final top =
                            (Sizes.navItem -
                                Sizes.navIndicator -
                                Space.xxs -
                                Sizes.navLabel) /
                            2;
                        return Stack(
                          children: [
                            AnimatedPositionedDirectional(
                              duration: Motion.normal,
                              curve: Motion.curve,
                              // Directional, so the pill follows the item
                              // order in Arabic as well as in English.
                              start: index * slot + (slot - width) / 2,
                              top: top,
                              width: width,
                              height: Sizes.navIndicator,
                              child: DecoratedBox(
                                key: const ValueKey('navIndicator'),
                                decoration: BoxDecoration(
                                  color: AppColors.accentSoft,
                                  borderRadius: BorderRadius.circular(
                                    Radii.pill,
                                  ),
                                  border: Border.all(
                                    color: AppColors.accent.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                for (var i = 0; i < count; i++)
                                  Expanded(
                                    child: _GlassNavButton(
                                      item: items[i],
                                      selected: i == index,
                                      onTap: () => onSelected(i),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GlassNavButton extends StatelessWidget {
  const _GlassNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : AppColors.textMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.pill),
      // Fixed heights, so the icon sits where the indicator expects it and the
      // label never pushes it off centre.
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: Sizes.navIndicator,
            child: Center(
              child: Icon(
                selected ? item.activeIcon : item.icon,
                size: Sizes.iconSm,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: Space.xxs),
          SizedBox(
            height: Sizes.navLabel,
            child: Center(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TypeScale.label.copyWith(
                  color: color,
                  fontSize: TypeScale.micro.fontSize,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// The bar at the top of every screen. Flat, with a hairline bottom border.
///
/// It sits inside the body, so the status bar inset is handled by SafeArea
/// without fighting the Scaffold's app bar height.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showBack = false,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final subtitleWidget = subtitle == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle!,
              style: TypeScale.label.copyWith(color: AppColors.textFaint),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 64,
              child: Row(
                children: [
                  if (showBack)
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back),
                      color: AppColors.textMuted,
                    )
                  else
                    const SizedBox(width: Space.lg),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TypeScale.titleLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        ?subtitleWidget,
                      ],
                    ),
                  ),
                  ...actions,
                  const SizedBox(width: Space.sm),
                ],
              ),
            ),
          ),
        ),
        ?bottom,
      ],
    );
  }
}

/// Set to false to go back to the full-width bar below; every screen reads
/// the clearance from [kNavClearance], so one line switches the look.
const bool useGlassNav = true;

/// Space a scrollable screen must leave at the bottom for the floating nav.
const double kNavClearance = 112;

/// Clearance for a screen that also carries a floating action button: the
/// button sits above the nav, so the list has to clear both.
const double kFabClearance = kNavClearance + 72;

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
              size: 22,
              color: color,
            ),
            const SizedBox(height: Space.xs),
            Text(
              item.label,
              style: TypeScale.label.copyWith(color: color, fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// The surface used for every card and panel.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.lg),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.lg),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.status(status);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: Space.xs),
          Text(
            _label(status),
            style: TypeScale.label.copyWith(color: color, fontSize: 11.5),
          ),
        ],
      ),
    );
  }

  static String _label(String status) {
    switch (status) {
      case 'inProgress':
        return 'In progress';
      case 'pendingReview':
        return 'In review';
      default:
        return status.isEmpty
            ? status
            : status[0].toUpperCase() + status.substring(1);
    }
  }
}

/// Word count against the team minimum.
class WordMeter extends StatelessWidget {
  const WordMeter({super.key, required this.count, required this.required_});

  final int count;
  final int required_;

  @override
  Widget build(BuildContext context) {
    final ratio = required_ == 0 ? 1.0 : (count / required_).clamp(0.0, 1.0);
    final done = count >= required_;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Radii.pill),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio),
            duration: Motion.normal,
            curve: Motion.curve,
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 4,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation(
                done ? AppColors.sage : AppColors.accent,
              ),
            ),
          ),
        ),
        const SizedBox(height: Space.xs),
        Text(
          '$count / $required_ words',
          style: TypeScale.label.copyWith(
            color: done ? AppColors.sage : AppColors.textFaint,
          ),
        ),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TypeScale.label.copyWith(
                color: AppColors.textFaint,
                letterSpacing: 0.8,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class AppButtons {
  const AppButtons._();

  static Widget primary(String label, VoidCallback? onPressed) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        disabledBackgroundColor: AppColors.borderStrong,
        disabledForegroundColor: AppColors.textFaint,
        textStyle: TypeScale.label.copyWith(fontSize: 14),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.xl,
          vertical: Space.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
        ),
      ),
      child: Text(label),
    );
  }

  static Widget tonal(String label, VoidCallback? onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: AppColors.surfaceRaised,
        foregroundColor: AppColors.text,
        textStyle: TypeScale.label.copyWith(fontSize: 14),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: Space.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: AppColors.border),
        ),
      ),
      child: Text(label),
    );
  }

  static Widget text(String label, VoidCallback? onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        textStyle: TypeScale.label.copyWith(fontSize: 14),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm,
        ),
      ),
      child: Text(label),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Space.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(Radii.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(icon, color: AppColors.textFaint),
            ),
            const SizedBox(height: Space.lg),
            Text(title, style: TypeScale.title),
            const SizedBox(height: Space.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TypeScale.bodySmall.copyWith(color: AppColors.textMuted),
            ),
            if (action != null) ...[const SizedBox(height: Space.lg), ?action],
          ],
        ),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.cloud_off_outlined,
      title: 'Could not load this',
      message: message,
      action: onRetry == null ? null : AppButtons.tonal('Try again', onRetry),
    );
  }
}

/// Placeholder blocks while a list loads, instead of a bare spinner.
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key, this.rows = 4});

  final int rows;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(Space.lg),
      itemCount: widget.rows,
      separatorBuilder: (_, _) => const SizedBox(height: Space.md),
      itemBuilder: (_, _) => FadeTransition(
        opacity: Tween<double>(begin: 0.35, end: 0.7).animate(_controller),
        child: Container(
          height: 84,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(Radii.lg),
            border: Border.all(color: AppColors.border),
          ),
        ),
      ),
    );
  }
}

/// Consistent text field: label above, bordered box, no floating label.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.helper,
    this.error,
    this.maxLines = 1,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.obscure = false,
    this.suffix,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final String? error;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscure;
  final Widget? suffix;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TypeScale.label.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: Space.sm),
        TextField(
          controller: controller,
          maxLines: obscure ? 1 : maxLines,
          obscureText: obscure,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          onSubmitted: onSubmitted,
          style: TypeScale.body,
          cursorColor: AppColors.accent,
          decoration: InputDecoration(
            isDense: true,
            hintText: hint,
            hintStyle: TypeScale.body.copyWith(color: AppColors.textFaint),
            filled: true,
            fillColor: AppColors.surface,
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.md,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(
                color: error == null ? AppColors.border : AppColors.clay,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(
                color: error == null ? AppColors.accent : AppColors.clay,
              ),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Text(
              error!,
              style: TypeScale.label.copyWith(color: AppColors.clay),
            ),
          )
        else if (helper != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Text(
              helper!,
              style: TypeScale.label.copyWith(color: AppColors.textFaint),
            ),
          ),
      ],
    );
  }
}

/// Rounded sheet that matches the rest of the surface.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceRaised,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.sm,
            Space.lg,
            Space.lg,
          ),
          child: builder(context),
        ),
      ),
    ),
  );
}

/// Chevron that points the right way in both LTR and RTL.
class DirectionalChevron extends StatelessWidget {
  const DirectionalChevron({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.flip(
      flipX: rtl,
      child: Icon(
        Icons.chevron_right,
        size: 20,
        color: color ?? AppColors.textFaint,
      ),
    );
  }
}

/// Select field that matches [AppField]: label above, bordered box.
class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TypeScale.label.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: Space.sm),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(Radii.md),
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.textFaint,
            size: 20,
          ),
          style: TypeScale.body,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.md,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(color: AppColors.accent),
            ),
          ),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// Switch row with a label and optional supporting text.
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: TypeScale.body)),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.onAccent,
          activeTrackColor: AppColors.accent,
          inactiveThumbColor: AppColors.textFaint,
          inactiveTrackColor: AppColors.surfaceRaised,
        ),
      ],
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
                    height: 56,
                    child: Stack(
                      children: [
                        AnimatedAlign(
                          duration: Motion.normal,
                          curve: Motion.curve,
                          alignment: Alignment(
                            count == 1 ? 0 : -1 + (2 * index) / (count - 1),
                            0,
                          ),
                          child: FractionallySizedBox(
                            widthFactor: 1 / count,
                            heightFactor: 1,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.accentSoft,
                                borderRadius: BorderRadius.circular(Radii.pill),
                                border: Border.all(
                                  color: AppColors.accent.withValues(
                                    alpha: 0.35,
                                  ),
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(selected ? item.activeIcon : item.icon, size: 20, color: color),
          const SizedBox(height: Space.xxs),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TypeScale.label.copyWith(color: color, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

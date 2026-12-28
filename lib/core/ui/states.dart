import 'package:material_ui/material_ui.dart';

import '../i18n/strings.dart';
import '../theme/tokens.dart';
import 'controls.dart';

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
              height: Sizes.navItem,
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(Radii.lg),
                border: Border.all(color: context.colors.border),
              ),
              child: Icon(icon, color: context.colors.textFaint),
            ),
            const SizedBox(height: Space.lg),
            Text(title, style: TypeScale.title),
            const SizedBox(height: Space.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TypeScale.bodySmall.copyWith(
                color: context.colors.textMuted,
              ),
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
      title: context.strings.couldNotLoad,
      message: message,
      action: onRetry == null
          ? null
          : AppButtons.tonal(context, context.strings.tryAgain, onRetry),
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
          height: Sizes.skeletonRow,
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(Radii.lg),
            border: Border.all(color: context.colors.border),
          ),
        ),
      ),
    );
  }
}

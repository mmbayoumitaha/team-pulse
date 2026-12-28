import 'package:material_ui/material_ui.dart';

import '../i18n/strings.dart';
import '../theme/tokens.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.status(status);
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
            width: Sizes.dot,
            height: Sizes.dot,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: Space.xs),
          Text(
            context.strings.status(status),
            style: TypeScale.label.copyWith(
              color: color,
              fontSize: TypeScale.micro.fontSize,
            ),
          ),
        ],
      ),
    );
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
              backgroundColor: context.colors.borderStrong,
              valueColor: AlwaysStoppedAnimation(
                done ? context.colors.approved : context.colors.accent,
              ),
            ),
          ),
        ),
        const SizedBox(height: Space.xs),
        Text(
          '$count / $required_ words',
          style: TypeScale.label.copyWith(
            color: done ? context.colors.approved : context.colors.textFaint,
          ),
        ),
      ],
    );
  }
}

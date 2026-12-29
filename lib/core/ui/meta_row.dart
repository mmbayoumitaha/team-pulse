import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'bidi_text.dart';

/// A small icon and label pair used under card titles.
class MetaRow extends StatelessWidget {
  const MetaRow({super.key, required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;

  /// Set when the row is a link. A row that carries a file or a URL looked
  /// tappable and did nothing, which is worse than not looking tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: Sizes.iconXs, color: context.colors.textFaint),
        const SizedBox(width: Space.xs),
        Flexible(
          child: BidiText(
            label,
            style: TypeScale.label.copyWith(color: context.colors.textMuted),
          ),
        ),
      ],
    );
    if (onTap == null) return row;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.sm),
      child: row,
    );
  }
}

/// A number with its caption, used in the summary rows.
class StatColumn extends StatelessWidget {
  const StatColumn({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TypeScale.titleLarge.copyWith(color: context.colors.accent),
        ),
        Text(
          label,
          style: TypeScale.label.copyWith(color: context.colors.textFaint),
        ),
      ],
    );
  }
}

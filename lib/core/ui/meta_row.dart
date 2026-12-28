import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'bidi_text.dart';

/// A small icon and label pair used under card titles.
class MetaRow extends StatelessWidget {
  const MetaRow({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: Sizes.iconXs, color: AppColors.textFaint),
        const SizedBox(width: Space.xs),
        Flexible(
          child: BidiText(
            label,
            style: TypeScale.label.copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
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
          style: TypeScale.titleLarge.copyWith(color: AppColors.accent),
        ),
        Text(
          label,
          style: TypeScale.label.copyWith(color: AppColors.textFaint),
        ),
      ],
    );
  }
}

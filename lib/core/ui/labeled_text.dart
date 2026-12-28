import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'bidi_text.dart';

/// A short label followed by user content, each laid out in its own direction.
///
/// Building the two into one string would hand the whole line to one bidi
/// paragraph, and an English sentence inside an Arabic label would move its
/// punctuation to the wrong end.
class LabeledText extends StatelessWidget {
  const LabeledText({
    super.key,
    required this.label,
    required this.text,
    this.style,
    this.maxLines,
  });

  final String label;
  final String text;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final body = style ?? TypeScale.bodySmall;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BidiText(
          '$label:',
          style: TypeScale.label.copyWith(color: AppColors.textFaint),
        ),
        const SizedBox(width: Space.xs),
        Expanded(
          child: BidiText(
            text,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: body,
          ),
        ),
      ],
    );
  }
}

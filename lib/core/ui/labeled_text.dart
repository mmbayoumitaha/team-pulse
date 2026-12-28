import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'bidi_text.dart';

/// A short label followed by user content, each laid out in its own direction.
///
/// A label and a sentence of different directions cannot share a line: the
/// sentence would wrap around the label and the reader would meet the label
/// halfway through. When the directions differ they stack; when they match
/// they stay on one line.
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
    final screen = Directionality.of(context);
    final labelStyle = TypeScale.label.copyWith(
      color: context.colors.textFaint,
    );
    final bodyStyle = style ?? TypeScale.bodySmall;
    final sameDirection =
        (directionOfContent(label) ?? screen) ==
        (directionOfContent(text) ?? screen);

    final labelText = BidiText('$label:', style: labelStyle);
    final bodyText = BidiText(
      text,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: bodyStyle,
    );

    if (!sameDirection) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          labelText,
          const SizedBox(height: Space.xxs),
          bodyText,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        labelText,
        const SizedBox(width: Space.xs),
        Expanded(child: bodyText),
      ],
    );
  }
}

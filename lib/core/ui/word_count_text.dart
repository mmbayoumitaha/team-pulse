import 'package:material_ui/material_ui.dart';

import '../i18n/strings.dart';
import '../theme/tokens.dart';
import 'bidi_text.dart';

/// "64 / 50 words" without the numbers flipping in Arabic.
///
/// A bare "a / b" of digits is reordered inside a right-to-left paragraph, so
/// the pair is its own left-to-right run, and the row takes the screen's
/// direction explicitly instead of inheriting it, so the order of the two
/// parts never depends on where the widget is used.
class WordCountText extends StatelessWidget {
  const WordCountText({
    super.key,
    required this.count,
    required this.required_,
    this.style,
  });

  final int count;
  final int required_;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final textStyle =
        style ?? TypeScale.label.copyWith(color: context.colors.textFaint);
    return Directionality(
      textDirection: Directionality.of(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count / $required_',
            style: textStyle,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(width: Space.xs),
          BidiText(s.wordsUnit, style: textStyle),
        ],
      ),
    );
  }
}

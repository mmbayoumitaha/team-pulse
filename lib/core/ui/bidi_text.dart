import 'package:material_ui/material_ui.dart';

/// The direction a piece of user content should be laid out in, taken from its
/// first strong character.
///
/// A member writes English inside an Arabic app, and an English sentence laid
/// out right to left moves its full stop to the wrong end. Returns null when
/// the text has no strong character (only digits, punctuation or spaces), and
/// the caller falls back to the screen's direction.
TextDirection? directionOfContent(String text) {
  for (final rune in text.runes) {
    if (_isRightToLeft(rune)) return TextDirection.rtl;
    if (_isLeftToRight(rune)) return TextDirection.ltr;
  }
  return null;
}

bool _isRightToLeft(int rune) =>
    (rune >= 0x0590 && rune <= 0x05FF) || // Hebrew
    (rune >= 0x0600 && rune <= 0x06FF) || // Arabic
    (rune >= 0x0700 && rune <= 0x074F) || // Syriac
    (rune >= 0x0750 && rune <= 0x077F) || // Arabic supplement
    (rune >= 0x08A0 && rune <= 0x08FF) || // Arabic extended-A
    (rune >= 0xFB50 && rune <= 0xFDFF) || // Arabic presentation forms-A
    (rune >= 0xFE70 && rune <= 0xFEFF); // Arabic presentation forms-B

bool _isLeftToRight(int rune) =>
    (rune >= 0x0041 && rune <= 0x005A) || // A-Z
    (rune >= 0x0061 && rune <= 0x007A) || // a-z
    (rune >= 0x00C0 && rune <= 0x02AF) || // Latin-1 supplement to IPA
    (rune >= 0x0370 && rune <= 0x058F) || // Greek and Cyrillic
    (rune >= 0x0900 && rune <= 0x0DFF) || // Indic
    (rune >= 0x3040 && rune <= 0x30FF) || // Japanese
    (rune >= 0x4E00 && rune <= 0x9FFF) || // Chinese
    (rune >= 0xAC00 && rune <= 0xD7AF); // Korean

/// Text whose layout direction comes from its own content, while its block
/// still sits on the side the screen aligns to.
class BidiText extends StatelessWidget {
  const BidiText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final screen = Directionality.of(context);
    final content = directionOfContent(text) ?? screen;
    final alignment =
        textAlign ??
        (content == screen
            ? TextAlign.start
            : screen == TextDirection.rtl
            ? TextAlign.right
            : TextAlign.left);
    return Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: alignment,
      textDirection: content,
    );
  }
}

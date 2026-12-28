import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/core/ui/bidi_text.dart';

void main() {
  group('directionOfContent', () {
    test('an English sentence lays out left to right', () {
      expect(
        directionOfContent('The supplier wants a purchase order.'),
        TextDirection.ltr,
      );
    });

    test('an Arabic sentence lays out right to left', () {
      expect(directionOfContent('المورد بيطلب أمر شراء.'), TextDirection.rtl);
    });

    test('a sentence that starts with English stays left to right even with '
        'Arabic later', () {
      expect(
        directionOfContent('Called the supplier أحمد علي.'),
        TextDirection.ltr,
      );
    });

    test('a sentence that starts with Arabic stays right to left', () {
      expect(directionOfContent('كلمت المورد Ahmed Ali.'), TextDirection.rtl);
    });

    test('digits and punctuation alone leave the choice to the screen', () {
      expect(directionOfContent('64 / 50'), isNull);
      expect(directionOfContent(' - '), isNull);
      expect(directionOfContent(''), isNull);
    });

    test('a link lays out left to right', () {
      expect(
        directionOfContent('https://drive.example.com/quote.pdf'),
        TextDirection.ltr,
      );
    });
  });

  group('BidiText', () {
    testWidgets('English inside an Arabic screen keeps its punctuation and '
        'stays on the right', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: BidiText('The supplier is out of stock until January.'),
        ),
      );
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.textDirection, TextDirection.ltr);
      expect(text.textAlign, TextAlign.right);
    });

    testWidgets('Arabic inside an Arabic screen follows the screen', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: BidiText('المورد مش متوفر غير في يناير.'),
        ),
      );
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.textDirection, TextDirection.rtl);
      expect(text.textAlign, TextAlign.start);
    });
  });
}

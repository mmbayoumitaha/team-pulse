import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/core/i18n/strings.dart';
import 'package:team_pulse/core/ui/bidi_text.dart';
import 'package:team_pulse/core/ui/labeled_text.dart';
import 'package:team_pulse/core/ui/word_count_text.dart';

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

  group('word count', () {
    test('Arabic keeps the count first and the minimum second', () {
      final text = const StringsAr().wordsOf(64, 50);
      expect(text.indexOf('64'), lessThan(text.indexOf('50')));
    });

    test('English reads the same way', () {
      expect(const StringsEn().wordsOf(64, 50), '64 / 50 words');
    });

    testWidgets('the digits keep their own order and the unit follows them', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            AppStringsDelegate(),
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: Align(
              alignment: Alignment.topLeft,
              child: WordCountText(count: 64, required_: 50),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final digits = tester.getRect(find.text('64 / 50'));
      final unit = tester.getRect(find.text('كلمة'));
      expect(digits.left, greaterThan(unit.right));
      final rendered = tester.widget<RichText>(
        find.descendant(
          of: find.text('64 / 50'),
          matching: find.byType(RichText),
        ),
      );
      expect(rendered.text.toPlainText(), '64 / 50');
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

    testWidgets('a Latin sentence under an Arabic label stacks instead of '
        'sharing the line', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: LabeledText(
            label: 'اتعلمت',
            text: 'The supplier wants a purchase order before the transfer.',
          ),
        ),
      );
      expect(find.byType(Column), findsOneWidget);
      expect(find.byType(Row), findsNothing);
    });

    testWidgets('matching directions stay on one line', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: LabeledText(
            label: 'Learned',
            text: 'The supplier wants a purchase order before the transfer.',
          ),
        ),
      );
      expect(find.byType(Row), findsOneWidget);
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

  test('the arabic task meta isolates the due segment', () {
    const s = StringsAr();
    final meta = s.taskMeta('أحمد علي', '', 'build', '20/12/2026');
    expect(meta.contains('\u2067'), isTrue);
    expect(meta.contains('\u2069'), isTrue);
    expect(meta.indexOf('\u2067'), lessThan(meta.indexOf('20/12/2026')));
  });
}

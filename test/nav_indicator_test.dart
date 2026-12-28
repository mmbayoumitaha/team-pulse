import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/core/theme/tokens.dart';
import 'package:team_pulse/core/ui/nav.dart';

const _items = [
  AppNavItem(
    icon: Icons.account_tree_outlined,
    activeIcon: Icons.account_tree,
    label: 'Channels',
  ),
  AppNavItem(
    icon: Icons.checklist_outlined,
    activeIcon: Icons.checklist,
    label: 'Tasks',
  ),
  AppNavItem(
    icon: Icons.person_outline,
    activeIcon: Icons.person,
    label: 'Profile',
  ),
  AppNavItem(
    icon: Icons.settings_outlined,
    activeIcon: Icons.settings,
    label: 'Settings',
  ),
];

Future<void> _pump(
  WidgetTester tester,
  int index, {
  TextDirection direction = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: GlassBottomNav(
              index: index,
              onSelected: (_) {},
              items: _items,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // The indicator used to be placed by an alignment formula that lagged half a
  // slot behind the active item, and it was the full height of the bar instead
  // of the size of the icon.
  for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
    for (var index = 0; index < _items.length; index++) {
      testWidgets(
        'the indicator sits on the active icon, item $index, ${direction.name}',
        (tester) async {
          await _pump(tester, index, direction: direction);
          final pill = tester.getRect(
            find.byKey(const ValueKey('navIndicator')),
          );
          final icon = tester.getRect(find.byIcon(_items[index].activeIcon));
          expect((pill.center.dx - icon.center.dx).abs(), lessThan(1));
          expect((pill.center.dy - icon.center.dy).abs(), lessThan(1));
          expect(pill.height, Sizes.navIndicator);
          expect(pill.width, lessThanOrEqualTo(Sizes.navIndicatorWidth));
        },
      );
    }
  }

  testWidgets('the indicator is not the full height of the bar', (
    tester,
  ) async {
    await _pump(tester, 1);
    final pill = tester.getRect(find.byKey(const ValueKey('navIndicator')));
    expect(pill.height, lessThan(Sizes.navItem));
  });
}

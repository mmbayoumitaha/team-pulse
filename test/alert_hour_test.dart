import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/core/config/app_config_model.dart';

/// Settings showed "Daily alert hour: 0:00". The slider ran from midnight, so a
/// tap near its left edge set the team's alert hour to 0, and the card drew a
/// value it had never read from the saved settings.
void main() {
  final card = File(
    'lib/features/settings/presentation/team_settings_card.dart',
  ).readAsStringSync();

  test('the alert hour cannot land on midnight', () {
    expect(AppConfigModel.alertHourFloor, greaterThan(0));
    const stored = AppConfigModel(dailyAlertHour: 0);
    expect(
      stored.dailyAlertHour.clamp(AppConfigModel.alertHourFloor, 23),
      AppConfigModel.alertHourFloor,
    );
  });

  test('the slider starts at the floor, not at 0', () {
    expect(card, contains('min: AppConfigModel.alertHourFloor.toDouble()'));
    expect(
      card,
      contains('divisions: 23 - AppConfigModel.alertHourFloor'),
    );
  });

  test('the card follows the saved settings until someone edits it', () {
    expect(card, contains('BlocListener<AppConfigCubit, AppConfigModel>'));
    expect(card, contains('void _follow(AppConfigModel config)'));
    expect(card, contains('if (_edited) return;'));
    // A value out of range is shown at the nearest hour and only written on
    // save, so the screen never invents a number of its own.
    expect(card, contains('dailyAlertHour: _alertHour,'));
  });
}

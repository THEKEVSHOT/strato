import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strato/core/settings/settings_controller.dart';
import 'package:strato/data/challenge.dart';
import 'package:strato/data/challenge_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('theme and locale survive a reload', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController();
    await settings.load();
    await settings.setThemeMode(ThemeMode.dark);
    await settings.setLocale(const Locale('es'));

    final reloaded = SettingsController();
    await reloaded.load();
    expect(reloaded.themeMode, ThemeMode.dark);
    expect(reloaded.locale, const Locale('es'));
  });

  test('catalogue parses and random never repeats the last pick', () async {
    final repository = ChallengeRepository();
    final challenges = await repository.load();
    expect(challenges.length, greaterThanOrEqualTo(2));
    expect(
      challenges.every((c) => c.title.values.containsKey('es')),
      isTrue,
      reason: 'every challenge must be translated to Spanish',
    );

    final numbers = challenges.map((c) => c.number).toList();
    expect(
      numbers.toSet().length,
      numbers.length,
      reason: 'numbers are stable and unique',
    );
    expect(
      numbers,
      orderedEquals(List.generate(challenges.length, (i) => i + 1)),
    );

    final first = await repository.random();
    for (var i = 0; i < 10; i++) {
      final next = await repository.random(excludingId: first.id);
      expect(next.id, isNot(first.id));
    }
  });

  test('durations support minutes, hours, days and none', () {
    Challenge parse(Map<String, dynamic>? duration) => Challenge.fromJson({
      'id': 'test',
      'number': 1,
      'tags': const <String>[],
      'title': {'en': 'Title'},
      'description': {'en': 'Description'},
      'duration': ?duration,
    });

    expect(
      parse({'value': 20, 'unit': 'minutes'}).duration?.unit,
      DurationUnit.minutes,
    );
    expect(
      parse({'value': 2, 'unit': 'hours'}).duration?.unit,
      DurationUnit.hours,
    );
    expect(
      parse({'value': 3, 'unit': 'days'}).duration?.unit,
      DurationUnit.days,
    );
    expect(parse(null).duration, isNull);
  });
}

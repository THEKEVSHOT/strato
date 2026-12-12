import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strato/core/settings/settings_controller.dart';
import 'package:strato/data/challenge.dart';
import 'package:strato/data/challenge_repository.dart';

const _validChallenge = {
  'id': 'test',
  'number': 1,
  'title': {'en': 'Title', 'es': 'Título'},
  'description': {'en': 'Description', 'es': 'Descripción'},
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'blocked storage does not prevent loading or applying settings',
    () async {
      const channel = MethodChannel('plugins.flutter.io/shared_preferences');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async {
        throw PlatformException(code: 'storage-blocked');
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final settings = SettingsController();
      addTearDown(settings.dispose);
      await settings.load();
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.locale, isNull);
      expect(await settings.setThemeMode(ThemeMode.dark), isFalse);
      expect(settings.themeMode, ThemeMode.dark);

      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'getAll') return <String, Object>{};
        return false;
      });
      expect(await settings.setLocale(const Locale('es')), isFalse);
      expect(settings.locale, const Locale('es'));
    },
  );

  test('theme and locale survive a reload from the backing store', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController();
    addTearDown(settings.dispose);
    await settings.load();
    expect(await settings.setThemeMode(ThemeMode.dark), isTrue);
    expect(await settings.setLocale(const Locale('es')), isTrue);

    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    final reloaded = SettingsController();
    addTearDown(reloaded.dispose);
    await reloaded.load();
    expect(reloaded.themeMode, ThemeMode.dark);
    expect(reloaded.locale, const Locale('es'));
  });

  test('a corrupt setting does not discard the other setting', () async {
    SharedPreferences.setMockInitialValues({
      'theme_mode': 3,
      'locale_code': 'es',
    });
    final settings = SettingsController();
    addTearDown(settings.dispose);
    await settings.load();
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.locale, const Locale('es'));
  });

  test(
    'bundled catalogue is valid and random never repeats the last pick',
    () async {
      final repository = ChallengeRepository();
      expect(await repository.load(), hasLength(greaterThanOrEqualTo(2)));
      final first = await repository.random();
      for (var i = 0; i < 10; i++) {
        final next = await repository.random(excludingId: first.id);
        expect(next.id, isNot(first.id));
      }
    },
  );

  test('catalogue rejects invalid content at load time', () {
    for (final catalogue in [
      [],
      [
        _validChallenge,
        {..._validChallenge, 'number': 2},
      ],
      [
        _validChallenge,
        {..._validChallenge, 'id': 'other'},
      ],
      [
        {..._validChallenge, 'title': <String, String>{}},
      ],
      [
        {
          ..._validChallenge,
          'description': {'en': 'Missing Spanish'},
        },
      ],
      [
        {
          ..._validChallenge,
          'tips': [
            {'en': 'Tip', 'es': ' '},
          ],
        },
      ],
      [
        {
          ..._validChallenge,
          'duration': {'value': 1, 'unit': 'day'},
        },
      ],
      [
        {
          ..._validChallenge,
          'duration': {'value': 0, 'unit': 'days'},
        },
      ],
    ]) {
      final raw = jsonEncode(catalogue);
      expect(
        () => ChallengeRepository.parse(raw),
        throwsFormatException,
        reason: raw,
      );
    }
  });

  test('durations support minutes, hours, days and none', () {
    Challenge parse(Map<String, dynamic>? duration) =>
        Challenge.fromJson({..._validChallenge, 'duration': ?duration});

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

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strato/app.dart';
import 'package:strato/core/settings/settings_controller.dart';
import 'package:strato/core/widgets/mobile_frame.dart';
import 'package:strato/data/challenge.dart';
import 'package:strato/data/challenge_repository.dart';
import 'package:strato/features/challenges/challenge_card.dart';

Future<SettingsController> loadedSettings() async {
  SharedPreferences.setMockInitialValues({});
  final settings = SettingsController();
  await settings.load();
  return settings;
}

class _FailingRandomRepository extends ChallengeRepository {
  @override
  Future<Challenge> random({String? excludingId}) =>
      Future.error(Exception('draw failed'));
}

void main() {
  testWidgets('app opens on a challenge and can draw another', (tester) async {
    final settings = await loadedSettings();
    addTearDown(settings.dispose);
    final repository = ChallengeRepository();
    await tester.runAsync(repository.load);
    await tester.pumpWidget(
      StratoApp(settings: settings, repository: repository),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChallengeCard), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'ANOTHER ONE'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'ANOTHER ONE'));
    await tester.pumpAndSettle();

    expect(find.byType(ChallengeCard), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'ANOTHER ONE'), findsOneWidget);
  });

  testWidgets('home keeps the draw action visible on a short phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final settings = await loadedSettings();
    addTearDown(settings.dispose);
    final repository = ChallengeRepository();
    await tester.runAsync(repository.load);
    await tester.pumpWidget(
      StratoApp(settings: settings, repository: repository),
    );
    await tester.pumpAndSettle();

    final action = find.byType(FilledButton);
    expect(action, findsOneWidget);
    expect(tester.getBottomLeft(action).dy, lessThanOrEqualTo(640 - 80));
    expect(tester.takeException(), isNull);
  });

  testWidgets('home offers Retry when the first draw fails', (tester) async {
    final settings = await loadedSettings();
    addTearDown(settings.dispose);
    final repository = _FailingRandomRepository();
    await tester.runAsync(repository.load);
    await tester.pumpWidget(
      StratoApp(settings: settings, repository: repository),
    );
    await tester.pumpAndSettle();

    expect(find.text('Failed to load challenges'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'RETRY'), findsOneWidget);
  });

  testWidgets('catalogue lists every challenge', (tester) async {
    final settings = await loadedSettings();
    addTearDown(settings.dispose);
    final repository = ChallengeRepository();
    await tester.runAsync(repository.load);
    await tester.pumpWidget(
      StratoApp(settings: settings, repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Challenges').last);
    await tester.pumpAndSettle();

    expect(find.text('ALL CHALLENGES'), findsOneWidget);
    expect(find.text('8 challenges to take to the street'), findsOneWidget);
    expect(find.textContaining('CHALLENGE #1'), findsOneWidget);
    expect(find.textContaining('1 HOUR'), findsOneWidget);
    await tester.tap(find.text('HARD LIGHT, LONG SHADOWS'));
    await tester.pumpAndSettle();
    expect(find.text('FIELD NOTES'), findsOneWidget);
  });

  testWidgets('settings switch the app to Spanish and dark mode', (
    tester,
  ) async {
    final settings = await loadedSettings();
    addTearDown(settings.dispose);
    final repository = ChallengeRepository();
    await tester.runAsync(repository.load);
    await tester.pumpWidget(
      StratoApp(settings: settings, repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final languageChoice = find.text('Spanish');
    await tester.drag(
      find.byType(ListView).hitTestable(),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(languageChoice);
    await tester.pumpAndSettle();

    expect(find.text('Ajustes'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Ajustes'))).brightness,
      Brightness.dark,
    );
    await tester.tap(find.text('Aleatorio'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'OTRO RETO'), findsOneWidget);
  });

  testWidgets('web layout stays phone-width on a wide screen', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final settings = await loadedSettings();
    addTearDown(settings.dispose);
    final repository = ChallengeRepository();
    await tester.runAsync(repository.load);
    await tester.pumpWidget(
      StratoApp(settings: settings, repository: repository, mobileFrame: true),
    );
    await tester.pumpAndSettle();

    final scaffold = find.byType(Scaffold);
    expect(tester.getSize(scaffold).width, MobileFrame.maxWidth);
    expect(tester.getTopLeft(scaffold).dx, (1200 - MobileFrame.maxWidth) / 2);
    expect(tester.getSize(scaffold).height, 900);
  });
}

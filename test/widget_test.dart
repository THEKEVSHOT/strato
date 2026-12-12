import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strato/app.dart';
import 'package:strato/core/settings/settings_controller.dart';
import 'package:strato/core/widgets/mobile_frame.dart';
import 'package:strato/data/challenge.dart';
import 'package:strato/data/challenge_repository.dart';
import 'package:strato/features/challenges/challenge_card.dart';
import 'package:strato/features/challenges/challenge_detail_screen.dart';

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

class _SequenceRepository extends ChallengeRepository {
  _SequenceRepository(this.challenges);

  final List<Challenge> challenges;
  int _next = 0;

  @override
  Future<List<Challenge>> load() async => challenges;

  @override
  Future<Challenge> random({String? excludingId}) async {
    final challenge = challenges[_next % challenges.length];
    _next++;
    return challenge;
  }
}

class _FailingSettings extends SettingsController {
  int attempts = 0;

  @override
  Future<bool> setThemeMode(ThemeMode mode) async => ++attempts > 1;
}

Challenge _challenge(String id, int number, String description) {
  return Challenge(
    id: id,
    number: number,
    title: const LocalizedText({'en': 'TITLE', 'es': 'TITULO'}),
    description: LocalizedText({'en': description, 'es': description}),
    duration: null,
    tips: const [],
  );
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

  testWidgets('outgoing card ignores taps while it fades', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final settings = await loadedSettings();
    addTearDown(settings.dispose);
    final tall = _challenge('tall', 1, List.filled(30, 'Long line.').join(' '));
    final short = _challenge('short', 2, 'Short.');
    final repository = _SequenceRepository([tall, short]);
    await tester.pumpWidget(
      StratoApp(settings: settings, repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'ANOTHER ONE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final oldCard = find.byKey(const ValueKey('tall'));
    final newCard = find.byKey(const ValueKey('short'));
    final oldBottom = tester.getBottomLeft(oldCard);
    final tap = Offset(
      oldBottom.dx + 20,
      tester.getBottomLeft(newCard).dy + 16,
    );
    expect(tap.dy, lessThan(oldBottom.dy));
    expect(tap.dy, lessThan(tester.getTopLeft(find.byType(FilledButton)).dy));
    await tester.tapAt(tap);
    await tester.pumpAndSettle();

    expect(find.byType(ChallengeDetailScreen), findsNothing);
    expect(find.widgetWithText(FilledButton, 'ANOTHER ONE'), findsOneWidget);
  });

  testWidgets('settings explain when a change cannot be saved', (tester) async {
    final settings = _FailingSettings();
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

    expect(
      find.text("Couldn't save. Your choice lasts until you close the app."),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(SnackBarAction, 'Retry'));
    await tester.pumpAndSettle();
    expect(settings.attempts, 2);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('catalogue lists every challenge', (tester) async {
    final settings = await loadedSettings();
    addTearDown(settings.dispose);
    final repository = ChallengeRepository();
    final challenges = await tester.runAsync(repository.load);
    await tester.pumpWidget(
      StratoApp(settings: settings, repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Challenges').last);
    await tester.pumpAndSettle();

    expect(find.text('ALL CHALLENGES'), findsOneWidget);
    expect(
      find.text('${challenges!.length} challenges to take to the street'),
      findsOneWidget,
    );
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

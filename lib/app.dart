import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'core/settings/settings_controller.dart';
import 'core/theme/strato_theme.dart';
import 'core/widgets/mobile_frame.dart';
import 'core/widgets/strato_wordmark.dart';
import 'data/challenge_repository.dart';
import 'features/challenges/challenge_list_screen.dart';
import 'features/home/home_screen.dart';
import 'features/settings/settings_screen.dart';
import 'l10n/app_localizations.dart';

class StratoApp extends StatelessWidget {
  const StratoApp({
    super.key,
    required this.settings,
    required this.repository,
    this.mobileFrame = kIsWeb,
  });

  final SettingsController settings;
  final ChallengeRepository repository;

  /// Web gets a phone-width frame on desktop; native platforms use the full
  /// window. Tests set this explicitly.
  final bool mobileFrame;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Strato',
          debugShowCheckedModeBanner: false,
          theme: StratoTheme.light(),
          darkTheme: StratoTheme.dark(),
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) {
            final content = child ?? const SizedBox.shrink();
            return mobileFrame ? MobileFrame(child: content) : content;
          },
          home: HomeShell(repository: repository, settings: settings),
        );
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.repository,
    required this.settings,
  });

  final ChallengeRepository repository;
  final SettingsController settings;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const StratoWordmark()),
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(repository: widget.repository),
          ChallengeListScreen(repository: widget.repository),
          SettingsScreen(controller: widget.settings),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.shuffle),
            label: l10n.navRandom,
          ),
          NavigationDestination(
            icon: const Icon(Icons.grid_view),
            label: l10n.navChallenges,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}

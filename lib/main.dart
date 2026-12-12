import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/settings/settings_controller.dart';
import 'data/challenge_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load persisted settings before the first frame so the app never flashes
  // the wrong theme or language.
  final settings = SettingsController();
  await settings.load();
  runApp(StratoApp(settings: settings, repository: ChallengeRepository()));
}

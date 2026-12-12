import 'package:material_ui/material_ui.dart';

import '../../core/settings/settings_controller.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              l10n.settingsTitle,
              style: theme.textTheme.displayLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Text(l10n.themeLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            RadioGroup<ThemeMode>(
              groupValue: controller.themeMode,
              onChanged: (mode) async {
                if (mode != null) {
                  await _save(
                    context,
                    controller.setThemeMode(mode),
                    () => controller.setThemeMode(controller.themeMode),
                  );
                }
              },
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: Text(l10n.themeSystem),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: Text(l10n.themeLight),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    title: Text(l10n.themeDark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.languageLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            // '' encodes "follow the device" (SettingsController.locale == null).
            RadioGroup<String>(
              groupValue: controller.locale?.languageCode ?? '',
              onChanged: (code) async {
                await _save(
                  context,
                  controller.setLocale(
                    code == null || code.isEmpty ? null : Locale(code),
                  ),
                  () => controller.setLocale(controller.locale),
                );
              },
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: '',
                    title: Text(l10n.languageSystem),
                  ),
                  RadioListTile<String>(
                    value: 'en',
                    title: Text(l10n.languageEnglish),
                  ),
                  RadioListTile<String>(
                    value: 'es',
                    title: Text(l10n.languageSpanish),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _save(
    BuildContext context,
    Future<bool> write,
    Future<bool> Function() retry,
  ) async {
    if (await write || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.settingsSaveError),
        action: SnackBarAction(
          label: l10n.retryButton,
          onPressed: () {
            if (context.mounted) _save(context, retry(), retry);
          },
        ),
      ),
    );
  }
}

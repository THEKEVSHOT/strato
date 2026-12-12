import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Oblique "STRATO" wordmark. Oswald ships without an italic face, so the
/// glyphs are sheared instead of relying on a synthesized font style.
class StratoWordmark extends StatelessWidget {
  const StratoWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.skewX(-0.14),
      child: Text(AppLocalizations.of(context).appTitle),
    );
  }
}

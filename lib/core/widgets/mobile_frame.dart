import 'package:material_ui/material_ui.dart';

import '../theme/strato_theme.dart';

/// Keeps the web build in a phone-width column on wide screens so the desktop
/// layout matches the Android experience.
class MobileFrame extends StatelessWidget {
  const MobileFrame({super.key, required this.child});

  /// Above 480 logical pixels the app is framed; below it fills the viewport.
  static const maxWidth = 480.0;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.stratoTokens;
    return LayoutBuilder(
      builder: (context, constraints) {
        final framed = constraints.maxWidth > maxWidth;
        final width = framed ? maxWidth : constraints.maxWidth;
        return ColoredBox(
          color: tokens.surfaceAlt,
          child: Center(
            child: SizedBox(
              width: width,
              height: constraints.maxHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: framed
                      ? Border.symmetric(
                          vertical: BorderSide(color: tokens.hairline),
                        )
                      : null,
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

# Strato

- Android is the current target; leave the iOS scaffold alone until iOS work is explicitly requested.
- `lib/main.dart` loads theme and locale before `runApp`; `lib/app.dart` applies them app-wide and keeps the random pick alive across tabs.
- Use `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`. Use the delegates exported by generated `AppLocalizations` to avoid mixing old and new Material localization classes.
- UI copy lives in `lib/l10n/app_{en,es}.arb`; regenerate with `flutter gen-l10n`, never edit the ignored generated Dart files. Challenge content lives in `assets/challenges.json`; give every title, description and tip both `en` and `es` entries.
- Each challenge has a stable explicit `number` (never derive it from list position) and an optional `duration` of `{"value": n, "unit": "minutes" | "hours" | "days"}`; omit the key for no limit. Duration plurals are ARB messages keyed by unit.
- The web build is forced into a 480 px `MobileFrame` (`lib/core/widgets/mobile_frame.dart`, enabled by `StratoApp.mobileFrame`, default `kIsWeb`) so desktop keeps the mobile layout. Native builds use full width.
- `DESIGN.md` is a web reference: use its visual tokens (including §6) via `lib/core/theme/strato_theme.dart`, not its browser-specific behavior. Strato intentionally offers a saved System/Light/Dark choice. Bundled Oswald tops out at 700, not the spec’s 800.
- Verify from the root with `flutter analyze` and `flutter test`; run `flutter test test/widget_test.dart` for the app flows. Widget tests using the real catalogue preload it via `tester.runAsync` before settling animated screens.
- When interacting with Cloudflare, use the `cf` CLI unless the project has a Wrangler configuration file.
- Web deploys target the Cloudflare **Pages** project `strato` at <https://strato-8vt.pages.dev>, never Workers. `cf pages deploy` explicitly refuses legacy Pages; the supported path is `flutter build web --release --web-content-hash && npx wrangler pages deploy build/web --project-name strato --branch master`. Pushes to `master` and `pre-release` trigger `.github/workflows/deploy-web.yml` using `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID` secrets.

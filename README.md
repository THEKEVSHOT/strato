# Strato

Strato is an Android-first Flutter app for street photography. Draw a random prompt, browse the offline catalogue, or open a challenge for field notes. The app supports English and Spanish and remembers your language and theme choices.

## Run locally

With Flutter 3.50 / Dart 3.14 and an Android device or emulator:

```sh
flutter pub get
flutter gen-l10n
flutter run -d <android-device-id>
```

Use `flutter devices` to find the ID. iOS is deferred.

## Run on the web

The web build keeps a 480 px mobile layout centered on desktop screens.

```sh
flutter run -d web-server --web-hostname localhost --web-port 8080
```

Open `http://localhost:8080`. Without Chrome installed, `web-server` is the easiest option; `flutter run -d chrome` works when Chrome is available.

## Deploy to Cloudflare Pages

Live at <https://strato-8vt.pages.dev> (Cloudflare Pages project `strato`).

```sh
flutter build web --release
npx wrangler pages deploy build/web --project-name strato --branch master
```

`cf pages deploy` refuses legacy Pages projects, so use the Wrangler command Cloudflare points to instead. This uploads to Pages, not Workers. No Wrangler config is committed.

## Checks

```sh
flutter analyze
flutter test
```

Edit `assets/challenges.json` to add challenges and `lib/l10n/*.arb` to change interface copy. See `DESIGN.md` for the light and dark visual system.

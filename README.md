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

The web build keeps a 480 px mobile layout centered on desktop screens. It is an online preview and does not promise offline use; the Android app is the offline one.

```sh
flutter run -d web-server --web-hostname localhost --web-port 8080
```

Open `http://localhost:8080`. Without Chrome installed, `web-server` is the easiest option; `flutter run -d chrome` works when Chrome is available.

## Deploy to Cloudflare Pages

Live at <https://strato-8vt.pages.dev> (Cloudflare Pages project `strato`).

```sh
flutter analyze && flutter test && flutter build web --release --web-content-hash && \
  npx wrangler pages deploy build/web --project-name strato --branch master
```

`cf pages deploy` refuses legacy Pages projects, so use the Wrangler command Cloudflare points to instead. This uploads to Pages, not Workers. No Wrangler config is committed. If you have access to multiple Cloudflare accounts, set `CLOUDFLARE_ACCOUNT_ID` to the account that owns the Pages project. Pushes to `master` and `pre-release` run `.github/workflows/deploy-web.yml` using the `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID` GitHub secrets.

## Android release signing

The application ID is `com.thekevshot.strato`. Release builds read `android/key.properties` (ignored by Git):

```properties
storeFile=/absolute/path/to/strato-upload.jks
storePassword=...
keyAlias=...
keyPassword=...
```

Without that file, a release build is unsigned instead of debug-signed. Create the keystore with `keytool`, back it up, and never commit it. Debug builds keep using the debug key.

## Checks

```sh
flutter analyze
flutter test
```

Edit `assets/challenges.json` to add challenges and `lib/l10n/*.arb` to change interface copy. See `DESIGN.md` for the light and dark visual system.

# Development

## Requirements

- Flutter 3.47 or newer
- Dart 3.13 or newer

## Run it

1. Copy `local.example.json` to `local.json`. It's gitignored, so your keys stay on your machine.
2. Get a free API key and secret at [api.podcastindex.org](https://api.podcastindex.org) and add them to `local.json`.
3. Optionally, create a Firebase project with iOS and Android apps and fill in the `FIREBASE_` values. Firebase powers remote update checks; missing configuration or initialization failures do not block startup.
4. Optionally, add the `USERORIENT_` and `TELEGRAM_` values. They power the feedback board and launch failure reports.
5. Run the app:

```bash
flutter run --dart-define-from-file=local.json
```

## Build a signed Android APK

Configure your keystore in `android/key.properties`, then build with your local
configuration (signing does not supply API keys):

```bash
flutter build apk --release --dart-define-from-file=local.json
```

Without Firebase configuration, the app skips Firebase and remote update checks.
Podcast Index credentials are still required for resolving show details,
subscribing to shows discovered through Apple, and OPML matching. Apple search
results alone do not verify that Podcast Index is configured. Font preloading
may also require network access on the first launch.

## Localization

BunPod uses Flutter `gen-l10n` and ARB resources. The app supports English and
Simplified Chinese, with a saved language setting (System / English / 简体中文).
System matching honors Chinese script: Hans and CN/SG select Simplified Chinese;
Hant and TW/HK/MO do not. Unsupported preferences fall back to English.

- Add messages to `lib/l10n/app_en.arb`, with a semantic key, a description and
  typed placeholders. Translate every key in `app_zh.arb` using ICU plurals for
  counts. Use 节目 for shows, 单集 for episodes and 订阅 for subscriptions.
- `app_zh_Hans.arb` declares the Simplified Chinese script and inherits the complete
  `zh` resource. Keep it as a locale marker; the generator requires the base `zh`.
- Run `flutter gen-l10n` and commit the generated files in `lib/l10n/generated/`.
  Do not edit generated Dart files. Widgets access strings through `context.l10n`.
- Use `LocalizedFormat` for dates, date-group headings and compact durations.
  Keep grouping IDs independent of display text and playback clocks numeric.
- Register `AppLocalization.delegates` on app roots. This includes both
  `material_ui`/`cupertino_ui` delegates and SDK delegates for third-party widgets;
  their localization types are different and are both needed.

Validate changes with `flutter analyze` and `flutter test`. Tests check message
coverage and placeholders, locale matching, saved preferences, dates, durations,
route/sheet updates, fallback error views and maintenance messages.

On Android and iOS, check both languages on a narrow screen with larger system
text, including onboarding, discovery, playback, OPML and update/error screens.
Verify Chinese glyph fallback, line wrapping, the native file picker, feedback
board, and background playback. An existing Android playback notification channel
may keep its original name; newly created channels use the app language.

Podcast titles, descriptions, authors, external legal pages and other remote/user
content remain in their original language. UserOrient uses its built-in Chinese
UI when opened in Chinese. Versionarte maintenance messages try `zh_Hans`,
`zh-CN`, `zh`, then `en`; missing/blank messages use the local translated default.
UI language does not change the podcast search region.

## Podcast Index relay

Settings → Preferences → Podcast Index relay enables the optional relay at
`https://temproxy.ryanyuan.top/`. It is off by default, saved locally, and applies
immediately to subsequent Podcast Index requests. For example:

```
https://temproxy.ryanyuan.top/https://api.podcastindex.org/api/1.0/podcasts/byitunesid
```

Query parameters and authentication headers are preserved. The relay must forward
`X-Auth-Key`, `X-Auth-Date`, and `Authorization` to Podcast Index. The API secret
is used locally to compute the signature; it is not sent as a header. Apple,
RSS, cover images, and audio URLs do not use this relay. API credentials remain
required. Already-running requests retain the route they started with.

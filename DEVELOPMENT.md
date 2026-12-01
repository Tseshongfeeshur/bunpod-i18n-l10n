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

## Background playback recovery

Transient audio errors keep the media session in `loading` while a single retry
loop reloads the current URL at the last known position. This avoids reporting
`idle`, which makes Android AudioService stop its foreground service and release
its wake lock. Reloads retry up to three times with 1/2/3-second delays and a
45-second load timeout. Continuous buffering/loading while playing also triggers
recovery after 45 seconds. Pause, audio-focus interruptions, stop, and switching
episodes cancel pending retries; they must never start old audio again.

Run `flutter test test/player/player_recovery_test.dart` for service-state and
recovery regressions. For Android device validation, play an episode with the
screen off for at least 30 minutes, interrupt and restore the network, then test
pause and episode switching during recovery. Check that media controls remain
available during retries and progress does not reset. Recovery start, attempt,
and result are recorded in Logarte without the audio URL. If a device still
stalls, capture its media service state and audio logs at the moment of failure,
before returning to the app; OEM freezing/background network restrictions need
separate diagnosis from a stream failure.

Release builds must preserve the `audio_service_*` drawable resources via
`android/app/src/main/res/raw/keep.xml`. The plugin resolves these icons by
runtime resource names; if resource shrinking removes them, Android 13+ cannot
build rewind/fast-forward custom actions. Playback state publication then fails
before the media session is activated or the foreground service is started,
although ExoPlayer may still produce audio. Check the release APK with
`aapt2 dump resources <apk>` and confirm `audio_service_fast_rewind`,
`audio_service_fast_forward`, `audio_service_play_arrow`, and
`audio_service_pause` are present. AudioService asynchronous platform errors are
also logged to Logarte and logcat as `BunPod media service error`.

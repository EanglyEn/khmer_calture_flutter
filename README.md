# Khmer Culture Explorer (Flutter)

The Flutter version of the Khmer Culture Android app (`../khmer_calture`), with the same screens,
flow and look, for Android, iOS and the web.

## Same as the Android app

- Home, Explore, Festivals, Wishlist tabs; Detail, Quiz, Map, Phrasebook and About screens.
- The same back stack: Home is always at the bottom, re-tapping a tab returns to its root.
- Tablets get a navigation rail with the list and the detail side by side.
- 5 styles (Angkor Classic, Royal Silk, Temple Stone, Modern Minimal, Liquid Glass), 4 colour
  themes, light/dark, text size, English, Khmer or Chinese.
- Wishlist, recently viewed, learned items and best quiz score are saved on the phone.
- Festival reminders 3 days before each festival (Android and iOS).
- Share an item as a picture card; open a place in the maps app; listen to recordings.

## Content comes from the Android app

The items, the English and Khmer UI strings, the Khmer icons and the logo are copied from the
Android project by a tool, so there is one place to edit them. After changing the Android content:

```
dart run tool/import_android.dart
```

This rewrites `test/fixtures/items.json`, `lib/l10n/app_en.arb`, `app_km.arb`, `app_zh.arb`,
`assets/icons/` and `assets/images/`. Don't edit those by hand.

UI strings use Flutter's standard localization (`l10n.yaml`, `flutter gen-l10n`). English and
Khmer come from the Android `strings.xml` files; Chinese comes from `tool/strings_zh.xml`, in the
same format. Flutter generates `lib/l10n/app_localizations*.dart` from the `.arb` files on every
build, or right away with `flutter gen-l10n`.

The iOS and web app icons are drawn from `assets/images/logo.svg`:

```
flutter test tool/render_app_icon_test.dart
dart run flutter_launcher_icons
```

## Run

Two environments, each in debug or release. The environment comes from `config/<env>.json`.

| Environment | API | Android app |
|---|---|---|
| `dev` | `API_BASE_URL` in `config/dev.json`, or your computer's `:8080` when empty (`10.0.2.2` on the Android emulator) | `com.eangly.khmer_calture.dev`, "Khmer Culture Dev", plain `http` allowed |
| `prod` | `API_BASE_URL` in `config/prod.json` (required) | `com.eangly.khmer_calture`, "Khmer Culture", `https` only |

Dev builds show a DEV ribbon in the corner.

Android (`--flavor` is required):

```
flutter run --flavor dev --dart-define-from-file=config/dev.json
flutter run --flavor prod --dart-define-from-file=config/prod.json --release
flutter build appbundle --flavor prod --dart-define-from-file=config/prod.json
```

iOS and web (no flavors; the config file picks the environment):

```
flutter run --dart-define-from-file=config/dev.json
flutter run -d chrome --dart-define-from-file=config/dev.json
flutter build ipa --dart-define-from-file=config/prod.json
flutter build web --dart-define-from-file=config/prod.json
```

Add `--release` for a release build of either environment. The website on GitHub Pages is built with
`config/prod.json`.

```
flutter test
```

## Code

Feature-first. Dependencies point one way: `features` → `app` / `core` / `data` / `services` /
`l10n`. Nothing in `core`, `data`, `services` or `l10n` imports from `app` or `features`.
All imports are `package:khmer_calture/...` (enforced by `always_use_package_imports`).

| Folder | What's in it |
|---|---|
| `lib/main.dart` | Start-up: providers, reminders, then `AppRoot` |
| `lib/app` | `KhmerCultureApp`, the loading/retry root, the phone/tablet shell, navigation (`AppNavigator`) |
| `lib/app/web` | The website: URL routing, top-bar shell, shared web page widgets and footer |
| `lib/core` | Theme, layout breakpoints and padding, shared widgets, links |
| `lib/data` | Models, settings enums, the saved state (`AppState`), the items API, search, festival dates |
| `lib/features/<name>` | One folder per screen: its phone screen, its web page and its own logic (quiz generator, season filter, phrases) |
| `lib/services` | Festival reminder notifications, the share picture card |
| `lib/l10n` | `.arb` UI strings for en, km and zh, the generated `S` class, and helpers for item content in each language |

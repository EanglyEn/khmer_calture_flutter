# Khmer Culture Explorer (Flutter)

The Flutter version of the Khmer Culture Android app (`../khmer_calture`), with the same screens,
flow and look, for Android, iOS and the web.

## Same as the Android app

- Home, Explore, Festivals, Wishlist tabs; Detail, Quiz, Map, Phrasebook and About screens.
- The same back stack: Home is always at the bottom, re-tapping a tab returns to its root.
- Tablets get a navigation rail with the list and the detail side by side.
- 5 styles (Angkor Classic, Royal Silk, Temple Stone, Modern Minimal, Liquid Glass), 4 colour
  themes, light/dark, text size, English or Khmer.
- Wishlist, recently viewed, learned items and best quiz score are saved on the phone.
- Festival reminders 3 days before each festival (Android and iOS).
- Share an item as a picture card; open a place in the maps app; listen to recordings.

## Content comes from the Android app

The items, the English and Khmer UI strings, the Khmer icons and the logo are copied from the
Android project by a tool, so there is one place to edit them. After changing the Android content:

```
dart run tool/import_android.dart
```

This rewrites `assets/data/items.json`, `lib/l10n/strings.dart`, `assets/icons/` and
`assets/images/`. Don't edit those by hand.

The iOS and web app icons are drawn from `assets/images/logo.svg`:

```
flutter test tool/render_app_icon_test.dart
dart run flutter_launcher_icons
```

## Run

```
flutter run
flutter test
```

## Code

| Folder | What's in it |
|---|---|
| `lib/data` | Models, the saved state (`AppState`), search, festival dates, phrases |
| `lib/l10n` | UI strings (generated) and helpers for bilingual content |
| `lib/theme` | Colour themes and styles |
| `lib/ui` | The app frame, navigation, shared components and screens |
| `lib/reminders.dart` | Festival reminder notifications |
| `lib/share_card.dart` | The picture card for sharing |

# Rahhala App

[![CI](https://github.com/Khaled-shahien/Rahhala_App/actions/workflows/ci.yml/badge.svg)](https://github.com/Khaled-shahien/Rahhala_App/actions/workflows/ci.yml)

Rahhala is a travel companion for Android and iOS, in Arabic and English. It
finds places by words, by country or by a photo, lets AI write a trip day by
day, and stays useful during the trip: the plan is on the phone, also without
internet.

## Screenshots

Taken from the running app on an Android emulator. The places, people and plans
are sample data of the local server in [`tool/mock_api.dart`](tool/mock_api.dart).

| Places | A trip | A day of the trip | The map of a day |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/01-places.png" width="200" alt="The start page with a search field, countries and places"> | <img src="docs/screenshots/02-trip.png" width="200" alt="A trip to Luxor with its dates and the packing list"> | <img src="docs/screenshots/03-day.png" width="200" alt="The stops of a day, the first one is ticked"> | <img src="docs/screenshots/04-map.png" width="200" alt="A map with three stops and the button to start guidance"> |

| Packing list | Nearby | ANIS | Arabic, dark |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/05-packing.png" width="200" alt="A packing list with three of nine things packed"> | <img src="docs/screenshots/06-nearby.png" width="200" alt="Places around the traveler on a map and in a list"> | <img src="docs/screenshots/07-anis.png" width="200" alt="A conversation with the assistant ANIS"> | <img src="docs/screenshots/08-arabic-dark.png" width="200" alt="The list of trips in Arabic with the dark theme"> |

## Features

**Places**
- Search in Arabic or English, by country, or with a photo.
- Details with things to do, hotels, restaurants and reviews. Your own review
  can be changed or deleted.
- Favourites that stay the same on every tab, with undo.
- Nearby places as a list and on a map, with directions in the maps app.

**Trips**
- An AI plan for any country (season, budget, interests) or for a governorate
  of Egypt.
- The waiting page can be left: the app tells when the plan is ready.
- Every plan is kept on the phone and can be opened without internet. With an
  account it can also be saved there.
- A start date, so that the plan shows real dates and the current day.
- Stops to tick off, a map of each day, the way between the stops, and spoken
  guidance along it.
- A packing list with ideas that fit the season and the destination.
- Another version of a plan, with a way back to the one before.
- The whole plan as text to share.

**ANIS, the travel assistant**
- Questions and answers in both languages, with lists and headings, and a way
  to send a failed message again.

**Account**
- Sign up, log in, reset the password with a code, edit the profile, delete the
  account. Guests can use places, plans and the assistant.
- Language (Arabic, English) and appearance (light, dark, same as the phone).

**For the owner**
- With an address in `APP_CONFIG_URL`, the app can ask for a newer version or
  show that the backend is being worked on (`docs/DECISIONS.md`, D-15).

## Tech stack

- Flutter 3.47.9, Dart `>=3.3.0 <4.0.0`
- `flutter_bloc` (Cubit), `get_it`, `go_router`, `dio`, `dartz`
- `flutter_secure_storage` for the session, `shared_preferences` for settings,
  files in the private storage of the app for trips
- `flutter_map` with OpenStreetMap, `geolocator`, `flutter_tts`
- `image_picker`, `cached_network_image`, `share_plus`, `lottie`
- Firebase Analytics and Crashlytics are prepared and turned off

## Architecture

The project uses a feature-first structure with shared infrastructure under `core`.

```text
lib/
  main.dart
  core/                 shared by all features
    auth/ config/ di/ errors/ localization/ logging/ network/
    routing/ startup/ theme/ update/ utils/ widgets/
  features/
    ai_recommendation/  questions, plan page, route map, guidance
    auth/               welcome, sign-in, password, the page with the tabs
    chatbot/            ANIS
    custom_trip/        trips inside Egypt
    home/               places, details, reviews, favourites
    image_search/       search with a photo
    nearby/             places around the traveler
    onboarding/
    profile/
    splash/
    trip_history/       trips on the phone and in the account
```

Most feature modules follow this shape where needed:

```text
feature/
  data/
    models/
    repositories/
    sources/
  domain/
    entities/
    repositories/
    usecases/
    cubits/
  presentation/
    pages/
    widgets/
    cubit/
```

### API integration

The app currently talks to two backend services:

- Main backend: auth, profile, home, places, favourites, AI trips, trip history, nearby places, image search, and activity routes.
- Chatbot backend: chat messages and chat context management.

Important endpoint groups are centralized in `lib/core/network/end_points.dart`.

### Where a trip lives

`TripHistoryRepository` writes every plan to `TripStore` (one file per trip, one
folder per account or for the guest) before it is shown. What the traveler adds
(start date, visited stops, packing list) stays in that file. The account gets a
trip only when the traveler saves it there. `docs/DECISIONS.md` has the reasons.

### Design

`lib/core/theme/app_theme.dart` holds the colours, type and shapes of both
themes; pages take everything from it. `lib/core/widgets` has the shared parts:
messages for empty and failed states, skeletons, sheets, form fields, pictures.

## Getting started

### Prerequisites

- Flutter 3.47 or newer
- Android Studio or Visual Studio Code with Flutter/Dart plugins
- Android SDK for Android builds
- Xcode for iOS builds on macOS

### Install dependencies

```bash
flutter pub get
```

### Run the app

The project has `production` as the default Flutter flavor:

```bash
flutter run
```

To run a specific flavor:

```bash
flutter run --flavor development --dart-define-from-file=config/development.json
flutter run --flavor staging --dart-define-from-file=config/staging.json
flutter run --flavor production --dart-define-from-file=config/production.json
```

Flavors work on Android and iOS. On iOS each flavor is an Xcode scheme with its own `Debug-`, `Profile-` and `Release-<flavor>` configurations. The bundle IDs match Android: `com.rahhala.app.dev`, `com.rahhala.app.staging` and `com.rahhala.app`.

### Useful build flags

```bash
--dart-define=DEBUG_MODE=true
--dart-define=ENABLE_LOGGING=true
--dart-define=ENABLE_ANALYTICS=true
--dart-define=ENABLE_CRASH_REPORTING=true
```

Defaults:

- `DEBUG_MODE=false`
- `ENABLE_LOGGING=true`
- `ENABLE_ANALYTICS=false`
- `ENABLE_CRASH_REPORTING=false`

### Development commands

```bash
# Analyze code
flutter analyze

# Run tests
flutter test

# Run tests with coverage
flutter test --coverage

# Format code
dart format lib test tool

# Regenerate localization files if ARB files change
flutter gen-l10n
```

## Testing

```bash
flutter test
```

411 tests run without a network. They cover the logic (validation, search,
dates, routes, guidance, storage, sessions, repositories) and the pages:

- `test/accessibility_test.dart` opens every page in both languages and themes
  and checks touch targets, labels, contrast, and 200% text on a small phone.
- `test/app_flows_test.dart` does the main tasks on the real app with a sample
  backend.
- `test/integration` checks the live endpoints. These tests are skipped unless
  they are asked for.

To use the app without the real backend, start the sample server and run the app
with the config that points to it (from an Android emulator):

```bash
dart run tool/mock_api.dart
flutter run --flavor development --dart-define-from-file=config/local.json
```

GitHub Actions runs formatting, analysis and tests, an Android release bundle
and an iOS build without code signing on every pull request to `main`.

## Releasing

```bash
# Android APK
flutter build apk --release --flavor production --dart-define-from-file=config/production.json

# Android App Bundle
flutter build appbundle --release --flavor production --dart-define-from-file=config/production.json
```

The folders for web and desktop are there, but only Android and iOS are built
and tested. Trips are kept in files, which a browser does not offer.

Release signing can be configured with a `key.properties` file. If release signing values are not present, the Android Gradle setup falls back to debug signing for local release builds.

## Project status

The app is usable as a travel discovery and planning prototype with real
backend integrations.

- App name: `Rahhala`
- Version: `1.0.0+1`
- Default flavor: `production`
- Supported languages: Arabic and English
- Supported theme modes: light and dark
- Main API base URL: `https://rahhallaweb2026.runasp.net`
- Chatbot API base URL: `https://express-js-on-vercel-ten-roan-21.vercel.app`

### Not there yet

- Offline maps: the tile server of OpenStreetMap does not allow bulk downloads.
- Bookings and payments. The costs of a plan are estimates of the AI.
- Push notifications.

## License

This repository does not include a license yet, so all rights are reserved by
its authors. Adding one needs the agreement of every contributor.

## Maintainer

Maintained by [Khaled Shahien](https://github.com/Khaled-shahien). See the
[contributors page](https://github.com/Khaled-shahien/Rahhala_App/graphs/contributors)
for everyone who worked on the app.

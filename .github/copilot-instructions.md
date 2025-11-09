## Purpose

Quick, actionable guidance for AI coding assistants working on this Flutter demo app.

## High-level architecture (why & what)
- Flutter app (Dart >= 3.x). UI lives under `lib/screens/` with reusable UI in `lib/widgets/`.
- Domain model: `lib/models/anime.dart` — canonical JSON shape (id, title, posterUrl, genres, trailerUrl, optional country/language).
- Static content loader: `lib/data/anime_repository.dart` reads `assets/data/animes.json` via `rootBundle`.
- App state: three ChangeNotifier singletons — `auth` (`lib/services/auth_service.dart`), `library` (`lib/services/library_service.dart`), and `settings` (`lib/services/settings_service.dart`). Each exposes a top-level `final` instance and provides `init()` that is awaited in `lib/main.dart` before `runApp()`.

## Critical contracts & patterns (must preserve)
- Initialization order: `await auth.init(); await library.init(); await settings.init();` in `lib/main.dart` — do not remove or reorder these awaits.
- Routing: `onGenerateRoute` in `lib/main.dart` validates `settings.arguments`. `DetailsScreen` and `PlayerScreen` expect an `Anime` instance; routes return an error page if args are missing/invalid.
- Persistence: uses `shared_preferences`. Keys are hard-coded — changing a key requires read/write migration. See explicit keys below.
- Singletons: implemented as ChangeNotifier singletons with factory + private ctor and a top-level `final` (e.g., `final auth = AuthService();`). New global services should follow this pattern and be initialized in `main()`.

## Persistence keys (explicit)
- AuthService: `users` (JSON map email->password), `current_user` (string), `reset_codes` (JSON map email->code).
- LibraryService: `lib_favorites` (StringList), `lib_downloads` (StringList), `lib_history` (JSON list of {id, ts}).

## Project-specific gotchas
- Demo auth: `AuthService` seeds an `admin` account (`admin` / short password allowed). This is test/demo behavior — do not treat as production.
- Dart 3 record types used in `LibraryService.historyWithMeta` → ensure toolchain and analysers support Dart 3.
- History size capped (200) in `LibraryService.addToHistory` — tests or UI assume this limit.
- Route argument validation is defensive — follow the same style for new routes.

## Key files to open first
- `lib/main.dart` — bootstrap, localization, routing, init sequence.
- `lib/models/anime.dart` — canonical model and JSON fields to keep in sync with `assets/data/animes.json`.
- `lib/services/auth_service.dart`, `lib/services/library_service.dart`, `lib/services/settings_service.dart` — state, persistence and public API used by UI.
- `lib/data/anime_repository.dart` + `assets/data/animes.json` — how data is loaded and shaped.

## Developer workflows & commands
- Install deps: `flutter pub get`
- Run app: `flutter run` (use `-d <device>` as needed)
- Tests: `flutter test` (widgets + unit tests in `test/`)
- Build: `flutter build apk` / `flutter build ios` (iOS requires Xcode for signing)

## When to ask a maintainer
- Any change to SharedPreferences keys or JSON shapes
- Upgrading core packages (notably `shared_preferences` or `video_player`) — QA required for persistence and playback
- Introducing remote APIs to replace `assets/data/animes.json` (needs data migration and offline considerations)

If anything is unclear or you want this shortened/translated, tell me which sections to change and I will iterate.

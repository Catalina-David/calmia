# Calmia App

Flutter app for a stress-monitoring and guided-breathing experience.

## Project Layout

`lib/main.dart`
Bootstraps Riverpod and starts the app.

`lib/app/`
App-level wiring such as theming and shared reusable widgets.

`lib/core/`
Small cross-feature utilities. Right now this mostly holds formatting helpers.

`lib/features/`
Feature-sliced code grouped by responsibility:

- `home/`: the main shell and tab navigation
- `stress_monitoring/`: domain models, scoring logic, and Riverpod state/controller
- `breathing/`: breathing phases, patterns, and constants
- `stats/`: statistics tab UI
- `settings/`: settings tab UI

Within each feature, code is generally split into:

- `domain/`: models, enums, constants, and business logic
- `presentation/`: pages, tabs, and providers/controllers used by the UI

## Main Flow

`main.dart` -> `app/app.dart` -> `features/home/presentation/pages/calmia_home_page.dart`

The global app state is exposed through `calmiaProvider`, backed by
`CalmiaController` and `CalmiaState` in
`lib/features/stress_monitoring/presentation/providers/`.

Stress scoring is handled in
`lib/features/stress_monitoring/domain/services/stress_analysis_service.dart`.

## Assets And Platforms

- `android/assets/`: image assets used by the UI
- `android/`, `ios/`, `macos/`, `linux/`, `windows/`, `web/`: Flutter platform runners
- `test/`: widget tests

## Cleanup Done

Removed a few unnecessary files left in the project:

- empty `lib/app/router.dart`
- empty `lib/core/constants/app_constants.dart`
- Finder metadata files like `.DS_Store`
# calmia

# Merge Routes

A deterministic route-planning merge puzzle for iPhone, built with Flutter.

- 36 authored, verified-solvable levels with saved progress
- Move individual tiles along clear rows or columns
- Merge equal tiles toward per-level targets from 32 to 2048, unlock gates and reach the exit
- Branching challenges from level 2; ice stopping restrictions and one-way lanes
- Tight move budgets, unlimited undo, restart and validated route hints
- Illustrated first-launch guide, replayable Help, visible ice/arrow terrain
- Responsive navy/teal UI, original route/flag icon and offline play

## Run and validate

Using Flutter 3.47.5:

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

The bundle ID remains `com.gamedevplayable.ttte`. See [release status](APP_STORE_RELEASE.md), [implementation notes](MERGE_ROUTES.md) and [store description](STORE_DESCRIPTION.md).

## Provenance

This repository began as a classic 2048 educational project. Its original MIT license and attribution are retained in [LICENSE](LICENSE), and its previous README is preserved in [docs/LEGACY_2048_README.md](docs/LEGACY_2048_README.md). Merge Routes uses a separate deterministic puzzle engine and UI entry point. The bundled DejaVu font license is in `assets/fonts/LICENSE-DejaVu.txt`. The new icon's editable source is `assets/app_icon.svg`.

# BaskeTrack Flutter — Specification

> **This file is the source of truth.** Code follows the spec. No implementation work starts without
> a task ID from §4. When the code and this file disagree, resolve it before writing more code.

- **Reference implementation (read-only):** `../BaskeTrack` — the shipped iOS app in SwiftUI. Its
  `SPEC.md` §3.1 is the behavioural baseline this port follows. Never edit anything in that repo.
- **Working rules:** `CLAUDE.md`
- **Status:** slice 001 (MVP) complete. T-001–T-005 landed, and every manual step was run on the `Pixel_API_36` emulator on 2026-12-13 (light and dark mode). The one step not covered is the swipe-to-delete Undo in dark mode; it was checked in light mode only.

---

# 1. Product

## 1.1 Purpose

The Android version of BaskeTrack, built in Flutter. A basketball player picks a shot type and a
court spot, runs a timed session marking every attempt as a hit or a miss, and reviews saved drills
later. The app builds for iOS too (Flutter does that for free), but **Android is the target**. The
iOS store app stays the native SwiftUI one.

## 1.2 Principles

| ID | Principle |
|----|-----------|
| P-1 | **Offline and local first.** No account, no backend, no network call. |
| P-2 | **The session screen is used mid-workout.** Large tap targets, shallow flow, nothing blocks the user between two shots. |
| P-3 | **Recorded data is never silently lost.** Any path that discards attempts asks first. |
| P-4 | **Minimal, justified packages.** Every pub.dev package is listed in §2.4 with a reason. Adding one means adding it to §2.4 first. |
| P-5 | **Behaviour parity with iOS.** When unsure how something should behave, the iOS app is the answer. Visuals follow Material/Android conventions where the iOS design is platform-specific. |

## 1.3 Out of scope

- Automated tests of any kind. No `test/` folder, no `integration_test/`. Verification is a clean
  `flutter analyze`, a clean build, and the manual steps in each task.
- Accounts, login, sync with the iOS app, analytics, crash reporting, ads.
- A Wear OS companion (the iOS app has an Apple Watch one; it is not ported).
- **SF Pro fonts.** They are licensed for Apple platforms only and must not be bundled. Use
  `BaiJamjuree` (copied from the iOS repo) and the platform default otherwise.

---

# 2. Domain model

## 2.1 Drill

The only persisted entity. One drill is one shooting session at one spot.

| Field | Dart type | Notes |
|-------|-----------|-------|
| `id` | `String` | UUID v4, generated at creation |
| `shotType` | `ShotType` | Persisted by its frozen `storageValue` |
| `numberOfShots` | `int` | Total attempts |
| `numberOfHits` | `int` | Makes, always `<= numberOfShots` |
| `time` | `int` | Session duration in seconds, excluding paused time |
| `shootingSpot` | `String` | Spot code, e.g. `T3` |
| `date` | `DateTime` | Creation time, stored as ISO-8601 UTC |

## 2.2 ShotType

| Case | `storageValue` (frozen) | Label | Spot codes |
|------|-------------------------|-------|------------|
| `threePoint` | `3 Point` | 3 Point | T1–T5 |
| `midRange` | `Mid Range` | Mid Range | M1–M5 |
| `paint` | `Paint` | Paint | P1–P4 |

`storageValue` uses the same strings as the iOS raw values, so a future export/import between the
two apps stays possible.

## 2.3 Invariants

| ID | Invariant |
|----|-----------|
| INV-1 | Every spot code has a matching image in `assets/images/spots/`. A missing one is a broken screen. |
| INV-2 | `storageValue` strings are frozen. Changing one orphans every stored row. |
| INV-3 | `numberOfShots == 0` is reachable (finish without tapping). Every ratio guards it and renders `0%`, never `NaN%`. |
| INV-4 | A schema change bumps the sqflite `version` and adds an `onUpgrade` step. Never edit the `CREATE TABLE` alone. |

## 2.4 Packages

| Package | Why |
|---------|-----|
| `sqflite` | Local persistence. The standard SQLite plugin for Flutter. |
| `path` | Builds the database path for `sqflite`. |
| `uuid` | Drill ids. |
| `intl` | Date formatting on history rows and the detail sheet. |

State management uses Flutter's built-in `ChangeNotifier` + `ListenableBuilder` (see AD-1). No
Provider, Riverpod, Bloc or GetX.

---

# 3. Requirements

## 3.1 Implemented baseline

FR-001 to FR-013 (slice 001, below). Two defects were found on the emulator and fixed before the slice closed: the shell's back handler called `pop()`, which skipped the session's `PopScope` and lost attempts without asking (now `maybePop()`); and `Drill.fromMap` returned UTC, so the detail sheet showed a different time than the row (it now converts to local time in that one place).

## 3.2 Slice 001, MVP — complete, see §3.1

| ID | Requirement |
|----|-------------|
| FR-001 | The app opens into a bottom navigation bar with two tabs, Drills and History, with no onboarding. |
| FR-002 | Colours come from `AppColors`, which mirrors the iOS asset catalog sets (`Backgrounds/`, `Labels/`, `Grays/`, `RedGradient`, `BlueGradient`, `SeparatorsPrimary`, `Status/`) with light and dark values. The app follows the system theme. |
| FR-003 | The Drills tab shows one card per `ShotType.values`, using the iOS shot type button images. |
| FR-004 | Choosing a shot type opens spot selection, which lists that type's spot codes, each with its spot image. Tapping a spot starts the session. (The iOS tappable court map is slice 002.) |
| FR-005 | The session screen shows an `mm:ss` timer that starts on entry, a `hits/shots` counter, a red miss tile with an X and a blue hit tile with a check, a control row (undo, pause/resume, quit), and a `Finish Drill` button. |
| FR-006 | The session keeps an ordered attempt log. Shots and hits derive from it. Undo removes the last attempt and is disabled when the log is empty. |
| FR-007 | Pause stops the timer and disables the hit/miss tiles. Resume continues from where it stopped. Persisted duration excludes paused time. |
| FR-008 | Quit with zero attempts leaves immediately. Quit with at least one attempt asks "Discard this session?" first (P-3). The Android back gesture behaves the same as Quit. Both exits return to the Drills root, never to spot selection. |
| FR-009 | `Finish Drill` persists one drill and returns to the Drills root in one step. |
| FR-010 | History lists saved drills newest first: spot, relative date (`Today, 08:30`, `Yesterday, …`, then a full date) and accuracy. |
| FR-011 | A history row can be deleted by swiping. A snackbar offers Undo, which restores the drill with its original date. |
| FR-012 | Tapping a history row opens a detail bottom sheet: accuracy, makes/attempts, spot image, date, duration (`mm:ss`), attempts and makes. |
| FR-013 | With no saved drills, History shows an empty state pointing the user to the Drills tab. |

## 3.3 Backlog, not scheduled

Slice 002 and later, in rough order: tappable court map for spot selection (iOS FR-601–603) ·
History filters and sort (iOS FR-405, FR-408) · Edit a saved drill (iOS FR-406) · Development tab
with stats, chart (`fl_chart`) and court zone map (iOS FR-301–308) · Localization en + pt-BR ·
Onboarding · Play Store release setup (signing, icon, store listing).

---

# 4. Tasks

Verification for every task: `flutter analyze` reports no issues, `flutter build apk --debug`
succeeds, and the manual steps pass on an Android emulator.

| ID | Task | Agent | Files | Manual steps |
|----|------|-------|-------|--------------|
| T-001 | Foundation. Remove the counter template and the `test/` folder. Add `AppColors` (FR-002) by reading every colorset JSON in `../BaskeTrack/Shared/Colors.xcassets/Colors/`, light and dark. Copy the shot type button images, the 14 spot images (light and dark variants) and the three `BaiJamjuree` fonts from the iOS repo into `assets/`, with clean lowercase file names. Register them in `pubspec.yaml`. App shell with a bottom `NavigationBar`: Drills and History tabs, both placeholders. | flutter-implementer | `lib/main.dart`, `lib/app/`, `lib/theme/`, `assets/`, `pubspec.yaml` | App launches into two tabs. Switching the system theme flips the background colours. |
| T-002 | Domain and persistence. `ShotType` (§2.2), `Drill` (§2.1) with `toMap`/`fromMap`, `DrillStatistics.accuracy` (INV-3), and `DrillStore` over `sqflite` exposing `all()` (newest first), `insert`, `delete`. Add the §2.4 packages. No UI. | flutter-implementer | `lib/models/`, `pubspec.yaml` | None beyond analyze and build (no UI yet). |
| T-003 | Drills tab and spot selection (FR-003, FR-004). Navigation is plain `Navigator` push. Tapping a spot pushes the session route with shot type and spot (the session screen can be a placeholder showing both). | flutter-implementer | `lib/screens/drills/`, `lib/screens/spot_selection/`, `lib/components/` | Three cards. Each opens its own spot list with the right codes and images. Tapping a spot reaches the placeholder showing that spot. |
| T-004 | Drill session (FR-005–FR-009). `DrillSessionViewModel extends ChangeNotifier` owns the log, timer, pause and finish. The view only renders and forwards taps. | flutter-implementer | `lib/screens/drill_session/`, `lib/components/` | Record hits and misses, and the counter follows. Undo is disabled at zero. Pause freezes the timer and dims the tiles. Quit with attempts asks first. Back gesture asks too. Finish returns to the Drills root. |
| T-005 | History (FR-010–FR-013). `HistoryViewModel extends ChangeNotifier` loads from `DrillStore` and handles delete and undo. | flutter-implementer | `lib/screens/history/`, `lib/components/` | Finished drills appear newest first. Swipe deletes, Undo restores with the same date. Detail sheet shows all fields. A drill finished with 0 attempts shows `0%`. Empty state when nothing is saved. |

---

# 5. Architecture decisions

| ID | Decision |
|----|----------|
| AD-1 | **MVVM with `ChangeNotifier`.** One view model per stateful screen, constructed by the screen's `State` and disposed with it. Views rebuild through `ListenableBuilder`. Same shape as the iOS `@Observable` view models. A state-management package is a deliberate later decision, not a default. |
| AD-2 | **One `DrillStore`**, the only code that touches `sqflite`. It is created once in `main()` and passed down through constructors. No singleton, no service locator. |
| AD-3 | **Derived values live in `DrillStatistics`**, never in a `build` method. |

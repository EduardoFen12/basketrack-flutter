# BaskeTrack Flutter — Working rules

Android port of BaskeTrack, in Flutter. Offline, no backend. `SPEC.md` is the source of truth. The
shipped iOS app at `../BaskeTrack` is the read-only reference implementation.

## 1. Hard rules

- **Spec first.** No code without a task ID from `SPEC.md` §4. If a request maps to no task, add the
  requirement and the task to `SPEC.md` first.
- **The main session does not implement.** It plans, delegates, reviews and commits. Every task is
  implemented by an agent from `.claude/agents/`. The main session may edit only `SPEC.md`,
  `CLAUDE.md`, `.claude/agents/*` and `.gitignore` directly.
- **Never edit `../BaskeTrack`.** Read from it, copy assets out of it, never write into it.

## 2. Orchestration

1. Pick the next task from `SPEC.md` §4.
2. Delegate to `flutter-implementer` with the task ID, the requirement text, the manual steps and the
   files it may touch.
3. `build-verifier` confirms analyze and build are clean.
4. `convention-reviewer` checks the diff against §4 below.
5. The main session commits, referencing the task ID, and moves the requirement to `SPEC.md` §3.1.

One task per agent call. Agents never run git. Never pass `model` on an `Agent` call: every agent is
pinned to `sonnet` with `effort: medium` in its frontmatter.

## 3. Build and verification

```bash
flutter analyze
flutter build apk --debug
```

Done means both are clean **and** the task's manual steps pass on an Android emulator
(`flutter emulators --launch <id>`, then `flutter run`).

**No tests.** No `test/`, no `integration_test/`, no test packages. This is deliberate.

## 4. Conventions

Structure under `lib/`: `app/` (entry widget, tab shell), `screens/<screen>/` (the screen and its
view model side by side), `components/` (reusable widgets), `models/` (`Drill`, `ShotType`,
`DrillStatistics`, `DrillStore`), `theme/` (`AppColors`, text styles).

- **MVVM (AD-1).** A `ChangeNotifier` view model owns a screen's state and behaviour. The widget
  lays out and forwards taps. It does not compute, format, or persist.
- **Persistence only through `DrillStore`** (AD-2). Nothing else imports `sqflite`.
- **Derived values from `DrillStatistics`** (AD-3). Every ratio guards `numberOfShots == 0`.
- **Colours only from `AppColors`.** No `Color(0x…)` literal outside `lib/theme/`. Every screen must
  be legible in light and dark.
- **Packages only from `SPEC.md` §2.4.** Adding one means adding it to §2.4 first.
- **Navigation** is plain `Navigator` (`push`, `popUntil((r) => r.isFirst)` to unwind). No
  `go_router` until there is a reason.
- **Reuse components** in `lib/components/` before writing a new one.
- `const` constructors wherever possible, `final` fields, no `dynamic`. Follow
  `analysis_options.yaml`.
- **Schema:** `ShotType.storageValue` strings are frozen (INV-2). A schema change bumps the database
  version with an `onUpgrade` step (INV-4).

## 5. Git

Commit messages describe the change and reference the task ID: `T-004: drill session screen`.
**No attribution footers**: no `Co-Authored-By`, no session link, no "Generated with". Only the main
session commits.

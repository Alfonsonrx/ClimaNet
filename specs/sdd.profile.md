# sdd profile — ClimaNet

Read by the `sdd` skill before anything else. Facts about this project only; the method lives in the
skill. When this file and the skill disagree, this file wins.

> DRAFT — filled from the repo (an untouched `flutter create` app). Lines marked **(confirm)** are
> defaults the owner has not approved yet.

## Identity
- **Product:** ClimaNet. The repo and Dart package are `climanet`; the app title and Android label are
  "ClimaNet" (001 FR-1); the Android id is still the placeholder `com.example.climanet`.
- **Owner:** Alfonsonrx
- **Subject:** the app
- **Language:** English (owner, 2026-11-18); UI copy in Spanish (Chile), terminal voice (001 D7, 2026-11-19); translations, if ever asked, go in `specs/NNN-name/es/`.
- **Numbering:** sequential from 001 (nothing is built, so there is no as-built baseline)
- **Exemplar:** none yet — the first spec written becomes it
- **Backlog:** `specs/backlog.md`
- **Forks:** none
- **Pre-SDD notes:** none

## Reference
- **Architecture reference:** none yet — `README.md` is the Flutter template. Until one exists, every
  plan records its architecture choices as decisions (§4) with why.
- **Header reference:** none; also in tasks.md header: no

## Areas
| Section | Area | Path |
|---|---|---|
| A | App (Flutter; builds for `android/`, `windows/` and `web/`) | `lib/`, `test/`, `web/` |

## Project rules
None yet. Add numbered rules (each with its why) when the owner states them.

## Spec extras
none

## Plan sections
none

## Tasks
- **Test command:** `flutter test <test file>`
- **Test paths:** `test/**/*_test.dart`
- **Generated files:** `pubspec.lock`, `windows/flutter/generated_plugin_registrant.*`, `windows/flutter/generated_plugins.cmake`
- **Commits:** ask (git repo since 2026-11-19, branch `main`; the original style is tagged `original-style`)
- **Made when examples:** `flutter test test/<name>_test.dart` passes; `flutter analyze` is clean; `flutter run -d windows` shows the screen with <the state>; `flutter run -d web-server` shows the screen with <the state> in a browser
- **CI gates:** none defined (no CI workflow in the repo)
- **Local gates:** `flutter analyze` (rules from `flutter_lints` via `analysis_options.yaml`), `flutter test --reporter failures-only`, `flutter build web --release --no-web-resources-cdn`, and the browser-only tests `CHROME_EXECUTABLE=/usr/bin/brave flutter test --platform chrome test/web/` (owner, 2026-11-20, 008 T01)
- **Secrets at runtime:** none
- **Live checks:** accepted for bullets no test can reach (a real browser, the live broker), recorded under spec §10 "Taken while building" (owner, 2026-11-20)

## Secrets
- **Never open:** `android/key.properties`, `**/*.jks`, `**/*.keystore`
- **Settings learned from:** none yet (no `.env.example`; the app reads no settings)

## As-built
- **Read list:** `lib/` fully, `pubspec.yaml`
- **Build-order chain:** n/a until the app has layers
- **Notes:** `lib/main.dart` and `test/widget_test.dart` are the untouched Flutter counter demo, so there is nothing to document as-built. The first spec may replace both.

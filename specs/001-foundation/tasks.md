# 001 — Foundation · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`. **Agent** says who builds it: `haiku`
(Haiku 5.5 subagent: mechanical, fully specified), `sonnet` (Sonnet 5.5 subagent: one
self-contained unit with tests), `main` (the main session: cross-cutting wiring, live broker work,
judgement against the design). Every subagent prompt gets: this task's text, the FR bullets it cites,
the matching rows of `plan.md` §2 and §5, and the artboard source when it builds UI. Tests come first,
written from `plan.md` §5 and named `001 FR-n.x …`.

Standing warning: `flutter` is not on this shell's PATH; it is installed through fvm, so run
`~/fvm/versions/stable/bin/flutter` (or `fvm flutter`) wherever a *Made when* says `flutter`.

## A. App (`lib/`, `test/`)

- [x] **T01 — Project setup** · FR-1.a, FR-1.b · agent: haiku
  `lib/main.dart`: replace the counter demo with `ClimaApp` (`MaterialApp(title: 'ClimaNet')`, empty `Scaffold`); delete `test/widget_test.dart`; `AndroidManifest.xml`: `android:label="ClimaNet"` and `<uses-permission android:name="android.permission.INTERNET"/>`.
  *Made when:* `flutter analyze` is clean and `grep -c 'ClimaNet\|INTERNET' android/app/src/main/AndroidManifest.xml` prints 2.
- [x] **T02 — Bundle fonts** · FR-1.c · agent: haiku
  Download static TTFs (Inter 400/500/600/700, Space Grotesk 500/600/700, JetBrains Mono 500) from Google Fonts (the `css2` API without a browser user agent returns static TTF URLs) into `assets/fonts/` with `OFL.txt`; add the `fonts:` block to `pubspec.yaml`, one weight entry per file.
  *Made when:* `ls assets/fonts/*.ttf | wc -l` prints 8 and `flutter pub get` succeeds.
- [x] **T03 — Theme tokens** · FR-1.c · after T02 · agent: haiku
  `lib/theme.dart`: class `C` with every colour of plan §2, `grotesk/inter/mono` style helpers, `appTheme()` (scaffold `C.bg`, Inter default; NavigationBar white, 78 high, indicator `C.okSoft`, labels 11/700 `C.primary` selected and 11/500 `C.muted` otherwise; Slider active `C.action`). Hook `appTheme()` into `ClimaApp`.
  *Made when:* `flutter analyze` is clean and `grep -c "0xFF" lib/theme.dart` is at least 30.
- [x] **T04 — Format helpers** · FR-4.a, FR-4.b, FR-4.c, FR-4.d, FR-4.e · agent: haiku
  `lib/format.dart` per plan §1; `test/format_test.dart` with the FR-4 rows of plan §5.
  *Made when:* `flutter test test/format_test.dart` passes.
- [x] **T05 — Shared widgets** · FR-3.c, FR-5.a, FR-5.b, FR-5.c · after T03 · agent: sonnet
  `lib/widgets.dart`: `AppCard`, `PillSegmented<T>`, `StatusPill`, `IconTile`, `GateIcon` per plan §1 table; `test/widgets_test.dart` with the FR-5 rows and the tap-target guideline.
  *Made when:* `flutter test test/widgets_test.dart` passes.
- [x] **T06 — Shell and navigation** · FR-1.a, FR-1.b, FR-1.c, FR-2.a, FR-2.b, FR-2.c, FR-2.d, FR-3.a, FR-3.b, FR-3.c · after T05 · agent: haiku
  `lib/main.dart`: `Shell` per plan §1 pseudocode with four placeholder screens (title text + `SingleChildScrollView`), icons per plan §3. `test/shell_test.dart` with the FR-1, FR-2 and FR-3 rows.
  *Made when:* `flutter test test/shell_test.dart` passes.

— checkpoint: `flutter run -d windows` opens "ClimaNet" with four placeholder tabs in the design's colours and fonts; 002–005 can start —

### Tech / ASCII restyle (spec D5, revised 2026-11-19)

- [x] **T09 — Font set: JetBrains Mono only** · FR-1.d · agent: haiku
  Download JetBrains Mono Regular 400 and Bold 700 static TTFs (same source as T02) next to the Medium file; delete the Inter and Space Grotesk TTFs and their OFL notices; `pubspec.yaml` `fonts:` block declares only `JetBrainsMono` (400/500/700); `appTheme()` default family `JetBrainsMono`. Retarget the font test in `test/shell_test.dart` from FR-1.c to FR-1.d per plan §5.
  *Made when:* `flutter test test/shell_test.dart` passes, `ls assets/fonts/*.ttf | wc -l` prints 3, and `python3 -c "from fontTools.ttLib import TTFont; m=TTFont('assets/fonts/JetBrainsMono-Regular.ttf').getBestCmap(); print([c for c in '─│┌┐└┘├┤┬┴╞╡╥╧╩╫╬═║▁▂▃▄▅▆▇█░■●◌¦←→Δ·' if ord(c) not in m])"` prints `[]`.
- [x] **T10 — Tech tokens and formats** · FR-4.f, FR-4.g · after T09 · agent: haiku
  `lib/theme.dart`: replace class `C` with the 13 colours of plan §2, replace `grotesk/inter/mono` with one `mono(size, {weight, color = C.text, letterSpacing})`, `appTheme()` dark (`scaffoldBackgroundColor: C.bg`, `brightness: dark`, `JetBrainsMono`). `lib/format.dart`: `dash = '--'`, `clockDash = '--:--:--'`, weekdays `lu…do`. Update `test/format_test.dart` per plan §5 (FR-4.f, FR-4.g replace FR-4.d, FR-4.e). Callers in `lib/` that used the old tokens compile against the new ones (map them to the nearest token; T11/T12 and 002 T11 restyle properly).
  *Made when:* `flutter test test/format_test.dart` passes and `flutter analyze` is clean.
- [x] **T11 — Shared widgets, Tech look** · FR-3.c, FR-5.a, FR-5.b, FR-5.c, FR-6.a, FR-6.b · after T10 · agent: sonnet
  `lib/widgets.dart`: `TermBox`, `Segmented<T>` (with T08's keyboard focus), `TermButton`, `Blink`, `TitleBlock`, `TermNav` per plan §1; remove `AppCard`, `PillSegmented`, `StatusPill`, `IconTile`, `GateIcon` once nothing uses them. `test/widgets_test.dart` with the FR-3.c, FR-5 and FR-6 rows.
  *Made when:* `flutter test test/widgets_test.dart` passes.
- [x] **T12 — Shell: Tech bottom bar and top slot** · FR-2.b, FR-2.c, FR-2.d, FR-2.e, FR-3.a, FR-3.b, FR-3.c · after T11 · agent: haiku
  `lib/main.dart`: `Shell` per plan §1 pseudocode (`top` slot, `TermNav`), placeholders as `TitleBlock`s per plan §3. Retarget `test/shell_test.dart` FR-2.a cases to FR-2.e.
  *Made when:* `flutter test test/shell_test.dart` passes.

— checkpoint: the app opens in the Tech look with four placeholder tabs and a working bottom bar (Android emulator or Windows) —

## C. What could change

- [ ] ~~**T07 — Navigation indicator size** · FR-2.a~~ Superseded by T12 (custom `TermNav`, plan D8).
  ~~M3 `NavigationBar` draws a 64×32 indicator; the design has 56×30 (plan D1). If the owner wants it exact, replace the bar with a 4-button `Row`.~~
- [x] **T08 — Keyboard focus for segmented options** · FR-5.c · source: round 1 review · built inside T11
  `PillSegmented` segments use `GestureDetector`, so on Windows they can't be reached with Tab or activated with Enter/Space. Switch each segment to a focusable control (e.g. `InkWell` or `FocusableActionDetector`) keeping the 44 px hit area and the single semantics node.
  *Made when:* a widget test sends Tab then Space to a `PillSegmented` and `onChanged` fires with the focused option.

- [x] **T13 — Hide the blinking cursor from screen readers** · FR-6.a · source: round 2 review
  `TitleBlock` reads as "PANEL_EN_VIVO" then "_": the cursor is decoration (spec §5 Accessibility). Wrap the `Blink` cursor in `ExcludeSemantics`.
  *Made when:* a widget test with `ensureSemantics()` finds the title's label without a separate "_" node.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T02, T03, T06, T09 |
| FR-2 | T06, T07, T12 |
| FR-3 | T05, T06, T11, T12 |
| FR-4 | T04, T10 |
| FR-5 | T05, T08, T11 |
| FR-6 | T11, T13 |

Agent split: haiku T01–T04, T06, T09, T10, T12 · sonnet T05, T11.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only`.

## F. Log

2026-11-18 · round 1 base · no git repo; base = file snapshot of `lib/`, `test/`, `pubspec.yaml`, `AndroidManifest.xml` (counter demo, 1 test passing); Flutter 3.44.0 via fvm (`~/fvm/versions/stable/bin/flutter`)
2026-11-18 · T01 · done · counter demo + its test removed; title/label ClimaNet, INTERNET permission; analyze clean (haiku)
2026-11-18 · T02 · done · 8 static TTFs + one OFL notice per family (OFL-Inter/SpaceGrotesk/JetBrainsMono.txt, added by main); pub get ok (haiku)
2026-11-18 · T04 · done · test/format_test.dart 5 tests (FR-4.a–e), failed on stubs first, then green (haiku)
2026-11-18 · T03 · done · lib/theme.dart: 32 colour tokens + shadow, grotesk/inter/mono, appTheme() hooked into ClimaApp; analyze clean (haiku)
2026-11-18 · T05 · done · test/widgets_test.dart 5 tests (FR-5.a–c, FR-3.c via iOSTapTargetGuideline 44×44, smoke); failed on stubs first; FR-3.c mutation-checked (sonnet)
2026-11-18 · T06 · done · test/shell_test.dart 10 tests (FR-1.a–c, FR-2.a–d, FR-3.a–c); 6 failed on the stub Shell first (FR-1.* and FR-3.c already true from T01/T02/T05) (haiku)
2026-11-18 · round 1 · T01–T06 · gates green: sdd_check 0 findings, every 001 bullet cited; `flutter analyze` clean; `flutter test` +20 all passed. Floor: only `test/widget_test.dart` removed (the counter demo's test, removal is T01's task); no skips, ignores or stubs. Review: code matches plan §1; one gap → T08 (keyboard focus). Reconciled: plan §5 FR-3.c row now names `iOSTapTargetGuideline` (44×44, the spec's size) instead of the 48×48 Android one; no FR changed. Not run here: the checkpoint's `flutter run -d windows` (needs a Windows host) — owner to check. Commits: none (not a git repo). Note: `sdd_check.py` ran from the sdd-kit copy, the project's `.claude/skills/` folder was removed during the session.
2026-11-19 · revision · Tech / ASCII style (spec D5–D7): FR-1.c, FR-2.a, FR-4.d, FR-4.e struck and replaced by FR-1.d, FR-2.e, FR-4.f, FR-4.g; new FR-6 (blinking cursor, reduce motion); plan rewritten (tokens, widgets, D8–D11; D1, D7 reversed); T09–T12 added, T07 superseded, T08 folded into T11. Before: 0 findings, 18 bullets; after: 20 live bullets (4 struck). Round 1 tests still cite the struck bullets until T09–T12 retarget them. Original-style code at git tag `original-style`
2026-11-19 · round 2 base · git `fb48128`, work tree clean; 20 tests passing (round 1); sdd_check: 4 findings = round 1 tests citing struck FR-1.c, FR-2.a, FR-4.d, FR-4.e, retargeted by T09–T12
2026-11-19 · T09 · done · shell_test FR-1.c test replaced by FR-1.d (3 weights, no Inter/SpaceGrotesk, default family); failed first; JetBrains Mono Regular/Bold added, Inter and Space Grotesk files removed (kept at tag `original-style`); glyph check prints [] (haiku)
2026-11-19 · T10 · done · format_test FR-4.d/e tests replaced by FR-4.g/f, failed first; `C` = the 13 Tech tokens, one `mono()` helper, dark `appTheme()`; old callers (widgets, main, conexion, widgets_test) renamed to the new tokens only; full suite +54 green (haiku)
2026-11-19 · T11 · done · widgets_test: FR-5.a–c and FR-3.c retargeted to `Segmented`/`TermButton`, new keyboard FR-5.c case (closes T08), FR-6.a–b; 7 of 8 failed on stubs (FR-3.c passed vacuously, so a render check was added); `PillSegmented`, `StatusPill` removed; `AppCard`, `IconTile` kept for 002's Conexión, `GateIcon` until T12. Deviations: `TermButton` min width 44, `Segmented` outline as foreground decoration (keeps 44 px), focus ring `C.bg` on green fills; full suite +57 (sonnet)
2026-11-19 · T12 · done · shell_test: FR-2.a test retargeted to FR-2.e (TermNav, selected by semantics, no NavigationBar), FR-2.b–d finders updated to the Tech titles and labels, new FR-2.e top-slot tests; red was a compile error (no `top` parameter yet); `NavigationBar`, `GateIcon` and the nav theme removed; placeholders are `TitleBlock`s; full suite +59 (haiku)
2026-11-19 · round 2 · T09–T12 (+T08) · gates green: sdd_check 0 findings, every 001 bullet cited; `flutter analyze` clean; `flutter test` +59 all passed. Floor: 4 tests removed, each the round 1 test of a struck bullet replaced by the test of its new bullet (FR-1.c→1.d, FR-2.a→2.e, FR-4.d→4.g, FR-4.e→4.f); FR-5 and FR-3.c tests retargeted to the new widgets with their assertions kept; GateIcon smoke assertion dropped with the widget; no skips, ignores or stubs. Review: code matches plan §1; one gap → T13 (cursor read by screen readers). Reconciled: no FR changed; plan unchanged (TermButton min width 44 and the foreground outline are inside the plan's 44 px rule). Checkpoint: debug APK on emulator-5554 shows the four tabs in the Tech look with a working TermNav; Conexión still the round 1 layout in the new tokens (rebuilt by 002 T11) and connected. Commits: none yet (profile: ask)
2026-11-19 · T13 · done · widgets_test `001 FR-6.a the blinking cursor is hidden from screen readers` failed first (a "_" semantics node), then `ExcludeSemantics` around the cursor; gates green: analyze clean, +60 (main)

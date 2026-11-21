# 009 — Responsive layout · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows and 001 plan §2 tokens. Tests first, named `009 FR-n.x …`; layout tests pump the sizes
of plan §5 (390, 768, 1280, 1920 and the 599/600, 899/900 boundaries).

Standing warnings:
- Spec questions are all answered (spec §10 D2, D3, D5, D7).
- Build after `008-web-version` T10 (FR-5.b named 008's "ruta" field, removed by 008 D12; the browser is where most window sizes appear). 008 T11, the local-network release, comes after this spec (superseded by 008 D12).
- 007 is built: the Shell already has `nav` and the style swap; Original stays as it is (FR-2.h), and `test/style_test.dart` and `test/original_*_test.dart` must keep passing.
- No platform checks in layout code (plan D2): `grep -nE "kIsWeb|Platform\.|defaultTargetPlatform" lib/layout.dart lib/screens/*.dart` prints nothing at every task's end.
- `flutter` is `~/fvm/versions/stable/bin/flutter` (001 tasks standing warning).

## A. App (`lib/`, `test/`)

- [x] **T01 — Size classes, content width, screen body** · FR-1.a, FR-2.a, FR-2.d, FR-2.e, FR-2.g · agent: sonnet
  `lib/layout.dart`: `SizeClass`, `sizeClassOf`, `sizeClass`, `maxContentWidth`, `ScreenBody` per plan §1. `test/layout_test.dart` (`sizeClassOf` boundaries, `maxContentWidth`) and `ScreenBody` width and wheel-scroll rows pumped alone at 390, 899, 1280, 1920.
  *Made when:* `flutter test test/layout_test.dart` passes.
- [x] **T02 — Tab rail** · FR-2.b, FR-2.c · agent: haiku
  `lib/widgets.dart`: `TermNav(axis:)` with the vertical rail of plan §1 (88 px, items 64 high, glyph over label, highlight and left bar). Rows in `test/widgets_test.dart`.
  *Made when:* `flutter test test/widgets_test.dart` passes.
- [x] **T03 — Shell per size class** · FR-1.b, FR-2.a, FR-2.b, FR-2.f, FR-2.h · after T01, T02 · agent: sonnet
  `lib/main.dart`: `Shell(sized:)`, the three trees of plan §3, the `GlobalKey`ed `IndexedStack`, Original unsized. `test/responsive_shell_test.dart` with the shell rows at every size, every `TargetPlatform`, and Original at 1920.
  *Made when:* `flutter test test/responsive_shell_test.dart test/shell_test.dart test/style_test.dart` passes.

— checkpoint: the shell follows the window (bar / rail, fluid and capped widths); screens still one column —

- [x] **T04 — `TwoColumns` and the Panel** · FR-3.a, FR-3.b · after T03 · agent: sonnet
  `lib/layout.dart`: `TwoColumns` per plan §1 pseudocode; `lib/screens/panel.dart` → `ScreenBody` + `TwoColumns` per plan §3. Panel rows (390, 768, 1280, 1920) in `test/responsive_screens_test.dart`.
  *Made when:* `flutter test test/responsive_screens_test.dart test/panel_test.dart` passes.
- [x] **T05 — Historial in two columns; charts that grow** · FR-3.a, FR-3.c, FR-4.a, FR-4.b · after T04 · agent: sonnet
  `lib/layout.dart`: `FitChart` per plan §1 and D6; `lib/screens/historial.dart` → `ScreenBody` + `TwoColumns`, charts in `FitChart`; the Panel sparkline in `FitChart` too. `FitChart` rows in `test/layout_test.dart`; Historial rows in `test/responsive_screens_test.dart`.
  *Made when:* `flutter test test/layout_test.dart test/responsive_screens_test.dart test/historial_test.dart test/panel_test.dart` passes.
- [x] **T06 — Compuerta in two columns** · FR-3.a, FR-3.d · after T04 · agent: haiku
  `lib/screens/compuerta.dart` → `ScreenBody` + `TwoColumns` per plan §3. Compuerta rows in `test/responsive_screens_test.dart`.
  *Made when:* `flutter test test/responsive_screens_test.dart test/compuerta_test.dart` passes.
- [x] **T07 — Conexión in two columns, 20 terminal lines; topic editor width** · FR-3.a, FR-3.e, FR-3.f, FR-4.d · after T04 · agent: sonnet
  `lib/screens/conexion.dart` → `ScreenBody` + `TwoColumns`, terminal lines by class; `lib/screens/topicos.dart` → `ScreenBody`. Rows in `test/responsive_screens_test.dart`.
  *Made when:* `flutter test test/responsive_screens_test.dart test/conexion_test.dart test/topicos_test.dart` passes.

— checkpoint: every Tech screen lays out per class at 390, 768, 1280 and 1920 —

- [x] **T08 — Live resize keeps every screen's state** · FR-1.c, FR-1.d · after T07 · agent: sonnet
  The resize sweep of plan §5 (390 → 768 → 1280 → 1920 → 390 with typed field, 7D range and an open topic editor) in `test/responsive_shell_test.dart`; fix whatever loses state.
  *Made when:* `flutter test test/responsive_shell_test.dart` passes and `flutter analyze` is clean.
- [x] **T09 — Text sizes and the 130 % sweep** · FR-4.c, FR-4.e · after T07 · agent: sonnet
  Rows in `test/responsive_screens_test.dart`: label and hero font sizes equal at 390 and 1920; every Tech screen at `textScaler 1.3` and the four widths with no exception; fix any overflow found (`FittedBox`, `Flexible`, wrapping), never by shrinking text.
  *Made when:* `flutter test test/responsive_screens_test.dart` passes.
- [x] **T10 — Pointing hand and Enter to connect** · FR-5.a, FR-5.b, FR-5.c · agent: sonnet
  `MouseRegion` in `_Hit` and the four bare detectors (plan §1); `onSubmitted` on the four Conexión fields (three since 008 D12 removed "ruta"; `pointer_keys_test` FR-5.b loops over three). `test/pointer_keys_test.dart`.
  *Made when:* `flutter test test/pointer_keys_test.dart` passes and the full suite passes.
- [x] **T11 — Visual pass on web and Windows** · FR-1.b, FR-1.c, FR-2.b, FR-2.e, FR-3.b, FR-3.c, FR-3.d, FR-3.e, FR-4.b · after T08–T10 · agent: main
  `flutter run -d web-server` in Firefox: drag the window from 390 to 1920 px and back (and responsive mode at 390, 768, 1280, 1920); `flutter run -d windows` dragged across 600 and 900 px (the owner, no Windows host here). Screenshot each Tech screen at the four widths and hand them to the owner. Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry naming the bullets above with who and when, and §F logs the owner's OK on the screenshots.

## C. What could change

- [ ] **T12 — A Linux desktop build** · FR-1.b
  `flutter create --platforms=linux .` adds the target the owner tried before; the layout needs nothing (FR-1.b), but the folder, its generated files and a profile line do.
  *Made when:* `flutter build linux` succeeds and the app at 1280 px wide shows the rail and two columns.
- [ ] **T13 — Original style wider layouts** · FR-2.h
  Original keeps the 480 px column (spec D5). If operators who prefer it use desktops, its cards could take the same size classes; it needs a design first.
  *Made when:* an Original wide design is approved and a spec bullet replaces FR-2.h.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T03, T08, T11, T12 |
| FR-2 | T01, T02, T03, T11, T13 |
| FR-3 | T04, T05, T06, T07, T11 |
| FR-4 | T05, T07, T09, T11 |
| FR-5 | T10 |

Agent split: haiku T02, T06 · sonnet T01, T03–T05, T07–T10 · main T11.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only` (plus 008's web build and browser-only tests, once its profile change is in).

## F. Log

2026-11-20 · round base · `08d5725` (008 T10 closed on `Alfonsonrx/web-build`), work tree clean; flutter 3.44.9
2026-11-20 · T01 · done · `lib/layout.dart` (`SizeClass`, `sizeClassOf`, `sizeClass`, `maxContentWidth`, `ScreenBody`); `test/layout_test.dart` 6 rows (FR-1.a, FR-2.a, d, e, g); `ScreenBody` caps with `Center` + `SizedBox(width: cap)` so the screen's column gets a tight width at every class
2026-11-20 · T02 · done · `TermNav(axis:)`: vertical is the 88 px rail (1 px `C.border` right line, items 64 high, `C.navActive` and a 2 px green left bar on the current tab, glyph over label as in the bar); the horizontal bar's tree is the same as before; 2 rows in `widgets_test.dart` group "009 rail" (FR-2.b, c)
2026-11-20 · T03 · built, waiting · `Shell(sized:)` (Tech true, Original false; default false keeps 001's direct `Shell` callers as they were), one `GlobalKey` on the `IndexedStack`, the rail from medium up; `test/responsive_shell_test.dart` 6 rows (FR-1.b, FR-2.a, b ×2, f, h) pass with `style_test`; 367 VM tests pass, 1 fails: 001's `shell_test` "FR-3.a content is 480 px wide…" pumps the Tech app at 1200 (009 replaces 001 FR-3.a for Tech). Asked the coordinator before touching it (proposal: same assertions on the Original style, which keeps FR-3.a under 009 FR-2.h); untouched until the answer
2026-11-20 · round 1 · T01–T03 · gates: analyze clean, 367 VM tests pass and 1 fails (001 FR-3.a, waiting on the owner, T03 line), 4 browser tests pass in Brave, web release build ok; sdd_check 0 findings; floor clean (tests only added, none changed); review: the shell and rail do what FR-1.a–b, FR-2.a–h say, Original's tree is the old one under `sized: false`; no proposed decisions
2026-11-20 · T04 · done · `TwoColumns` in `lib/layout.dart` (below expanded: one `Column(spacing: 16)` of top+left+right+bottom, today's tree); Panel on `ScreenBody` + `TwoColumns` (top: title and rx line; left: [01], [02]/[03]; right: [04], [05], [06]); `test/responsive_screens_test.dart` 2 rows (FR-3.a at 390/768, FR-3.b at 1280/1920); `panel_test` unchanged and passing
2026-11-20 · T05 · done · `FitChart`: compact = today's `FittedBox(scaleDown)`; medium/expanded = `FittedBox(contain)` over a box of width/1.5 holding the scale-down fit, so scale = min(1.5, width / natural) with no `TextPainter` (simpler than plan D6's measuring, same result); Historial on `ScreenBody` + `TwoColumns` (top: title, counts, range; left [TEMP]; right [HUM]; bottom [RESUMEN]), its charts and the Panel sparkline in `FitChart` ([RESUMEN] and the hum/dist bars stay `_fit`: they are not history charts, FR-4.c). Rows: 2 in `layout_test` (FR-4.a, b), 5 in `responsive_screens_test` (FR-3.a, c, FR-4.a, b, sparkline). Widget tests draw in Ahem (12 px a glyph against JetBrains Mono's ~7.2), so the 24H chart is 504 px natural there and fills its 1920 column at 1.12×; the test asserts the bullet (min(1.5, box/natural)), and the 1.5× cap at 1920 with the real font is for T11's screenshots
2026-11-20 · T06 · done · Compuerta on `ScreenBody` + `TwoColumns` (top: title; left [SERVO], [MODO]; right [UMBRAL], [EVENTOS]); 2 rows in `responsive_screens_test` (FR-3.a, d); `compuerta_test` unchanged and passing
2026-11-20 · T07 · done · Conexión on `ScreenBody` + `TwoColumns` (top: title; left [ESTADO], [CONFIG]; right [TERMINAL]), terminal shows the newest 20 lines at expanded, 10 below; the topic editor is a pushed route over the whole window (rail included), so `ScreenBody` gained `maxWidth` and the editor passes 720 (FR-3.f: one column, 720 at expanded too); 4 rows in `responsive_screens_test` (FR-3.a, e, f, FR-4.d); `conexion_test`, `topicos_test` unchanged and passing
2026-11-20 · round 2 · T04–T07 · gates: analyze clean, 382 VM tests pass and 1 fails (001 FR-3.a, still waiting on the owner), 4 browser tests pass, web release build ok; sdd_check 0 findings; floor clean (tests only added); review: each screen's left+right order equals its old column, below expanded `TwoColumns` is the old `Column`; a 1280 look at the served build (Panel, Conexión) matched FR-3.b and FR-3.e; plan-level choices in the T05 (`FitChart` without measuring) and T07 (`ScreenBody.maxWidth`) lines; no proposed decisions
2026-11-20 · T08 · done · 2 sweep rows in `responsive_shell_test` (FR-1.c, d: tab, Historial 7D, the typed broker, and an open topic editor with its edit and "sin guardar" line, across 390 → 768 → 1280 → 1920 → 390); nothing lost state, so no fix; without T03's `GlobalKey` on the stack the first sweep fails (checked, then restored)
2026-11-20 · T09 · done · 2 rows in `responsive_screens_test` (FR-4.c: hero, legend and label heights equal at 390 and 1920; FR-4.e: Panel, Historial, Compuerta, Conexión and the topic editor at 130 % and the four widths with readings, history and 30 long log lines, no exception, and the 1.3 scale checked to reach the app). Both load the bundled JetBrains Mono with `FontLoader`: under the test font (Ahem, 12 px a glyph) "PANEL_EN_VIVO" at 22 px × 1.3 is 372 px against ~223 px real, which reports overflows no device shows. No overflow at 130 % with the real font, so no layout change; at 200 % the same sweep reports overflows (checked, then restored), so it has teeth
2026-11-20 · T10 · done · `_Hit` in a `MouseRegion` (click when tappable, `defer` when disabled); the four bare detectors (top bar indicator, Panel gate link, Conexión topics row, topic editor back) become `ClickDetector` in `widgets.dart`, a `MouseRegion` around the same opaque `GestureDetector`, so their semantics stay; `_Field` (only the four Conexión fields use it) takes `onSubmit`, and Enter connects only while disconnected. `test/pointer_keys_test.dart` 5 rows (FR-5.a ×2, b ×2, c); without the `_Hit` cursor the FR-5.a row fails (checked, then restored). Full suite: 391 pass, 1 fails (001 FR-3.a, still waiting on the owner), so the "full suite passes" half of the finish line waits on that answer too
2026-11-20 · T11 · built, waiting · browser visual pass recorded in spec §10 "Taken while building"; 16 screenshots (4 screens × 390/768/1280/1920) + the topic editor at 1920 + a resize frame, in `.shots/` of the build worktree, sent for the owner's OK; the Windows drag across 600/900 px is the owner's. Seen in passing, not 009's: 004's Material slider in [UMBRAL] draws a small dark dot by its track at every width (also at 390)
2026-11-20 · round 3 · T08–T11 · gates: analyze clean, 391 VM tests pass and 1 fails (001 FR-3.a, waiting on the owner), 4 browser tests pass, web release build ok; sdd_check 0 findings and every bullet cited; floor clean (no test line removed since `08d5725`); review: the mouse cursor is on every Tech tappable and defers when disabled, Enter only connects while disconnected, nothing else changed; no proposed decisions. Open: T03's 001 test and T11's screenshot OK and Windows drag (the owner's)
2026-11-20 · T03 · done · owner's answer: 001's `shell_test` FR-3.a test keeps its assertions and pumps the Original style (only change: the app it pumps); `shell_test`, `responsive_shell_test`, `style_test` pass
2026-11-20 · T11 · done · owner's OK on the screenshots; Windows drag skipped by the owner (the web check is enough); recorded in spec §10

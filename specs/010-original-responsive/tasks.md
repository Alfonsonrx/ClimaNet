# 010 — Responsive Original style · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, 009 plan §1 (the layout widgets) and 007 plan §1 (`O` tokens). Tests first, named
`010 FR-n.x …`; layout tests pump the Original style at the sizes of plan §5 (390, 768, 1280, 1920 and
the 599/600, 899/900 boundaries).

Standing warnings:
- Spec questions are all answered (spec §10 D7–D11, each the recommended option); a task's `Dn` names the decision it builds.
- Built on 008 D12 (spec D2, rebased onto `387e9cb`): `grep -n "Transporte\|'Ruta'" lib/original/conexion.dart` prints nothing.
- The Tech layout of 009 must not move: `test/responsive_shell_test.dart`, `test/responsive_screens_test.dart`, `test/pointer_keys_test.dart` keep passing at every task's end (less the one test T03 retires).
- The only test deletions are the two of spec D3, in T03, logged in §F.
- No platform checks in layout code (009 plan D2): `grep -nE "kIsWeb|Platform\.|defaultTargetPlatform" lib/layout.dart lib/original/*.dart` prints nothing at every task's end.
- `flutter` is `~/fvm/versions/stable/bin/flutter` (001 tasks standing warning).

## A. App (`lib/`, `test/`)

- [x] **T01 — Layout parameters and `growFactor`** · FR-2.a, FR-2.d, FR-2.e, FR-4.b · D10 · agent: haiku
  `lib/layout.dart`: `ScreenBody.padding` (default 16/14/12), `TwoColumns.spacing` (default 16), `growFactor(width, ref)` per plan §1. Rows in `test/layout_test.dart`: padding honoured, spacing honoured, `growFactor` at 0.5×, 1.2× and 3× the reference.
  *Made when:* `flutter test test/layout_test.dart test/responsive_screens_test.dart` passes.
- [x] **T02 — Original rail theme** · FR-2.c · D7 · agent: haiku
  `lib/original/theme.dart`: `navigationRailTheme` per plan §1; `_originalRail` builder (plan §1 pseudocode) next to `_originalNav`. A row in `test/original_widgets_test.dart`: the rail under `originalTheme()` with tab 2 selected shows four labels, icon above label, the `O.okSoft` indicator.
  *Made when:* `flutter test test/original_widgets_test.dart` passes.
- [x] **T03 — `Shell(rail:)`; Original shell per size class** · FR-1.a, FR-1.b, FR-2.a, FR-2.b, FR-2.d, FR-2.e · after T01, T02 · D7, D10 · agent: sonnet
  `lib/main.dart`: `sized` → `rail` (plan D2), the 480 branch removed, Tech passes `_techRail`, Original `_originalRail`; Original screens' scroll views → `ScreenBody(padding: original)` (one column for now). Delete the two 480 px tests (spec D3) and log it in §F. `test/original_responsive_shell_test.dart` with the shell rows at every size and every `TargetPlatform`.
  *Made when:* `flutter test test/original_responsive_shell_test.dart test/responsive_shell_test.dart test/shell_test.dart test/style_test.dart` passes and `grep -n "maxWidth: 480\|sized:" lib/main.dart` prints nothing.

— checkpoint: the Original shell follows the window (bar / rail, fluid and capped widths); screens still one column —

- [x] **T04 — Original Panel in two columns** · FR-3.a, FR-3.b, FR-2.f · after T03 · agent: sonnet
  `lib/original/panel.dart` → `TwoColumns(spacing: 12)` per plan §3. Rows (390, 768, 1280, 1920, and the wheel scroll at x = 1880) in `test/original_responsive_screens_test.dart`.
  *Made when:* `flutter test test/original_responsive_screens_test.dart test/original_panel_test.dart` passes.
- [x] **T05 — Original Historial in two columns; charts that grow** · FR-3.a, FR-3.c, FR-4.a, FR-4.b · after T04 · D9 · agent: sonnet
  `lib/original/historial.dart` → `TwoColumns` per plan §3; `AxisChart` and `Sparkline` heights per plan §1 pseudocode. Rows in `test/original_responsive_screens_test.dart` (placement; heights at 390, 768, 900).
  *Made when:* `flutter test test/original_responsive_screens_test.dart test/original_historial_test.dart test/original_panel_test.dart test/original_widgets_test.dart` passes.
- [x] **T06 — Original Compuerta in two columns; barrier capped** · FR-3.a, FR-3.d, FR-4.c · after T04 · agent: sonnet
  `lib/original/compuerta.dart` → `TwoColumns` per plan §3; `GateArm` capped at 360 and centred from medium up (spec D5). Rows in `test/original_responsive_screens_test.dart`.
  *Made when:* `flutter test test/original_responsive_screens_test.dart test/original_compuerta_test.dart` passes.
- [x] **T07 — Original Conexión in two columns** · FR-3.a, FR-3.e · after T04 · D8 · agent: haiku
  `lib/original/conexion.dart` (as merged, without Transporte / Ruta) → `TwoColumns` per plan §3. Rows in `test/original_responsive_screens_test.dart`, including "no Transporte, no Ruta".
  *Made when:* `flutter test test/original_responsive_screens_test.dart test/original_conexion_test.dart` passes.
- [x] **T08 — Original topic editor width and bottom bar** · FR-3.f, FR-3.g · after T03 · D10 · agent: haiku
  `lib/original/topicos.dart` → `ScreenBody(maxWidth: 720, padding: 20/8/20/16)`; the bottom bar's content capped per plan §1 and D5. Rows in `test/original_responsive_screens_test.dart`.
  *Made when:* `flutter test test/original_responsive_screens_test.dart test/original_topicos_test.dart` passes.

— checkpoint: every Original screen lays out per class at 390, 768, 1280 and 1920 —

- [x] **T09 — Live resize, style switch, text sizes, 130 % sweep** · FR-1.c, FR-1.d, FR-1.e, FR-4.d, FR-4.e · after T04–T08 · agent: sonnet
  The resize sweep and the switch at 1280 in `test/original_responsive_shell_test.dart`; font-size and 130 % rows (real fonts via `FontLoader`) in `test/original_responsive_screens_test.dart`. Fix any overflow with `Flexible`, `FittedBox` or wrapping, never by shrinking text.
  *Made when:* `flutter test test/original_responsive_shell_test.dart test/original_responsive_screens_test.dart` passes and `flutter analyze` is clean.
- [x] **T10 — Pointing hand and Enter in the Original style** · FR-5.a, FR-5.b, FR-5.c · after T03 · agent: sonnet
  `ClickDetector` on `PillSegmented`, `StatusPill`, "Detalle", `_EditLink`, "‹ Conexión"; `_FieldRow.onSubmit` on Broker, Puerto, Client ID (plan §1). `test/original_pointer_keys_test.dart`.
  *Made when:* `flutter test test/original_pointer_keys_test.dart` passes and the full suite passes.
- [x] **T11 — Screenshot pass for the owner** · FR-1.b, FR-1.c, FR-2.b, FR-2.e, FR-3.b, FR-3.c, FR-3.d, FR-3.e, FR-4.b, FR-4.c · after T09, T10 · D11 · agent: main
  The release web build served locally in a browser, style Original, history seeded and live readings as in 009 T11: each Original screen and the editor at 390×844, 768×1024, 1280×800, 1920×1080, plus a live resize 390 → 1920 → 390 with no reload. Screenshots to the owner; record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry naming the bullets above with who and when, and §F logs the owner's OK on the screenshots.

## C. What could change

- [ ] **T12 — Wide artboards on the Original canvas** · FR-3
  If the screenshots raise design changes, medium and expanded artboards for the five Original screens go on the canvas and FR-3 follows them.
  *Made when:* the artboards exist and FR-3's bullets match them.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T03, T09, T11 |
| FR-2 | T01, T02, T03, T04, T11 |
| FR-3 | T04, T05, T06, T07, T08, T11, T12 |
| FR-4 | T01, T05, T06, T09, T11 |
| FR-5 | T10 |

Agent split: haiku T01, T02, T07, T08 · sonnet T03–T06, T09, T10 · main T11.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze`,
`flutter test --reporter failures-only`, `flutter build web --release --no-web-resources-cdn`, and the
browser-only tests `CHROME_EXECUTABLE=/usr/bin/brave flutter test --platform chrome test/web/`.

## F. Log

2026-11-20 · spec, plan, tasks written · draft; blocked on spec §9 Q1–Q5 and on the Conexión change merging (spec D2)
2026-11-20 · rebased onto `387e9cb` (008 D12 merged) · Q1–Q5 answered by the owner, each the recommended option → spec D7–D11
2026-11-20 · round base · `2af6ea5` (spec answered, rebased on `387e9cb`), work tree clean; flutter 3.44.9
2026-11-20 · T01 · done · `ScreenBody.padding` (default Tech 16/14/12), `TwoColumns.spacing` (default 16), `growFactor`; 4 rows in `layout_test.dart` group "010 layout parameters" (FR-2.a, d–e, FR-4.b); Tech rows unchanged
2026-11-20 · T02 · done · `navigationRailTheme` in `originalTheme()` (white, 80 min width, labels always, `O.okSoft` indicator, the bar's label and icon styles); the rail is `OriginalRail` in `lib/original/widgets.dart` (testable there; `main.dart` only wires it in T03), its 1 px line drawn over the right edge so the rail is 80 px in all; 1 row in `original_widgets_test` (FR-2.c). Loads the bundled fonts through the new `test/original_fonts.dart`: under the test font "Compuerta" widens the rail to 115 px
2026-11-20 · T03 · done · `Shell(sized:)` → `Shell(rail:)` (`_techRail` = the same vertical `TermNav`, `_originalRail` = `OriginalRail`); the 480 px branch removed; with no top slot the rail runs the full height with no special case (plan D2). Original Panel, Historial, Compuerta, Conexión on `ScreenBody` with their 20 px gutters (still one column). `originalTheme()` gets `visualDensity: standard`: the desktop platforms' adaptive density made the Original buttons 4 px shorter and broke FR-1.b (the artboards are drawn at standard density). `test/original_responsive_shell_test.dart` 7 rows (FR-1.a, b, FR-2.a, b ×2, d, e). **Tests retired (spec D3):** `shell_test` "001 FR-3.a content is 480 px wide and centred on a wide window" and `responsive_shell_test` "009 FR-2.h Original keeps the 480 px column…", plus the two imports only the first used; full suite 388 pass, analyze clean
2026-11-20 · round 1 · T01–T03 · gates: analyze clean, 388 VM tests pass, 4 browser tests pass in Brave, web release build ok; sdd_check 0 findings; floor: the only deleted test lines are spec D3's two 480 px tests and two imports only one of them used, nothing else removed or weakened; review: Tech's shell tree is unchanged (`_techRail` is the same vertical `TermNav` under the top bar), the Original gets the rail and the caps as FR-1.a–b, FR-2.a–e say; one proposed decision in spec §10 (standard density on every target)
2026-11-20 · T04 · done · Original Panel on `TwoColumns(spacing: 12)` (top: the ClimaNet header row and "Panel en vivo"; left: hero, Humedad/Distancia pair; right: Compuerta card, Estilo card); `test/original_responsive_screens_test.dart` 3 rows (FR-3.a Panel at 390/768/899, FR-3.b at 900/1280/1920, FR-2.f wheel at x = 1880 on a 1920×400 window; FR-2.f already held from T03's `ScreenBody`); `pumpOriginal` gained `height`; `original_panel_test` unchanged and passing
2026-11-20 · T05 · done · Original Historial on `TwoColumns(spacing: 12)` (top: title, range, the two tiles, whose Expanded halves line up with the columns; left: Temperatura chart card; right: Humedad chart card). `AxisChart` (reference plot 288, axis 30) and `Sparkline` (reference 314): compact keeps 106 / 64; from medium a `LayoutBuilder` sets base × `growFactor(width, reference)`. 4 rows in `original_responsive_screens_test` (FR-3.a Historial, FR-3.c, FR-4.a, FR-4.b at 768/900/1280: 159 and 96 at 768, 118.5 at 900), seeded through `store.onMessage`. Not changed: the "Sin datos suficientes" box stays 106 high (FR-4.b names the charts only)
2026-11-20 · T06 · done · Original Compuerta on `TwoColumns(spacing: 12)` (top: title; left: Estado actual card, mode card; right: Distancia de apertura card, "Actividad reciente" and its list); `GateArm` from medium up is `Center(ConstrainedBox(maxWidth: 360))` around the unchanged scene (spec D5). 3 rows in `original_responsive_screens_test` (FR-3.a Compuerta, FR-3.d, FR-4.c: card inner width at 390, i.e. card − 34 with the 1 px border, and 360 centred at 768/1280/1920). `tab()` now taps inside the bottom bar or the rail: with the rail first in the tree, `find.text('Compuerta').last` was the Panel card's title
2026-11-20 · T07 · done · Original Conexión (as merged by 008 D12: Broker, Puerto, Client ID) on `TwoColumns(spacing: 12)` (top: title; left: connection card, SERVIDOR; right: TÓPICOS, spec D8); 2 rows in `original_responsive_screens_test` (FR-3.a Conexión at 390/768, FR-3.e at 1280/1920 with no Transporte, no Ruta); `original_conexion_test` unchanged and passing
2026-11-20 · T08 · done · Original editor scroll view → `ScreenBody(maxWidth: 720, padding: 20/8/20/16)`; the bottom bar keeps its full-width white band and centres its content in at most 720 px from medium up (plan D5). The editor is a pushed route over the whole window, so its column centres on the window. 2 rows in `original_responsive_screens_test` (FR-3.f at 390/768/1280/1920, FR-3.g at 390/768/1920); `original_topicos_test` unchanged and passing
2026-11-20 · round 2 · T04–T08 · gates: analyze clean (after dropping one unneeded test import), 402 VM tests pass, 4 browser tests pass in Brave, web release build ok; sdd_check 0 findings; floor: no test line removed since `e7df099` except the rewritten `pumpOriginal` and `tab` helpers in this spec's own new test file (no assertion dropped); review: for each Original screen, left then right equals the old column, and below expanded `TwoColumns` is the old `Column(spacing: 12)`; Tech untouched (its tests unchanged and passing); no new proposed decisions
2026-11-20 · T09 · done · 2 rows in `original_responsive_shell_test` (FR-1.c, d: Historial "7 días", the typed broker and an open editor with its "casa/" edit and "sin guardar" line across 390 → 768 → 1280 → 1920 → 390, then the Conexión columns per width; FR-1.e: Tech at 1280 on Compuerta → Original rail with index 2 and two columns → back to the Tech rail on index 2); 2 rows in `original_responsive_screens_test` (FR-4.d: title, card label, temperature, stat label, field label and section header heights equal at 390 and 1920; FR-4.e: every Original screen and the editor at 130 % and the four widths with a day of history, readings and gate events, the 1.3 scale checked to reach the app). Nothing lost state and nothing overflowed, so no lib change; at 200 % the same sweep reports overflows (checked, then restored), so it has teeth. Fonts are the bundled ones (`loadOriginalFonts`)
2026-11-20 · T10 · in progress, stopped (usage limit) · the cursor on pills, the status pill and the three links (`ClickDetector`) is in, and so is Enter on Broker / Puerto / Client ID (connects only while disconnected); `test/original_pointer_keys_test.dart` 5 rows, 4 pass. Open: over a Material `NavigationRail` tab the cursor stays `basic` (its `InkResponse` gives no click cursor here), against plan D6's assumption; fix with a click `MouseRegion` per destination in `OriginalRail`, then rerun the file and the full suite. T11 not started
2026-11-21 · T10 · done · finished: Flutter 3.44's Material buttons, `NavigationBar` and `NavigationRail` ink use `adaptiveClickable` (the hand on the web only), against plan D6's assumption (plan D6 corrected). `originalTheme()` sets `WidgetStateMouseCursor.clickable` on the text, filled and outlined button themes; `OriginalRail` wraps each tab's icon and label in a click `MouseRegion`; `_originalNav` lays a see-through (`translucent`) click region over the bar, since an outer region loses to the ink's inner one, and taps still pass through (shell and style tests tap through it). `test/original_pointer_keys_test.dart` 6 rows (FR-5.a ×3: pills, status pill, links, rail, buttons, compact bar, editor buttons, disabled pill; FR-5.b ×2; FR-5.c with connected and connecting); without the button theme the "Conectar" row fails (seen while building). Full suite 412 pass, analyze clean
2026-11-21 · T11 · built, waiting · browser visual pass recorded in spec §10 "Taken while building"; 20 screenshots (4 screens and the editor × 390/768/1280/1920) and 7 resize frames in `.shots/` of this workspace (git-excluded), sent for the owner's OK; the server, the browser and the publisher stopped after the run (ports 8765 and 9333 free). Seen in passing: the "Sin datos suficientes" box keeps 106 px, so a chart card with no data is shorter than its neighbour from medium up (FR-4.b names the charts only)
2026-11-21 · round 3 · T09–T11 · gates: analyze clean, 412 VM tests pass, 4 browser tests pass in Brave, web release build ok; sdd_check 0 findings and every bullet cited (one test renamed so its FR-1.d citation carries the spec number); floor: no test line removed since `cba20f0` except an import widened in this spec's own test file; review: the cursor fixes touch only the Original theme, rail and bar (Tech unchanged), Enter connects only while disconnected, taps pass through the bar's cursor overlay (the shell and style tests tap through it); plan D6 corrected in T10; open: T11's owner OK on the screenshots, round 1's proposed density decision
2026-11-21 · round 1's proposed decision accepted by the owner → spec D12 (standard density for the Original theme on every target)
2026-11-21 · T11 · done · owner's OK on the screenshots, recorded in spec §10; spec status built

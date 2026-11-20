# 009 — Wide layout · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows and 001 plan §2 tokens. Tests first, named `009 FR-n.x …`.

Standing warnings:
- **Nothing is built until spec Q1–Q3 are answered** (Q4 decides only how T08 is judged). If Q1 = A, this spec is dropped.
- Build after `008-web-version` (FR-3.b names its "ruta" field; the browser is where wide windows matter) and after `007-original-style` if it is being built (FR-1.g, the Panel's [06]).
- `flutter` is `~/fvm/versions/stable/bin/flutter` (001 tasks standing warning).

## A. App (`lib/`, `test/`)

- [ ] **T01 — Breakpoint, tab column, wide shell** · FR-1.a, FR-1.b, FR-1.c, FR-1.d, FR-1.f, FR-1.g · agent: sonnet
  `lib/widgets.dart`: `wideFrom`, `isWide`, `TermNav(axis:)`; `lib/main.dart`: the wide `Shell` tree with the `GlobalKey`ed `IndexedStack`, Original kept narrow (if 007 is in) per plan §1 and §3. `test/wide_shell_test.dart`.
  *Made when:* `flutter test test/wide_shell_test.dart test/shell_test.dart` passes.
- [ ] **T02 — `TwoColumns` and the Panel** · FR-2.a, FR-2.f · after T01 · agent: sonnet
  `lib/widgets.dart`: `TwoColumns` per plan §1 pseudocode; `lib/screens/panel.dart` per plan §3. Panel rows in `test/wide_screens_test.dart`.
  *Made when:* `flutter test test/wide_screens_test.dart test/panel_test.dart` passes.
- [ ] **T03 — Historial in two columns** · FR-2.b, FR-2.f · after T02 · agent: haiku
  `lib/screens/historial.dart` per plan §3. Historial rows in `test/wide_screens_test.dart`.
  *Made when:* `flutter test test/wide_screens_test.dart test/historial_test.dart` passes.
- [ ] **T04 — Compuerta in two columns** · FR-2.c, FR-2.f · after T02 · agent: haiku
  `lib/screens/compuerta.dart` per plan §3. Compuerta rows in `test/wide_screens_test.dart`.
  *Made when:* `flutter test test/wide_screens_test.dart test/compuerta_test.dart` passes.
- [ ] **T05 — Conexión in two columns; topic editor centred** · FR-2.d, FR-2.e, FR-2.f · after T02 · agent: haiku
  `lib/screens/conexion.dart` per plan §3; `lib/screens/topicos.dart` in a 480 px centred box. Rows in `test/wide_screens_test.dart`.
  *Made when:* `flutter test test/wide_screens_test.dart test/conexion_test.dart test/topicos_test.dart` passes.
- [ ] **T06 — Resizing keeps every screen's state** · FR-1.e · after T05 · agent: sonnet
  The FR-1.e case of plan §5 in `test/wide_shell_test.dart`; fix whatever loses state (the `GlobalKey`, a controller living below `TwoColumns`).
  *Made when:* `flutter test test/wide_shell_test.dart` passes and `flutter analyze` is clean.

— checkpoint: wide windows show the tab column and two-column screens; phones unchanged —

- [ ] **T07 — Pointing hand and Enter to connect** · FR-3.a, FR-3.b, FR-3.c · agent: sonnet
  `MouseRegion` in `_Hit` and the four bare detectors (plan §1); `onSubmitted` on the four Conexión fields. `test/pointer_keys_test.dart`.
  *Made when:* `flutter test test/pointer_keys_test.dart` passes and the full suite passes.
- [ ] **T08 — Visual pass** · FR-1.a, FR-1.c, FR-1.d, FR-2.a, FR-2.b, FR-2.c, FR-2.d · after T06, T07 · agent: main
  `flutter run -d web-server` in a browser at 1280×800, 1920×1080 and 390 px wide (responsive mode), and `flutter run -d windows` dragged across 900 px (the owner, no Windows host here). Screenshot each screen at 1280×800 and 390×844; hand them to the owner (next to wide artboards if Q4 chose them).
  *Made when:* §F logs the owner's OK on the screenshots, with the date.

## C. What could change

- [ ] **T09 — More terminal lines on a wide Conexión** · FR-2.d
  On a wide window [TERMINAL] sits beside [ESTADO] and [CONFIG] and is shorter than them with 10 lines (002 FR-5.i). Showing as many lines as fit the left column's height (up to the 50 kept) would use the space; it changes 002's copy rule for wide windows, so it needs a bullet first.
  *Made when:* a widget test at 1280×800 sees more than 10 log lines when 30 are held.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T06, T08 |
| FR-2 | T02, T03, T04, T05, T08, T09 |
| FR-3 | T07 |

Agent split: haiku T03–T05 · sonnet T01, T02, T06, T07 · main T08.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only` (plus 008's web build and browser-only tests, once its profile change is in).

## F. Log

(empty)

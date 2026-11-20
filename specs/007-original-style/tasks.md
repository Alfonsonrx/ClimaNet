# 007 — Original style · Tasks

Status: built · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, the original tokens (`git show original-style:lib/theme.dart`), the struck bullets'
plan at the tag (`git show original-style:specs/00N-*/plan.md`), and the *Original* artboard for UI.
Tests first, named `007 FR-n.x …`.

Standing warnings:
- Build after 001–006 are built in the Tech style; the original screens sit on their store.

## A. App (`lib/`, `test/`)

- [x] **T01 — Style setting** · FR-1.b, FR-1.e · agent: haiku
  `lib/persist.dart`: `Settings.style` (missing → tech); `lib/store.dart`: `setStyle`, `connectWith` keeps the style. Cases in `test/style_test.dart`.
  *Made when:* `flutter test test/style_test.dart test/persist_test.dart` passes.
- [x] **T02 — Original tokens, fonts and widgets** · FR-2.a · agent: sonnet
  Restore from the tag (plan D5): `lib/original/theme.dart` (`O`, `grotesk`, `inter`, `originalTheme()`), `lib/original/widgets.dart`, the Inter and Space Grotesk TTFs + OFL notices and their `pubspec.yaml` entries. Retarget the tag's widget tests to `test/original_widgets_test.dart` named `007 FR-2.a …`.
  *Made when:* `flutter test test/original_widgets_test.dart` passes and `ls assets/fonts/*.ttf | wc -l` prints 10.
- [x] **T03 — Shell switch** · FR-1.c, FR-1.d, FR-2.a · after T01, T02 · agent: sonnet
  `lib/main.dart` per plan §1 pseudocode (theme, screens, nav, top slot by style; `GlobalKey` Shell). Original screens are placeholders until T05–T08. Cases in `test/style_test.dart`.
  *Made when:* `flutter test test/style_test.dart` passes.
- [x] **T04 — Style choice on the Panel** · FR-1.a · after T03, T06 · agent: haiku
  The style box at the end of both Panels per plan §1 (spec D6), calling `store.setStyle`. Case in `test/style_test.dart`.
  *Made when:* `flutter test test/style_test.dart` passes.
- [x] **T05 — Original Conexión and topic editor** · FR-2.b, FR-2.f, FR-3.a, FR-3.b, FR-3.c, FR-3.d, FR-3.e, FR-3.f, FR-3.g, FR-3.h, FR-3.i · after T03 · agent: sonnet
  `lib/original/conexion.dart` from the tag's screen + "Editar" link; `lib/store.dart`: restore `topicValue`; `lib/original/topicos.dart` per plan §3. `test/original_conexion_test.dart` (the tag's 002 cases retargeted) and `test/original_topicos_test.dart`.
  *Made when:* `flutter test test/original_conexion_test.dart test/original_topicos_test.dart` passes.
- [x] **T06 — Original Panel** · FR-2.c · after T03 · agent: sonnet
  `lib/original/panel.dart` (+ `Sparkline`, ring, bar, gate card) per the tag's 003 and 004 plans §3. `test/original_panel_test.dart` with the tag's 003 cases for the struck bullets and 004 FR-7.a–b.
  *Made when:* `flutter test test/original_panel_test.dart` passes.
- [x] **T07 — Original Compuerta** · FR-2.d · after T03 · agent: sonnet
  `lib/original/compuerta.dart` (+ `GateArm` with the 700 ms overshoot rotation) per the tag's 004 plan §3. `test/original_compuerta_test.dart` with the tag's 004 cases for the struck bullets.
  *Made when:* `flutter test test/original_compuerta_test.dart` passes.
- [x] **T08 — Original Historial** · FR-2.e · after T03 · agent: sonnet
  `lib/original/historial.dart` (+ `AxisChart`) per the tag's 005 plan §3. `test/original_historial_test.dart` with the tag's 005 cases for the struck bullets.
  *Made when:* `flutter test test/original_historial_test.dart` passes.

— checkpoint: both styles selectable; every original screen works on the shared store —

- [x] **T09 — Visual pass of both styles** · FR-1.c, FR-1.d · after T04–T08 · agent: main
  On the Android emulator or Windows with a live connection: switch styles on each tab; screenshot the five original screens at 390×844 next to their artboards and fix differences. Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry naming FR-1.c and FR-1.d with who and when, and §F logs the owner's OK on the five screenshot pairs.

## C. What could change

- [ ] **T10 — Follow the system's light/dark setting** · FR-1.b
  Not asked; if operators want it, default to Original in light mode and Tech in dark mode until a style is picked.
  *Made when:* a test with `platformBrightness: light` and no saved style shows the Original style.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T03, T04, T09, T10 |
| FR-2 | T02, T03, T05, T06, T07, T08 |
| FR-3 | T05 |

Agent split: haiku T01, T04 · sonnet T02, T03, T05–T08 · main T09.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only`.

## F. Log

2026-11-19 · spec · Q1 answered by the owner: style choice at the end of the Panel (D6); T04 unblocked, now after T06
2026-11-20 · round 1 · base d7294fe, work tree clean · branch Alfonsonrx/spec-007 · commits per task (coordinator's instruction, overrides the profile's `ask`) · all tasks built by the main agent (no subagents, per the brief)
2026-11-20 · T01 · done · test/style_test.dart (FR-1.b, FR-1.e ×3); `AppStyle` enum in persist.dart, unknown value → tech
2026-11-20 · T02 · done · test/original_widgets_test.dart (8: 001 FR-1.c, FR-3.c, FR-4.d, FR-4.e, FR-5.a–c under 007 FR-2.a); the tag's `C`→`O`, `appTheme`→`originalTheme`; 001 FR-4.d/e as `oDash`, `oDec1`, `oWeekday` in original/theme.dart
2026-11-20 · T03 · done · style_test +3 (FR-1.c, FR-1.d, 007 FR-2.a 001 FR-2.a); `ClimaApp(store:)` rebuilds only on a style change; Shell keeps its State without a GlobalKey (same tree position), rebuilds the screen list in didUpdateWidget; nav is a builder param (default TermNav)
2026-11-20 · T05 · done · original_conexion_test (19: the tag's 001/002 cases under 007 FR-2.b, + 006 FR-1.b rename, FR-3.a, FR-2.f) and original_topicos_test (9: FR-3.b–i); `topicValue` returns null (screen shows `oDash`); editor fields 44 high instead of the artboard's 34/40 so 001 FR-3.c holds (rows 52) — for the T09 visual pass; wired as tab 3 of the original screens in main.dart
2026-11-20 · T06 · done · original_panel_test (22: the tag's 003 cases for FR-1.e, 1.g, 2.a–c, 3.b–e, 4.b–c, 5.b–d, + 3.a/4.a/5.a; 004 FR-7.a–b and the Panel half of FR-2.a, d–h; shared 004 FR-3.c; 001 FR-3.c); `Sparkline` + `sparkPoints` and `oGateText`/`oAngleText` in original/; Mín/Máx show "—" before data; wired as tab 0 in main.dart
2026-11-20 · T04 · done · style_test +1 (FR-1.a, both Panels: last box, tap → setStyle); Tech `[06] ESTILO` box in screens/panel.dart, Original "Estilo" card in original/panel.dart
2026-11-20 · T07 · done · original_compuerta_test (11: the tag's 004 cases for FR-1.c, 1.g, 2.a, 2.d, 2.f, 2.h, 4.a, 4.e, 5.a–e, 6.a–d; shared 004 FR-3.c, FR-4.b; 001 FR-3.c); `GateArm` in original/widgets.dart; event title/detail derived in the screen from the shared `GateEvent` (time `HH:MM:SS`→`HH:MM`, `dist=Ncm`→"Objeto a N cm", set topic from the current topic set) so store.dart stays untouched; wired as tab 2
2026-11-20 · T08 · done · original_historial_test (9: the tag's 005 cases for FR-2.a, 2.d–h, + shared 2.b–c, chart semantics, 001 FR-3.c); `AxisChart` in original/widgets.dart; x labels built in the screen (the shared query's labels are Tech copy); Mín/Promedio/Máx use the shared stats (005 D6); "Sin datos suficientes" below 2 points as 005 FR-2.g was written (Tech draws from 1, 005 D8); wired as tab 1
2026-11-20 · round 1 · T01–T08 · sdd_check 0 findings, analyze clean, tests +322 −1: the one failure is shell_test `001 FR-1.d only JetBrains Mono is bundled` (asserts no Inter/Space Grotesk, which T02 restores per FR-2.a), asked to the owner via the coordinator, untouched · floor: no test edited, deleted or skipped, no suppression · review: hero value lost half its width to a Spacer, umbral was listed SUB on the original Conexión, both fixed · plan deviations kept: no GlobalKey on the Shell (its State survives at the same tree position, FR-1.d test proves it), `topicValue` returns null instead of a dash, original event copy derived in the screen from the shared `GateEvent` · proposed D7 (field height), D8 (Historial < 2 points) for the owner
2026-11-20 · T09 · in progress · live switch checked on the emulator (spec §10 "Taken while building": FR-1.c–e). Screenshots of the five original screens at 390×844 taken; fixed from them: "Restaurar" wrapped to two lines (button padding 8), "Aperturas de compuerta" cut off in its tile (label scales down to fit). Open for the owner: the artboards are not in the repo, so the side-by-side needs them; the raised `GateArm` is clipped by its 116 px box (the tag's plan gives a 232 px arm raised 72°, 220 px tall), to fix against the artboard; D7 field height. Done when the owner OKs the five pairs
2026-11-20 · owner · answers via the coordinator: (1) narrow shell_test "001 FR-1.d" to JetBrains Mono in 3 weights as the Tech default (drop the no-Inter, no-Space-Grotesk and exactly-3-files asserts); (2) D8 accepted, the original charts follow 005 D8; (3) visual pass OK'd, D7 confirmed, clipped `GateArm` accepted · recorded in spec §10
2026-11-20 · D8 · done · original_historial_test: the "fewer than 2 points" case replaced by "005 D8 one known slot draws from its position to the right edge" and "005 D8 only a range with no points shows …" (failed first, then passed); `AxisChart` paints a single point as a line to the right edge
2026-11-20 · T09 · done · owner OK'd the five screenshot pairs; spec §10 "Taken while building" names FR-1.c–e

# 003 — Live panel · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, 001 plan §2 tokens, and `Main.dc.html` for UI. Tests first, named `003 FR-n.x …`.

Standing warnings:
- Needs `002-mqtt-connection` T01 (store) built; the live check needs 002 through its checkpoint.

## A. App (`lib/`, `test/`)

- [ ] **T01 — Store: readings** · FR-1.a, FR-1.b, FR-1.c, FR-1.d, FR-1.e, FR-3.b, FR-3.c, FR-4.c, FR-5.d · agent: sonnet
  `lib/store.dart`: fields, `registerReadings()` and getters per plan §1. `test/store_readings_test.dart` with the matching plan §5 rows.
  *Made when:* `flutter test test/store_readings_test.dart` passes.
- [ ] **T02 — Sparkline painter** · FR-3.d, FR-3.e · agent: sonnet
  `lib/widgets.dart`: `Sparkline` per plan §1. `test/sparkline_test.dart`.
  *Made when:* `flutter test test/sparkline_test.dart` passes.
- [ ] **T03 — Panel screen** · FR-1.e, FR-1.f, FR-1.g, FR-2.a, FR-2.b, FR-2.c, FR-3.a, FR-3.c, FR-3.d, FR-4.a, FR-4.b, FR-5.a, FR-5.b, FR-5.c · after T01, T02 · agent: sonnet
  `lib/screens/panel.dart` per plan §3 and the artboard; `lib/main.dart`: `registerReadings()`, tab 0 → `PanelScreen`. `test/panel_test.dart` with the matching plan §5 rows.
  *Made when:* `flutter test test/panel_test.dart` passes.

— checkpoint: Panel shows live readings —

- [ ] **T04 — Live check and visual pass** · FR-1.a, FR-1.b, FR-1.c, FR-2.b · after T03 · agent: main
  `mosquitto_pub -h broker.hivemq.com -t climanet/temperatura -m 24.6` (and humedad, distancia) with the app running on Windows; watch the Panel; screenshot at 390×844 next to the artboard and fix differences. Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry naming FR-1.a–c and FR-2.b with who and when, and §F logs the owner's OK on the screenshot pair.

## C. What could change

- [ ] **T05 — Station name as a setting** · FR-2.a
  Not needed now (spec D4); if the station is ever renamed: add a "Nombre de la estación" field on Conexión, saved with the settings.
  *Made when:* changing the field changes the Panel header after a restart.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T03, T04 |
| FR-2 | T03, T04, T05 |
| FR-3 | T01, T02, T03 |
| FR-4 | T01, T03 |
| FR-5 | T01, T03 |

Agent split: sonnet T01–T03 · main T04.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only`.

## F. Log

(empty)

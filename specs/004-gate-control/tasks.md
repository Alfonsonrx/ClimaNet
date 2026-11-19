# 004 — Gate control · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, 001 plan §2 tokens, and `Compuerta.dc.html` / `Main.dc.html` for UI. Tests first,
named `004 FR-n.x …`.

Standing warnings:
- The firmware must handle `climanet/compuerta/set`, `/umbral` and `/modo` before T06 (spec D7, D8).
- Needs `003-live-panel` T01 and T03 built (store readings, Panel slot).

## A. App (`lib/`, `test/`)

- [ ] **T01 — Store: gate state, mode, command, opening distance** · FR-1.a, FR-1.b, FR-1.e, FR-1.f, FR-2.a, FR-2.b, FR-2.c, FR-3.a, FR-3.b, FR-4.b, FR-4.c, FR-4.d · agent: sonnet
  `lib/store.dart`: fields, `registerGate()`, `selectMode`, `toggleGate`, `setThreshold` per plan §1–§3. `test/store_gate_test.dart` with the matching plan §5 rows.
  *Made when:* `flutter test test/store_gate_test.dart` passes.
- [ ] **T02 — Store: activity events** · FR-5.a, FR-5.b, FR-5.c · after T01 · agent: haiku
  `lib/store.dart`: event recording per plan §1 pseudocode, cap 20, `onGateOpened` hook list. Add the FR-5.a–c rows to `test/store_gate_test.dart`.
  *Made when:* `flutter test test/store_gate_test.dart` passes.
- [ ] **T03 — Gate arm illustration** · FR-6.c, FR-6.d · agent: sonnet
  `lib/widgets.dart`: `GateArm(open)` per plan §3 and D1. `test/gate_arm_test.dart`.
  *Made when:* `flutter test test/gate_arm_test.dart` passes.
- [ ] **T04 — Compuerta tab** · FR-1.c, FR-1.g, FR-2.a, FR-2.d, FR-2.e, FR-2.f, FR-2.h, FR-4.a, FR-4.e, FR-5.d, FR-5.e, FR-6.a, FR-6.b · after T02, T03 · agent: sonnet
  `lib/screens/compuerta.dart` per plan §3 and the artboard; `lib/main.dart`: `registerGate()`, tab 2 → `CompuertaScreen`. `test/compuerta_test.dart`.
  *Made when:* `flutter test test/compuerta_test.dart` passes.
- [ ] **T05 — Panel gate card** · FR-1.g, FR-2.d, FR-2.e, FR-2.f, FR-2.g, FR-2.h, FR-7.a, FR-7.b · after T01 · agent: sonnet
  `lib/screens/panel.dart`: `GateCard` per plan §3 in 003's slot. `test/gate_card_test.dart`.
  *Made when:* `flutter test test/gate_card_test.dart` passes.

— checkpoint: gate fully controllable from the app against a faked station —

- [ ] **T06 — Live check and visual pass** · FR-1.a, FR-1.e, FR-2.b, FR-2.c, FR-3.a, FR-4.b, FR-4.c · after T04, T05 · agent: main
  With `mosquitto_sub -v -h broker.hivemq.com -t 'climanet/#'`: switch mode, tap the action button, release the slider and watch the subscriber; `mosquitto_pub -r` on `modo` and `umbral`, `abierta`/`cerrada` on `climanet/estado` and an angle on `climanet/angulo`, and watch the app. Screenshot both screens at 390×844 next to the artboards and fix differences. Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry naming the bullets above with who and when, and §F logs the owner's OK on the screenshot pairs.

## C. What could change

- [ ] **T07 — Persist activity events** · FR-5.d
  Events vanish on restart (spec D4). If operators ask "why did it open last night", store the last 20 next to 005's history file.
  *Made when:* a test reloads a store and finds the earlier events.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T04, T06 |
| FR-2 | T01, T04, T05, T06 |
| FR-3 | T01, T06 |
| FR-4 | T01, T04, T06 |
| FR-5 | T02, T04, T07 |
| FR-6 | T03, T04 |
| FR-7 | T05 |

Agent split: haiku T02 · sonnet T01, T03–T05 · main T06.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only`.

## F. Log

(empty)

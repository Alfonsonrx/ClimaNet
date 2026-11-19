# 005 — History · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, 001 plan §2 tokens, and `Historial.dc.html` for UI. Tests first, named `005 FR-n.x …`.

Standing warnings:
- T02 needs `004-gate-control` T02 (`onGateOpened` hook); T04 needs only `001-foundation`.

## A. App (`lib/`, `test/`)

- [ ] **T01 — History buckets and query** · FR-1.a, FR-1.b, FR-1.c, FR-1.d, FR-2.b, FR-2.c, FR-2.d, FR-2.e, FR-2.f, FR-2.h · agent: sonnet
  `lib/history.dart` per plan §1 pseudocode and §2. `test/history_test.dart` with the matching plan §5 rows.
  *Made when:* `flutter test test/history_test.dart` passes.
- [ ] **T02 — Store hook** · FR-1.a, FR-1.b, FR-1.c · after T01 · agent: haiku
  `lib/store.dart`: `history` field, count in `onMessage`, add in the temperatura/humedad handlers, register on `onGateOpened`. Add the FR-1.a–c rows (through `onMessage`) to `test/history_test.dart`.
  *Made when:* `flutter test test/history_test.dart` passes.
- [ ] **T03 — History persistence** · FR-1.d, FR-1.e · after T01 · agent: haiku
  `lib/persist.dart`: `loadHistory`, `saveHistory` per plan §1 and D4. `test/persist_history_test.dart`.
  *Made when:* `flutter test test/persist_history_test.dart` passes.
- [ ] **T04 — Axis chart painter** · FR-2.c, FR-2.e, FR-2.g · agent: sonnet
  `lib/widgets.dart`: `AxisChart` per plan §1. `test/axis_chart_test.dart`.
  *Made when:* `flutter test test/axis_chart_test.dart` passes.
- [ ] **T05 — Historial tab** · FR-2.a, FR-2.b, FR-2.d, FR-2.f, FR-2.g, FR-2.h · after T01, T04 · agent: sonnet
  `lib/screens/historial.dart` per plan §3 and the artboard. `test/historial_test.dart`.
  *Made when:* `flutter test test/historial_test.dart` passes.
- [ ] **T06 — App wiring** · FR-1.e · after T02, T03, T05 · agent: main
  `lib/main.dart`: load history at start, minute save timer, save on pause/detach, tab 1 → `HistorialScreen`.
  *Made when:* `flutter run -d windows`, receive readings for 3 minutes, close and reopen: "Última hora" still shows those points.

— checkpoint: history recorded, survives restarts, Historial tab works —

- [ ] **T07 — Live check and visual pass** · FR-1.e · after T06 · agent: main
  An hour of live data (or `mosquitto_pub` in a loop), restart, check all three ranges; screenshot at 390×844 next to the artboard and fix differences. Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry for FR-1.e with who and when, and §F logs the owner's OK on the screenshot pair.

## C. What could change

- [ ] **T08 — History from the station or a server** · FR-1.a
  Not planned (spec D4); if the station or a server can serve history, replace local recording with that source.
  *Made when:* the 24 h chart shows data for hours the app was closed.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T02, T03, T06, T07, T08 |
| FR-2 | T01, T04, T05 |

Agent split: haiku T02, T03 · sonnet T01, T04, T05 · main T06, T07.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only`.

## F. Log

(empty)

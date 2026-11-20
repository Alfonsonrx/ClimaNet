# 005 — History · Tasks

Status: built · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, 001 plan §2 tokens, and `Tech-Historial.dc.html` for UI. Tests first, named `005 FR-n.x …`.

Standing warnings:
- T02 needs `004-gate-control` T02 (`onGateOpened` hook); T04 needs only `001-foundation` (Tech widgets, 001 T11).
- Revised 2026-11-19 for the *Tech / ASCII* style (spec D5); nothing had been built.

## A. App (`lib/`, `test/`)

- [x] **T01 — History buckets and query** · FR-1.a, FR-1.b, FR-1.c, FR-1.d, FR-2.b, FR-2.c, FR-2.l, FR-2.p · agent: sonnet
  `lib/history.dart`: `History` per plan §1 pseudocode and §2. `test/history_test.dart` with the matching plan §5 rows.
  *Made when:* `flutter test test/history_test.dart` passes.
- [x] **T02 — Store hook** · FR-1.a, FR-1.b, FR-1.c · after T01 · agent: haiku
  `lib/store.dart`: `history` field, count in `onMessage`, add in the temperatura/humedad handlers, register on `onGateOpened`. Add the FR-1.a–c rows (through `onMessage`) to `test/history_test.dart`.
  *Made when:* `flutter test test/history_test.dart` passes.
- [x] **T03 — History persistence** · FR-1.d, FR-1.e · after T01 · agent: haiku
  `lib/persist.dart`: `loadHistory`, `saveHistory` per plan §1 and D4. `test/persist_history_test.dart`.
  *Made when:* `flutter test test/persist_history_test.dart` passes.
- [x] **T04 — Text charts and table** · FR-2.c, FR-2.k, FR-2.m, FR-2.n, FR-2.o · agent: sonnet
  `lib/history.dart`: `textChart`, `axisLines`, `statsTable` per plan §1 pseudocode and D6. `test/text_chart_test.dart`.
  *Made when:* `flutter test test/text_chart_test.dart` passes.
- [x] **T05 — Historial tab** · FR-2.i, FR-2.j, FR-2.k, FR-2.l, FR-2.n, FR-2.o, FR-2.p · after T01, T04 · agent: sonnet
  `lib/screens/historial.dart` per plan §3 and the artboard. `test/historial_test.dart`.
  *Made when:* `flutter test test/historial_test.dart` passes.
- [x] **T06 — App wiring** · FR-1.e · after T02, T03, T05 · agent: main
  `lib/main.dart`: load history at start, minute save timer, save on pause/detach, tab 1 → `HistorialScreen`.
  *Made when:* on the Android emulator or Windows, receive readings for 3 minutes, close and reopen: "1H" still shows those points.

— checkpoint: history recorded, survives restarts, Historial tab works —

- [x] **T07 — Live check and visual pass** · FR-1.e · after T06 · agent: main
  An hour of live data (or a publish loop from a second MQTT client), restart, check all three ranges; screenshot at 390×844 next to `Tech-Historial.dc.html` and fix differences. Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry for FR-1.e with who and when, and §F logs the owner's OK on the screenshot pair.

## C. What could change

- [ ] **T08 — History from the station or a server** · FR-1.a
  Not planned (spec D4); if the station or a server can serve history, replace local recording with that source.
  *Made when:* the 24H chart shows data for hours the app was closed.

- [x] **T09 — Don't stretch the first reading back over empty slots** · FR-2.c
  Found in T06 on device: with 5 minutes of data, 1H draws a full-width bar from "-60m", because plan D6 fills leading and trailing empty slots with the nearest value. The chart reads as an hour of data. Option: leave columns before the first known slot and after the last one blank. FR-2.c only says to join neighbouring points. Needs the owner's call (it changes plan D6).
  *Made when:* a `text_chart_test` case with only the last 2 slots known shows blank columns on the left.

- [x] **T10 — Draw a chart from one known slot** · FR-2.o
  Found on the owner's phone: 1H and 7D showed "-- sin datos suficientes" while 24H drew, because every reading of the last hour sat in one 5-min slot and every reading of the week in today's slot; `textChart` needed 2 known slots. Owner's decision, 2026-11-20: only a range with no points shows the message. With D7, one known slot draws from its position to the right edge.
  *Made when:* `flutter test test/text_chart_test.dart test/history_test.dart test/historial_test.dart` passes with a one-slot case in each.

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

2026-11-19 · revision · Tech / ASCII style (spec D5), before any build: FR-2.a, FR-2.d–h struck; added FR-2.i–p (bracketed ranges, 36×7 text column chart, terminal axis labels, y axis lo = ⌊min − 1⌋, MÍN/PROM/MÁX table, counts line); plan and tasks revised (`AxisChart` painter → `textChart`, D6 interpolation). Before: 0 findings, 13 bullets; after: 15 live bullets (6 struck)
2026-11-20 · round 1 base · a0ea4e7 (004 round 1 closed), work tree clean, branch Alfonsonrx/specs-004-005; 192 tests passing; sdd_check 0 findings, no open questions
2026-11-20 · T01 · done · test/history_test.dart 10 tests (FR-1.a–e, FR-2.b–c, l, n, p), failed to compile before lib/history.dart existed; `History` on a `SplayTreeMap` of UTC minutes, `query` walks the slot bounds (local time) once; stats are min/max of minute averages and the true average of the readings (the spec's "range's readings"; buckets keep no single readings); `fromJson` returns null on any malformed row
2026-11-20 · T02 · done · history_test +4 through `onMessage` (FR-1.a–c, store takes a restored history for FR-1.e), failed to compile before (no `history`); `ClimaStore(history:)` optional, the constructor registers on `onGateOpened`, every message counts, accepted temp/hum are added
2026-11-20 · T03 · done · test/persist_history_test.dart 4 tests (FR-1.d–e + the §5 size rule: a week at one reading every 5 s < 1 MB), failed to compile before; `loadHistory` empty on missing/corrupt, `saveHistory(dir, h, [now])` prunes then writes `history.json.tmp` and renames
2026-11-20 · T04 · done · test/text_chart_test.dart 8 tests (FR-2.c, k ×3, l, m, n, o), failed to compile before; `textChart` (gap interpolation, linear resample to 36, eighths with a 1/8 floor, y labels padded left to 5), `axisLines` (ticks at round(i·35/(k−1)), first label left, last right, others centred), `statsTable` ("--" cells for no data). Note: no column can reach hi, since hi = ⌈max + 0.5⌉ > max, so plan §5's "a column at hi tops with █ in row 6" became a check of the max column's height (43/56 for 23.1 on 20–24)
2026-11-20 · T05 · done · test/historial_test.dart 8 tests (FR-2.i–l, n, o, p ×2), failed to compile before; `HistorialScreen` (stateful range, re-queries on each store notification per plan D5), charts and table in `FittedBox` scale-down like 003's charts; Segmented stays at its 44 px height (plan said 40 high, 44 hit; one widget height for all segmented controls)
2026-11-20 · round 1 · T01–T06 · gates green: sdd_check 0 findings (004 and 005), every T01–T05 bullet cited; `flutter analyze` clean; `flutter test` +226 all passed (+34). Floor: no test deleted, skipped or weakened; no suppressions or stubs. Review: does what the bullets say; the stats basis differs from plan §1 → proposed spec §10 D6. T06 code is in (load at start, 1 min save timer, save on pause/detach, tab 1) but its *Made when:* (on a device) is not run yet: emulator-5554 is shared and had ClimaNet in the foreground (other workspace or owner), and a second read-only instance is refused because the running one was not started read-only. Proxy instead: throwaway test with the real `MqttLink` against broker.hivemq.com under a random prefix: 5 temp/hum readings and estado toggles from a second client, `saveHistory`, a new store from `loadHistory` → 1H has the points, 15 messages, 2 openings; test deleted. Commits: per task (coordinator)
2026-11-20 · T06 · done · on emulator-5554 (owner's OK via the coordinator) with a random topic prefix in `topics.json`: a second client published temp/hum/dist every 5 s for 3.5 min plus estado toggles; Home (save on pause), force-stop, relaunch → Historial "rx_msgs 121 │ aperturas 2", [RESUMEN] 23.1/23.7/23.9° and 64/65/66 %. 1H showed "-- sin datos suficientes" while all the data sat in one 5-min slot (FR-2.o as written); after the next slot boundary it drew both charts. Found: leading empty slots are drawn at the first value → §C T09. Device restored after: `topics.json` and the test `history.json` removed, `settings.json` byte-identical to the backup; the app on the device is now this branch's debug build
2026-11-20 · T09 · done · owner's decision (spec D7): columns before the first reading stay blank. text_chart_test +1 (12 slots, last 2 known → columns 0–31 blank, 32–35 drawn, y labels from the readings), failed first (blank started at 0, not 32). The FR-2.c edge assertion now checks the trailing column only (the old leading half encoded the replaced rule). Plan D6 and the pseudocode are updated. analyze clean, flutter test +227 all passed, sdd_check 0 findings
2026-11-20 · T07 · done · visual pass OK by the owner (Alfonsonrx), relayed by the coordinator; the live check is recorded under spec §10 "Taken while building"
2026-11-20 · round 2 · T07, T09 · gates green: sdd_check 0 findings (status now built, every bullet cited); `flutter analyze` clean; `flutter test` +227 all passed. Floor: the T09 change to the FR-2.c edge assertion came from the owner's decision (D7), nothing else changed. Reconciled: D7 now records the owner's choice to keep trailing slots at the last value; §10 "Taken while building" added; Status draft → built (only §C T08 remains, optional)
2026-11-20 · T10 · done · owner's decision (spec D8): `textChart` returns null only with no points (history.dart:164 `known.isEmpty`). Tests first, each failed for the right reason before the fix: text_chart_test FR-2.o `[null, 22.0, null]` now draws with columns 0–17 blank (the old "→ null" assertion encoded the replaced rule; all-null and empty still → null) and +1 (12 slots, only the last known → only column 35); history_test +1 (readings in the last 5 min → 1H and 7D each 1 known slot); historial_test +1 (same data → 24H, 1H, 7D draw both charts, no "sin datos"). FR-2.o, plan §1 pseudocode, plan §5 row and the `textChart` doc comment now say "no points". Base main a7b40c5, branch Alfonsonrx/005-one-point-charts

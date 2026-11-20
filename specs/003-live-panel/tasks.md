# 003 — Live panel · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, 001 plan §2 tokens, and `Tech-Panel.dc.html` for UI. Tests first, named `003 FR-n.x …`.

Standing warnings:
- Needs `002-mqtt-connection` T01 (store) and T09 (log) built, and 001's Tech widgets (001 T11); the live check needs 002 through its checkpoint.
- Rewritten 2026-11-19 for the *Tech / ASCII* style (spec D6); nothing had been built.

## A. App (`lib/`, `test/`)

- [x] **T01 — Store: readings** · FR-1.a, FR-1.b, FR-1.c, FR-1.d, FR-1.f, FR-1.h · agent: sonnet
  `lib/store.dart`: fields, `lastMessageAt`, `registerReadings()` per plan §1. `test/store_readings_test.dart` with the matching plan §5 rows.
  *Made when:* `flutter test test/store_readings_test.dart` passes.
- [x] **T02 — Labels and text charts** · FR-3.e, FR-3.f, FR-3.g, FR-3.h, FR-3.i, FR-4.d, FR-4.e, FR-5.e, FR-5.f, FR-5.g · agent: sonnet
  `lib/readings.dart`: the pure functions of plan §1 and its pseudocode. `test/readings_test.dart` with the matching plan §5 rows.
  *Made when:* `flutter test test/readings_test.dart` passes.
- [x] **T03 — Panel screen** · FR-1.f, FR-1.h, FR-1.i, FR-1.j, FR-1.k, FR-2.d, FR-3.a, FR-3.e, FR-3.g, FR-3.h, FR-3.j, FR-4.a, FR-4.d, FR-5.a, FR-5.e, FR-5.g, FR-6.a, FR-6.b · after T01, T02 · agent: sonnet
  `lib/screens/panel.dart` per plan §3 and the artboard (with an empty `gateBox` slot); `lib/main.dart`: `registerReadings()`, tab 0 → `PanelScreen`. `test/panel_test.dart` with the matching plan §5 rows.
  *Made when:* `flutter test test/panel_test.dart` passes.

— checkpoint: Panel shows live readings —

- [ ] **T04 — Live check and visual pass** · FR-1.a, FR-1.b, FR-1.c · after T03 · agent: main
  Publish `24.6` on `climanet/temperatura` (and humedad, distancia) from a second MQTT client with the app running (Android emulator or Windows); watch the Panel and its RX_LOG; screenshot at 390×844 next to `Tech-Panel.dc.html` and fix differences. Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry naming FR-1.a–c with who and when, and §F logs the owner's OK on the screenshot pair.

## C. What could change

- [ ] **T05 — Station name as a setting** · FR-2.d
  Not needed now (spec D4); if the station is ever renamed: add a "estación" field on Conexión, saved with the settings, and use it in the top bar's "@arica" (002 FR-6.a).
  *Made when:* changing the field changes the top bar after a restart.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T03, T04 |
| FR-2 | T03, T05 |
| FR-3 | T02, T03 |
| FR-4 | T02, T03 |
| FR-5 | T02, T03 |
| FR-6 | T03 |

Agent split: sonnet T01–T03 · main T04.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only`.

## F. Log

2026-11-19 · revision · Tech / ASCII style (spec D6), before any build: FR-1.e, FR-1.g, FR-2.a–c, FR-3.b–d, FR-4.b–c, FR-5.b–d struck; added FR-1.h–k, FR-2.d, FR-3.f–j, FR-4.d–e, FR-5.e–g, FR-6 (RX_LOG); plan and tasks rewritten (pure `readings.dart`). Before: 0 findings, 22 bullets; after: 26 live bullets (13 struck)
2026-11-20 · round 1 base · git `35fbac4`, work tree clean; 67 tests passing; sdd_check 0 findings, no open questions. 006 is not built yet, so the 3 reading topics are registered by their default names; 006 T03 switches them to keys (006 tasks standing warning). T01 and T02 run in parallel (disjoint files)
2026-11-20 · T01 · done · test/store_readings_test.dart 8 tests (FR-1.a–d, f, h + lastHour trim and topic order), all failed on stubs; readings parsed with `double.tryParse(trim)`, NaN/±∞ rejected; `lastMessageAt` on every message; `lastHour` keeps ≤ 60 min (sonnet)
2026-11-20 · T02 · done · test/readings_test.dart 10 tests (FR-3.e–i, FR-4.d–e, FR-5.e–g), all failed on stubs; pure `lib/readings.dart` (dart:math only); `deltaText(-0.0)` prints "+0.0", a tiny negative such as -0.04 prints "-0.0" (sign follows the unrounded value) (sonnet)
2026-11-20 · T03 · done · test/panel_test.dart 14 tests (FR-1.f, h–k, FR-2.d, FR-3.a, e, g, h, j, FR-4.a, d, FR-5.a, e, g, FR-6.a–b, gateBox slot, 001 FR-3.c); 13 failed on the stub; `PanelScreen` with a `gateBox` slot for 004; main registers the readings and shows the Panel on tab 0. Deviations: temperature value and sparkline in `FittedBox` (the test font is wider); `_Dashed` copied from conexion.dart. Test names gained the spec number before every extra ID so sdd_check counts them (main) (sonnet)
2026-11-20 · round 1 · T01–T03 · gates green: sdd_check 0 findings, every T01–T03 bullet cited (FR-1.a–c's live check is T04); `flutter analyze` clean; `flutter test` +99 all passed. Floor: no test deleted, skipped or weakened (all tests new); no suppressions or stubs. Review: does what the bullets say; notes, no task: the hour window only rolls when a message arrives (the station publishes every few seconds), and Δ takes its sign from the unrounded value. Reconciled: no FR or plan change. Checkpoint: no device attached (emulator not running); proxy = throwaway widget test against broker.hivemq.com — 31.7 / 12.3 / 7 published from a second client reached the store and the Panel ("31.7", "> seco", "! OBJETO CERCA"), deleted after. Owner's on-device look pending. Commits: none yet (profile: ask)

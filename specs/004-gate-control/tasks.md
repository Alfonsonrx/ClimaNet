# 004 — Gate control · Tasks

Status: built · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, 001 plan §2 tokens, and `Tech-Compuerta.dc.html` / `Tech-Panel.dc.html` for UI.
Tests first, named `004 FR-n.x …`.

Standing warnings:
- The firmware must handle `climanet/compuerta/set`, `/umbral` and `/modo` before T06 (spec D7, D8).
- Needs `003-live-panel` T01 and T03 built (store readings, Panel `gateBox` slot).
- Rewritten 2026-11-19 for the *Tech / ASCII* style (spec D9); nothing had been built.

## A. App (`lib/`, `test/`)

- [x] **T01 — Store: gate state, mode, command, opening distance** · FR-1.a, FR-1.b, FR-1.e, FR-1.f, FR-2.b, FR-2.c, FR-2.i, FR-3.a, FR-3.b, FR-4.b, FR-4.c, FR-4.d, FR-4.f · agent: sonnet
  `lib/store.dart`: fields, `registerGate()`, `selectMode`, `toggleGate`, `setThreshold`, `nudgeThreshold` per plan §1–§3. `test/store_gate_test.dart` with the matching plan §5 rows.
  *Made when:* `flutter test test/store_gate_test.dart` passes.
- [x] **T02 — Store: event log** · FR-5.f, FR-5.g, FR-5.h · after T01 · agent: haiku
  `lib/store.dart`: event recording per plan §1 pseudocode, cap 20, `onGateOpened` hook list. Add the FR-5.f–h rows to `test/store_gate_test.dart`.
  *Made when:* `flutter test test/store_gate_test.dart` passes.
- [x] **T03 — Gate texts and drawings** · FR-1.h, FR-1.i, FR-2.j, FR-2.k, FR-2.l, FR-4.h, FR-6.g · agent: haiku
  `lib/gate.dart`: the pure functions of plan §1 with the exact strings of plan §3. `test/gate_test.dart`.
  *Made when:* `flutter test test/gate_test.dart` passes.
- [x] **T04 — Compuerta tab** · FR-1.h, FR-1.i, FR-2.e, FR-2.i, FR-2.j, FR-2.k, FR-2.m, FR-4.a, FR-4.f, FR-4.g, FR-4.h, FR-5.i, FR-5.j, FR-6.e, FR-6.f, FR-6.g · after T02, T03 · agent: sonnet
  `lib/screens/compuerta.dart` per plan §3 and the artboard; `lib/main.dart`: `registerGate()`, tab 2 → `CompuertaScreen`. `test/compuerta_test.dart`.
  *Made when:* `flutter test test/compuerta_test.dart` passes.
- [x] **T05 — Panel gate box** · FR-2.e, FR-2.j, FR-2.k, FR-2.l, FR-2.m, FR-7.c, FR-7.d · after T01, T03 · agent: sonnet
  `lib/screens/panel.dart`: `GateBox` per plan §3, passed as the Panel's `gateBox` in `lib/main.dart`. `test/gate_box_test.dart`.
  *Made when:* `flutter test test/gate_box_test.dart` passes.

— checkpoint: gate fully controllable from the app against a faked station —

- [x] **T06 — Live check and visual pass** · FR-1.a, FR-1.e, FR-2.b, FR-2.c, FR-3.a, FR-4.b, FR-4.c, FR-4.f · after T04, T05 · agent: main
  With a second MQTT client subscribed to `climanet/#`: switch mode, tap the action button, release the slider, tap "[-]"/"[+]" and watch the subscriber; publish retained `modo` and `umbral`, `abierta`/`cerrada` on `climanet/estado` and an angle on `climanet/angulo`, and watch the app. Screenshot both screens at 390×844 next to the Tech artboards and fix differences. Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry naming the bullets above with who and when, and §F logs the owner's OK on the screenshot pairs.

## C. What could change

- [ ] **T07 — Persist gate events** · FR-5.i
  Events vanish on restart (spec D4). If operators ask "why did it open last night", store the last 20 next to 005's history file.
  *Made when:* a test reloads a store and finds the earlier events.
- [x] **T08 — Accept the firmware's Abierto/Cerrado** · FR-1.j
  Bug from the owner, 2026-11-20: the station publishes `Abierto`/`Cerrado`, the app only took `abierta`/`cerrada` (spec D11). `lib/store.dart` estado handler; `test/store_gate_test.dart`.
  *Made when:* `flutter test test/store_gate_test.dart` passes.
- [x] **T09 — Station sketch handles modo, set, umbral** · FR-2.b, FR-3.a, FR-4.b
  The firmware side of D7/D8 (spec D12): `sketch_nov20a/sketch_nov20a.ino` subscribes to the three gate topics, retained `angulo`/`estado`, credentials in a gitignored `secrets.h`.
  *Made when:* the sketch compiles for NodeMCU 1.0 with the ESP8266 core and no credential is in the staged diff.
- [x] **T10 — "! sin respuesta" after a gate command** · FR-3.c, FR-3.d
  Owner, 2026-11-20 (spec D13): the app gave no sign when the board ignored `set`. `lib/store.dart` (timer in `toggleGate`, cleared in the estado handler), `lib/screens/panel.dart`, `lib/screens/compuerta.dart`; `test/store_gate_test.dart`, `test/gate_box_test.dart`, `test/compuerta_test.dart`.
  *Made when:* `flutter test test/store_gate_test.dart test/gate_box_test.dart test/compuerta_test.dart` passes.
- [x] **T11 — Station reads MQTT continuously** · FR-2.b, FR-3.a
  Owner, 2026-11-20: with the T09 sketch flashed, the gate still moved by itself in MANUAL. `sketch_nov20a/sketch_nov20a.ino`: `atenderMqtt(ms)` calls `client.loop()` every 10 ms; used in place of `delay(2000)` and for 1.5 s after each connect, before the distance rule.
  *Made when:* the sketch compiles for NodeMCU 1.0 with the ESP8266 core.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T03, T04, T06, T08 |
| FR-2 | T01, T03, T04, T05, T06, T09, T11 |
| FR-3 | T01, T06, T09, T10, T11 |
| FR-4 | T01, T03, T04, T06, T09 |
| FR-5 | T02, T04, T07 |
| FR-6 | T03, T04 |
| FR-7 | T05 |

Agent split: haiku T02, T03 · sonnet T01, T04, T05 · main T06.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only`.

## F. Log

2026-11-19 · revision · Tech / ASCII style (spec D9), before any build: FR-1.c, FR-1.g, FR-2.a, FR-2.d, FR-2.f–h, FR-4.e, FR-5.a–e, FR-6.a–d, FR-7.a–b struck; added FR-1.h–i, FR-2.i–m, FR-4.f–h, FR-5.f–j, FR-6.e–g, FR-7.c–d; plan and tasks rewritten (pure `gate.dart`, transparent slider over the text scale, D5–D7). Before: 0 findings, 32 live bullets (1 struck); after: 33 live bullets (20 struck)
2026-11-20 · round 1 base · 6f8f87b, work tree clean, branch Alfonsonrx/specs-004-005 · baseline: analyze clean, 143 tests pass (Flutter 3.44.9 via fvm)
2026-11-20 · T01 · done · test/store_gate_test.dart 15 tests (FR-1.a–b,e–f, FR-2.b–c,i, FR-3.a–b, FR-4.b–d,f), failed to compile before the code (no GateMode/registerGate); `registerGate()` registers estado, angulo, modo (retained), set, umbral (retained, subscribed via `dir: sub` so the editor still lists it under PUB); `selectMode` also selects locally while connected; modo payload trimmed and case-folded like estado
2026-11-20 · T02 · done · store_gate_test +5 (FR-5.f–h, cap 20, onGateOpened), failed to compile before the code (no `events`); `GateEvent {open, time, src, detail, action}` recorded in the estado handler, `onGateOpened` hook list called on openings
2026-11-20 · T03 · done · test/gate_test.dart 8 tests (FR-1.h–i, FR-2.j–l, FR-4.h, FR-6.g), failed before the file existed; `lib/gate.dart`: `gateText`, `angleText`, `actionLabel`, `autoHint`, `manualHint`, `umbralScale`, `gateArt` with the plan §3 drawings (no artboard file in the repo; drawings taken from plan §3 verbatim, unknown state draws closed)
2026-11-20 · T04 · done · test/compuerta_test.dart 15 tests (FR-1.h–i, FR-2.b,e,i–k,m, FR-4.a–b,f–h, FR-5.i–j, FR-6.e–g), failed before the screen existed; `CompuertaScreen` (stateful for the dragged value), `DashedBox` for the art and AUTO-hint boxes, the umbral footer names the saved topic; main registers the gate and shows the tab
2026-11-20 · T05 · done · test/gate_box_test.dart 6 tests (FR-2.e,j–m, FR-7.c–d), failed before `GateBox` existed; `GateBox` in panel.dart, passed as the Panel's `gateBox` in main; unknown angle shows "-- · auto"; "detalle →" has a 44 px hit height
2026-11-20 · round 1 · T01–T05 · gates green: sdd_check 0 findings, every T01–T05 bullet cited; `flutter analyze` clean; `flutter test` +192 all passed (+49). Floor: no test deleted, skipped or weakened; no suppressions or stubs. Review: does what the bullets say; one addition beyond them, the local mode selection, now proposed as spec §10 D10. Reconciled: plan holds (umbral registered `dir: sub` so it is subscribed but still listed as PUB in TOPICS.CONF; the 006 "resub n" count is now 7). Checkpoint proxy: throwaway test with the real `MqttLink` against broker.hivemq.com under a random prefix (not `climanet/`, so no real gate could move): the second client saw modo=manual, set=abrir, umbral=33, umbral=34 from the app; its retained modo=auto, umbral=42 and estado cerrada→abierta, angulo 87.6 reached the store (AUTO, 42, open, 88°, one event "ABRE auto dist=--cm"); retained values cleared and test deleted after. T06 (on-device look next to the artboards, owner's OK) stays open: no artboard files in the repo. Commits: per task (coordinator)
2026-11-20 · T06 · done · visual pass OK by the owner (Alfonsonrx), relayed by the coordinator; the live check is recorded under spec §10 "Taken while building"
2026-11-20 · round 2 · T06 · gates green: sdd_check 0 findings (status now built, every bullet cited); `flutter analyze` clean; `flutter test` +227 all passed. Floor: no code or test change this round. Review: nothing new. Reconciled: §10 "Taken while building" added, Status draft → built (only §C T07 remains, optional)
2026-11-20 · T08 · done · fix: Compuerta showed no state; root cause the station sketch publishes `Abierto`/`Cerrado` (masculine) and the estado handler only accepted `abierta`/`cerrada`, so every state hit FR-1.b; case folding was already in place. store_gate_test +2 (FR-1.j), both failed first (gateOpen stayed null); handler now maps both genders. Spec FR-1.j and D11 added, plan §5 row added
2026-11-20 · T09 · done · sketch_nov20a/ added from the owner's copy: subscribes on connect to compuerta/modo, set, umbral (callback: trim + lower case; umbral digits only 5–60; set ignored in auto); servo move and publish moved into `moverServo`/`publicarServo`; angulo/estado retained and re-published on connect; WiFi credentials replaced by `secrets.h` (gitignored, `secrets.h.example` committed). No arduino-cli here: compiled to an object with the installed xtensa-lx106 g++ and core 2.4.2 (NodeMCU variant, -Wall): no errors or warnings; the original compiles the same way; not linked or flashed. Spec D12
2026-11-20 · T10 · done · store_gate_test +3 (FR-3.c–d, testWidgets for the fake clock), gate_box_test +1, compuerta_test +1; all failed first (no `noResponse`; no "! sin respuesta" text). `toggleGate` remembers the commanded state and starts a 5 s `Timer` (`gateReplyWait`); the estado handler clears it when the commanded state arrives, even late; a new command restarts it; `dispose` cancels it. Shown as "! sin respuesta" in bold red (the "! OBJETO CERCA" style) in place of the Panel hint and under [MODO] on the Compuerta tab. No indicator for modo (spec D13)
2026-11-20 · T11 · done · root cause: PubSubClient 2.8 `loop()` reads one packet per call and the sketch called it once per 2 s, so after every (re)connect the SUBACKs came first and the retained `modo=manual` landed 1–2 loops later; until then `modoManual` was false (the boot default) and the distance rule ran with the 7 cm default. Commands also waited up to 2 s per queued packet. Fix: `atenderMqtt` pumps `client.loop()` every 10 ms instead of `delay(2000)`, and for 1.5 s after connecting. Broker evidence before the fix: retained estado=Abierto/angulo=179 present (new firmware live, same broker as the app). Compiled to an object as in T09: no errors or warnings

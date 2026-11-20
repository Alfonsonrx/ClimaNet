# 006 — Topic configuration · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, 001 plan §2 tokens, and `Tech-Topicos.dc.html` / `Tech-Conexion.dc.html` for UI.
Tests first, named `006 FR-n.x …`.

Standing warnings:
- Needs `002-mqtt-connection` through T11 (Tech Conexión, terminal log) and 001's Tech widgets.
- Best built before `003-live-panel` and `004-gate-control`, so they register their topics by key from the start (plan §1); built after them, T03 also switches their registrations to keys.

## A. App (`lib/`, `test/`)

- [x] **T01 — Topic set and validation** · FR-1.a, FR-1.b, FR-2.d, FR-2.e, FR-2.f, FR-2.h, FR-2.j · agent: sonnet
  `lib/topics.dart` per plan §1–§2. `test/topics_test.dart` with the matching plan §5 rows.
  *Made when:* `flutter test test/topics_test.dart` passes.
- [x] **T02 — Topic persistence** · FR-1.d · after T01 · agent: haiku
  `lib/persist.dart`: `loadTopics`, `saveTopics` per plan §1–§2. `test/persist_topics_test.dart`.
  *Made when:* `flutter test test/persist_topics_test.dart` passes.
- [x] **T03 — Store and link: names by key, apply a saved set** · FR-1.c, FR-2.l, FR-3.a, FR-3.b, FR-3.c, FR-3.d · after T01 · agent: sonnet
  `lib/store.dart`: `topicSet`, `TopicDef.key`, `nameOf`, `publishKey`, `applyTopics`, `onUnsubscribed`; `lib/mqtt_link.dart`: `resubscribe`, connect via `nameOf`. `test/store_topics_test.dart`.
  *Made when:* `flutter test test/store_topics_test.dart test/store_connection_test.dart` passes.
- [x] **T04 — TOPICS.CONF editor** · FR-2.b, FR-2.c, FR-2.g, FR-2.h, FR-2.i, FR-2.j, FR-2.k, FR-2.l, FR-2.m, FR-2.n · after T03 · agent: sonnet
  `lib/screens/topicos.dart` per plan §3 and the artboard. `test/topicos_test.dart`.
  *Made when:* `flutter test test/topicos_test.dart` passes.
- [x] **T05 — Conexión "topics" row and wiring** · FR-2.a, FR-1.d · after T02, T04 · agent: haiku
  `lib/screens/conexion.dart`: the row of plan §3 pushing `TopicosScreen`; `lib/main.dart`: load topics at start, pass `saveTopics` and `link.resubscribe`. Add the FR-2.a row to `test/conexion_test.dart`.
  *Made when:* `flutter test test/conexion_test.dart` passes and `flutter analyze` is clean.

— checkpoint: topics editable from Conexión; a saved rename moves the subscriptions —

- [ ] **T06 — Live check and visual pass** · FR-1.c, FR-3.a, FR-3.c · after T05 · agent: main
  On the Android emulator or Windows: rename `temperatura` to `temp2`, save while connected, publish `24.6` on `climanet/temp2` and `30.0` on `climanet/temperatura` from a second MQTT client; check the terminal shows the unsub/sub lines and only the first value reaches the store (Panel once 003 is built). Save a rename while disconnected and connect. Screenshot the editor at 390×844 next to `Tech-Topicos.dc.html` and fix differences. Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry naming FR-1.c, FR-3.a, FR-3.c with who and when, and §F logs the owner's OK on the screenshot pair.

## C. What could change

- [ ] **T07 — Confirm before dropping unsaved edits** · FR-2.n
  Leaving the editor drops edits silently (spec D5). If installers lose work this way, ask "¿descartar cambios?" first.
  *Made when:* a widget test edits a field, taps "← MQTT", sees the question and stays on the editor after "no".

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T02, T03, T05, T06 |
| FR-2 | T01, T04, T05, T07 |
| FR-3 | T03, T06 |

Agent split: haiku T02, T05 · sonnet T01, T03, T04 · main T06.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only`.

## F. Log

2026-11-20 · round 1 base · git `bbc15f5`, work tree clean; 99 tests passing; sdd_check 0 findings, no open questions. 003 T01–T03 are built, so T03 also switches 003's three registrations to keys (standing warning); 004 not built yet
2026-11-20 · T01 · done · test/topics_test.dart 14 tests (FR-1.a–b, FR-2.d–f, h, j + JSON round trip, invalid beats duplicate); 13 failed on stubs; pure `lib/topics.dart` (`TopicKey` incl. `set`, `TopicSet`, `problems`, `diff`, `diffLines`, `statusLine`); its own `TopicGroup` enum duplicates the store's `TopicDir` — merged in T03 (sonnet)
2026-11-20 · T02 · done · test/persist_topics_test.dart 5 tests (FR-1.d: round trip, missing, not JSON, wrong shape, invalid names), all failed on stubs; `loadTopics` falls back to the defaults on any problem (haiku)
2026-11-20 · T03 · done · test/store_topics_test.dart 9 tests (FR-1.c, FR-2.l, FR-3.a–d); 7 failed on stubs (2 pass trivially: no-change and readings-kept); `TopicDir` now lives in topics.dart (store re-exports it), `TopicDef.key`, `nameOf`, `publishKey`, `subscribedNames`, `applyTopics`, `onUnsubscribed`; link connects via `subscribedNames` and has `resubscribe`; 003's readings registered by key. Deviation: a keyed `TopicDef.name` holds the default full name (003's registration-order test reads it); matching always goes through `nameOf`. Full suite +127 (sonnet)
2026-11-20 · T04 · done · test/topicos_test.dart 14 tests (FR-2.b, c, g ×3, h ×2, i, j, k, l, m, n, 001 FR-3.c), all failed on the stub; `TopicosScreen` as a pushed route with its own header ("← MQTT"), marks/borders by state, [DIFF], status line, RESET/GUARDAR; full suite +141 (sonnet)
2026-11-20 · T05 · done · conexion_test +2 (FR-2.a row with the prefix, FR-2.b opens TOPICS.CONF), both failed first; `_TopicsRow` in [CONFIG] pushes `TopicosScreen`; main loads topics and passes `saveTopics` and `link.resubscribe`. Deviation: solid 1 px `C.border2` border instead of the artboard's dashed one (T06 visual pass decides) (haiku)
2026-11-20 · round 1 · T01–T05 · gates green: sdd_check 0 findings for 001, 002, 003 and 006; `flutter analyze` clean; `flutter test` +143 all passed. Floor: no test deleted, skipped or weakened (topics_test only had the `TopicGroup`→`TopicDir` rename); no suppressions or stubs. Review: does what the bullets say; no new task. Reconciled: no FR change; plan §1 store row holds (`TopicDef.name` keeps the default full name for keyed topics, documented in T03's line). Checkpoint: debug APK on emulator-5554 shows the "topics" row on Conexión (screenshot); I stopped driving the emulator when the app changed tab under me (owner likely using it). Live proxy against broker.hivemq.com with the real link: rename saved while connected → log "mqtt unsub climanet/temperatura", "mqtt sub climanet/<new>"; a value on the new name reached the store, one on the old name did not; throwaway test deleted. Commits: none yet (profile: ask)

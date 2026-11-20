# 002 — MQTT connection · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, 001 plan §2 tokens, and `Conexion.dc.html` for UI. Tests first, named `002 FR-n.x …`.

Standing warnings:
- Needs `001-foundation` built through its checkpoint; T09–T11 need 001's Tech restyle (001 T10–T12).
- UI tasks since 2026-11-19 use the *Tech / ASCII* artboards (`Tech-Conexion.dc.html`, the shared `<header>`).

## A. App (`lib/`, `test/`)

- [x] **T01 — Store: connection, settings, topic registry** · FR-1.c, FR-1.d, FR-1.g, FR-2.c, FR-2.e, FR-2.f, FR-2.g, FR-3.b, FR-3.c, FR-3.d, FR-4.b, FR-4.c · agent: sonnet
  `lib/store.dart`: `ClimaStore` per plan §1 shape. `test/store_connection_test.dart` with the matching plan §5 rows, using two fake topics.
  *Made when:* `flutter test test/store_connection_test.dart` passes.
- [x] **T02 — Settings persistence** · FR-1.a, FR-1.b · agent: haiku
  `pubspec.yaml`: add `path_provider`. `lib/persist.dart`: `loadSettings(dir)` (defaults per FR-1.a when the file is missing or unreadable), `saveSettings(dir, s)`. `test/persist_test.dart` using `Directory.systemTemp.createTempSync()`.
  *Made when:* `flutter test test/persist_test.dart` passes.
- [x] **T03 — MQTT link** · FR-1.e, FR-1.f, FR-2.c, FR-2.d, FR-2.g, FR-2.h, FR-4.a, FR-4.b · after T01 · agent: main
  `pubspec.yaml`: add `mqtt_client`. `lib/mqtt_link.dart`: `MqttServerClient`, keep-alive 20 s, `autoReconnect: true`, subscribe to every registered SUB topic on connect and on auto-reconnect, `publish(topic, payload, retain)`, latency per plan D5 (first: `grep -n "pingCallback" ~/.pub-cache/hosted/pub.dev/mqtt_client-*/lib/src/mqtt_client.dart`), forward to the store callbacks.
  *Made when:* a throwaway `dart run` script in the scratchpad connects to `broker.hivemq.com:1883`, receives `mosquitto_pub -h broker.hivemq.com -t climanet/test -m hola`, and prints a latency in ms.
- [x] **T04 — Conexión screen** · FR-1.b, FR-1.c, FR-1.d, FR-1.g, FR-2.a, FR-2.b, FR-2.c, FR-2.d, FR-2.e, FR-2.f, FR-2.g, FR-3.a, FR-3.b, FR-3.c, FR-3.d · after T01 · agent: sonnet
  `lib/screens/conexion.dart` per plan §3 and the artboard. `test/conexion_test.dart` with the matching plan §5 rows.
  *Made when:* `flutter test test/conexion_test.dart` passes.
- [x] **T05 — App wiring** · FR-1.a, FR-1.e · after T02, T03, T04 · agent: main
  `lib/main.dart`: load settings from `getApplicationSupportDirectory()`, build store + link, tab 3 → `ConexionScreen`, connect on start.
  *Made when:* `flutter run -d windows` shows "Conectado" on the Conexión tab within 5 s of launch.

— checkpoint: the app connects on launch; the Conexión screen works against the broker —

### Tech / ASCII restyle (001 D5, revised 2026-11-19)

- [x] **T09 — Store: terminal log** · FR-5.a, FR-5.b, FR-5.c, FR-5.d, FR-5.e, FR-5.f, FR-5.g, FR-5.h, FR-5.j · agent: sonnet
  `lib/store.dart`: `LogLine`, `log` (newest last, max 50), lines added in `onConnecting`, `onConnected`, new `onSubscribed`, `onMessage`, `publishFor`, `disconnectNow`, `onDisconnected` per plan §1. `lib/mqtt_link.dart`: call `store.onSubscribed(topic)` after each subscribe. Add the FR-5 rows to `test/store_connection_test.dart`.
  *Made when:* `flutter test test/store_connection_test.dart` passes.
- [x] **T10 — Top bar** · FR-6.a, FR-6.b, FR-6.c · after 001 T12 · agent: haiku
  `lib/top_bar.dart`: `TopBar` per plan §3; `lib/main.dart`: pass `top: (i) => TopBar(store, i, goTo)` to `ClimaApp`. `test/top_bar_test.dart` with the FR-6 rows.
  *Made when:* `flutter test test/top_bar_test.dart` passes.
- [x] **T11 — Conexión screen, Tech look** · FR-1.b, FR-1.c, FR-1.d, FR-1.g, FR-2.e, FR-2.f, FR-2.g, FR-2.i, FR-2.j, FR-2.k, FR-2.l, FR-5.i · after T09, 001 T11 · agent: sonnet
  `lib/screens/conexion.dart` rebuilt per plan §3 and `Tech-Conexion.dc.html`; remove the TÓPICOS list and `ClimaStore.topicValue` (spec D5). `test/conexion_test.dart`: retarget FR-2.a–d cases to FR-2.i–l, delete the FR-3.a–d cases (struck bullets, spec D5), add FR-5.i; `test/store_connection_test.dart`: delete the FR-3.b–d cases for the same reason.
  *Made when:* `flutter test test/conexion_test.dart test/store_connection_test.dart` passes and `flutter analyze` is clean.

— checkpoint: Conexión in the Tech look with the terminal log; every tab shows the top bar —

- [ ] **T06 — Live check and visual pass** · FR-1.e, FR-2.h, FR-4.a · after T05, T11 · agent: main
  Relaunch (auto-connect), pull and restore the network (reconnect), publish on a registered SUB topic after a reconnect (Android emulator or Windows); screenshot the tab at 390×844 next to `Tech-Conexion.dc.html` and fix differences. Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry for FR-1.e, FR-2.h, FR-4.a with who and when, and §F logs the owner's OK on the screenshot pair.

## C. What could change

- [ ] **T07 — Broker credentials / TLS** · FR-1.a
  Not needed now (spec D4); if the broker ever requires it: add username, password (stored with `flutter_secure_storage`, never in `settings.json`) and a TLS switch.
  *Made when:* the app connects to a broker that requires credentials.
- [ ] **T08 — Ignore callbacks from a replaced client** · FR-2.h, FR-2.g · source: round 1 review
  `MqttLink.connect` binds the new client's callbacks straight to the store. If the user taps "Conectar" while the old client is auto-reconnecting (status shows "Desconectado", so the button is enabled), the old client's retry loop can still call `store.onConnected`/`onDisconnected` and flip the status. Wrap each callback in `if (_client == c) …`.
  *Made when:* a throwaway live check that calls `connect` twice in a row ends with exactly one client connected and `store.conn == connected`, and the old client's callbacks no longer reach the store.

- [ ] **T12 — Log the library's reconnect attempts and resubscriptions** · FR-5.a, FR-5.c · source: round 2 review
  On an auto-reconnect the client reconnects and resubscribes by itself (plan D6), so the log shows "-- conexión cerrada" then "OK CONNACK" with no "$ mqtt connect" or "$ mqtt sub" lines. Log a connect line from `onAutoReconnect` (without changing the "● DESCONECTADO" status) and subscribe lines from `onAutoReconnected`, or re-subscribe explicitly there. Check it in T06's network-drop step first.
  *Made when:* during T06's reconnect, the terminal shows "$ mqtt connect …" and one "$ mqtt sub …" per SUB topic after "-- conexión cerrada".

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T02, T03, T04, T05, T06, T07 |
| FR-2 | T01, T03, T04, T06, T08, T11 |
| FR-3 | T01, T04 (struck 2026-11-19; removed in T11) |
| FR-4 | T01, T03, T06 |
| FR-5 | T09, T11, T12 |
| FR-6 | T10 |

Agent split: haiku T02, T10 · sonnet T01, T04, T09, T11 · main T03, T05, T06.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only`.

## F. Log

2026-11-19 · round 1 base · no git repo; base = file snapshot after 001 round 1 (lib/main.dart, theme.dart, format.dart, widgets.dart; 20 tests passing). Setup by main: `flutter pub add mqtt_client path_provider` (mqtt_client 10.14.0, has `pingCallback`/`pongCallback` → plan D5 primary path) and the `Settings` class in `lib/persist.dart` so T01 and T02 can run in parallel. `mosquitto_pub` is not installed; T03's check publishes from a second client in the script instead.
2026-11-19 · T01 · done · test/store_connection_test.dart 15 tests (FR-1.b–d,f,g, FR-2.c,e–g, FR-3.b–d, FR-4.b–c, notify); all 15 failed on the stub first; choices: publishFor ignores unregistered topics and does nothing offline, onMessage counts unregistered topics (sonnet)
2026-11-19 · T02 · done · test/persist_test.dart 3 tests (FR-1.a ×2 incl. corrupt file, FR-1.b round trip); failed on stubs first (haiku)
2026-11-19 · T03 · done · lib/mqtt_link.dart; live check against broker.hivemq.com:1883 as a throwaway `flutter test` file (the store imports Flutter, so plain `dart run` can't load it; a second client in the script stands in for `mosquitto_pub`, which isn't installed): connected, received `hola` on a registered SUB topic, latency 275 ms via `pingCallback`/`pongCallback` (plan D5 primary path); failure line "No se pudo conectar a 127.0.0.1:1". The link existed before the check ran; mutation (subscribe removed) → received=[], check failed; restored; throwaway file deleted. Resubscribe after auto-reconnect is the library's own (`Resubscribe` event); proven live in T06 (main)
2026-11-19 · T04 · done · lib/screens/conexion.dart + test/conexion_test.dart 16 tests (FR-1.b–d,g, FR-2.a–g, FR-3.a–d, 001 FR-3.c 44×44); 15 failed on the stub first (the tap-target test passes on an empty screen). Choices: status button is a padded `TextButton` (48 px target, row 4 px taller than the artboard), disabled = `C.action` 50 %, topic value capped at 120 px with ellipsis, field errors in `C.orange` (sonnet)
2026-11-19 · T05 · done · lib/main.dart: settings from `getApplicationSupportDirectory()` (created if missing), store + link, `ClimaApp(screens:)` with tab 3 → `ConexionScreen`, connect on start. *Made when* NOT run as written (no Windows host here, no Android device or emulator): proxy = throwaway widget test with the same wiring against broker.hivemq.com, "Conectado" + `broker.hivemq.com:1883` on the Conexión tab after 3.2 s; deleted after. Owner to run `flutter run -d windows` at the checkpoint. Plan reconciled: each screen listens with its own `ListenableBuilder` (plan §1 main row, D1) (main)
2026-11-19 · round 1 · T01–T05 · gates green: sdd_check 0 findings (uncited FR-1.e, FR-2.h, FR-4.a are T06's live checks, after the checkpoint); `flutter analyze` clean; `flutter test` +54 all passed (001's 20 unchanged + 34 new). Floor: no test deleted, skipped or weakened; two throwaway live-check files created and deleted; no suppressions or stubs. Review: code does what the bullets say; one gap → T08 (stale-client callbacks). Reconciled: plan §1/D1 (per-screen listener, `ClimaApp(screens:)`); no FR changed, no proposed decision. Not run here: the checkpoint's Windows launch — owner to check. Commits: none (not a git repo).
2026-11-19 · fix after round 1 · owner's Android emulator froze on the splash: `getApplicationSupportDirectory()` threw `ClassNotFoundException: Landroid/content/Context;` (path_provider_android 2.3.1 is JNI-based; with jni 1.2.0 its generated types pass a JNI signature where the class loader wants a class name). Fix: `dependency_overrides: path_provider_android: 2.2.23` (last channel-based release) in pubspec.yaml with a `ponytail:` note to drop it when fixed upstream. Verified on emulator-5554 (debug APK): launches, Conexión shows "Conectado", broker.hivemq.com:1883, 304 ms, without a tap — first real-device evidence for FR-1.e (T06 still records it formally). Gates green: analyze clean, +54 tests (main)
2026-11-19 · revision · Tech / ASCII style (001 D5): FR-2.a–d struck → FR-2.i–l (terminal-voice copy, no broker:port line, D6); FR-3 struck → new FR-5 terminal log (D5); new FR-6 top bar (D7, replaces 003 FR-2.b–c); plan rewritten (§3, D9–D11); T09–T11 added before T06. Before: 0 findings, 22 bullets; after: 31 live bullets (8 struck). Round 1 tests still cite FR-2.a–d and FR-3.b–d until T11. Original screen at git tag `original-style`
2026-11-20 · round 2 base · git `b09e559`, work tree clean; 60 tests passing; sdd_check: 8 findings = round 1 tests citing struck FR-2.a–d, FR-3.b–d, retargeted or removed by T11. T09 and T10 run in parallel (disjoint files)
2026-11-20 · T09 · done · store_connection_test +9 (FR-5.a–h, FR-5.j), all 9 failed on stubs; `LogKind`/`LogLine`/`log` (max 50), `onSubscribed`; disconnectNow logs "mqtt disconnect" then "conexión cerrada" when it was connected; link calls `onSubscribed` after each subscribe (sonnet)
2026-11-20 · T10 · done · test/top_bar_test.dart 4 tests (FR-6.a–c, 001 FR-3.c); 3 failed on the stub (FR-3.c vacuous on an empty stub); `TopBar` with a 1.6 s `Blink` dot; Shell `top` slot now `(index, goTo)` so the indicator can switch tabs (001 plan §1 to reconcile); prompt text ellipsizes instead of a Spacer, which overflowed by 25 px at 390 px with the longest path (haiku)
2026-11-20 · T11 · done · conexion_test: FR-2.a–d tests retargeted to FR-2.i–l, FR-1.b–d,g and FR-2.e–g updated to the new labels, FR-5.i added, the 4 FR-3.a–d tests deleted (struck, spec D5); store_connection_test: the 3 FR-3.b–d tests deleted (struck, `topicValue` removed) and the FR-2.c name retargeted to FR-2.k by main; 12 failed on the round 1 screen first; `AppCard`, `IconTile` removed; the design file path given to the agent was gone (scratchpad cleared), so it built from plan §3 — the visual check is T06's (sonnet)
2026-11-20 · round 2 · T09–T11 · gates green: sdd_check 0 findings (uncited FR-1.e, FR-2.h, FR-4.a are T06's live checks); `flutter analyze` clean; `flutter test` +67 all passed. Floor: 7 tests removed, all citing struck FR-3.a–d (spec D5); FR-2.a–d tests retargeted to FR-2.i–l with the same assertions on the new copy; no skips, ignores or stubs. Review: code does what the bullets say; one gap → T12 (no connect/sub lines on auto-reconnect). Reconciled: 001 plan §1 and 002 plan §1 now give the Shell's top slot as `(index, goTo)` (TopBar needs `goTo`); no FR changed. NOT RUN: the checkpoint on a device — emulator-5554 was no longer running and I did not start it; owner to start it (or say so) for the check. Commits: none yet (profile: ask)
2026-11-20 · checkpoint · owner ran the build on a device and reports "All working" (top bar, Conexión in the Tech look, terminal log); round 2 closed

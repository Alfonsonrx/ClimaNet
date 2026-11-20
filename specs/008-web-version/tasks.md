# 008 — Web version · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, and 001 plan §2 tokens for UI. Tests first, named `008 FR-n.x …`.

Standing warnings:
- **Nothing is built until spec Q1–Q4 are answered** (Q5 blocks only T10). Q1 decides whether this plan applies at all.
- Build after `007-original-style` merges (plan D9). If 007 is not in, skip T07's second half.
- `flutter` is `~/fvm/versions/stable/bin/flutter` (001 tasks standing warning). Chrome is not installed; browser-only tests and `-d chrome` use `CHROME_EXECUTABLE=/usr/bin/brave`, and `-d web-server` works with any browser.
- Live checks use a random topic prefix on the public broker so no real gate moves (as in 004 T06, 005 T06).

## A. App (`lib/`, `test/`, `web/`)

- [ ] **T01 — Web platform files and first build** · FR-1.b · agent: haiku
  `flutter create --platforms=web .`; `web/index.html` `<title>ClimaNet</title>`, `web/manifest.json` name, short_name, colours per plan §1; `web: ^1.1.1` in `pubspec.yaml`. Show the owner the profile changes of plan §3 and write them on their yes.
  *Made when:* `grep -c '<title>ClimaNet</title>' web/index.html` prints 1, `flutter build web --release --no-web-resources-cdn` finishes and writes `build/web/index.html`, and `flutter analyze` is clean.
- [ ] **T02 — Settings: transport, path, platform defaults, port table** · FR-2.e, FR-2.h, FR-2.i, FR-3.a, FR-3.b, FR-3.c · agent: sonnet
  `lib/persist.dart`: `Transport`, the two fields, `loadSettings(…, web:)` defaults, `target`, `wsUrl`, `knownPorts`, `portFor` per plan §1–§2 (still on `Directory` until T03). `test/settings_target_test.dart`; the FR-3.b/c rows in `test/persist_test.dart`.
  *Made when:* `flutter test test/settings_target_test.dart test/persist_test.dart` passes.
- [ ] **T03 — `Blobs` for files; persist on top of it** · FR-4.e · after T02 · agent: sonnet
  `lib/blobs.dart`, `lib/blobs_io.dart`; `lib/persist.dart` takes `Blobs`, drops `dart:io`, `save*` return `bool`; the three persist tests on `Blobs(tempDir)` plus fixtures of today's JSON (FR-4.e); `main()` calls `openBlobs()`.
  *Made when:* `flutter test test/persist_test.dart test/persist_topics_test.dart test/persist_history_test.dart` passes, `grep -c "dart:io" lib/persist.dart` prints 0, and `flutter analyze` is clean.
- [ ] **T04 — `Blobs` in a browser** · FR-4.a, FR-4.c · after T03 · agent: sonnet
  `lib/blobs_web.dart` per plan §1 (key `climanet/<name>`, every access guarded). `test/web/blobs_web_test.dart` (`@TestOn('browser')`): round trip, missing key → `null`, a value over the quota → `false`.
  *Made when:* `CHROME_EXECUTABLE=/usr/bin/brave flutter test --platform chrome test/web/blobs_web_test.dart` passes and `flutter build web` still succeeds. If no Chromium browser can run it, record why in §F and mark the bullets for T08's live check instead.
- [ ] **T05 — Store: transport validation, lines, save failure** · FR-2.f, FR-2.g, FR-2.h, FR-2.i, FR-2.j, FR-3.d, FR-3.e, FR-4.c, FR-4.d · after T02 · agent: sonnet
  `lib/store.dart`: `web`/`https` flags, `connectWith` with transport and path, `target` in the connect and failure lines, `onSaveFailed` per plan §1 pseudocode. `test/store_transport_test.dart`.
  *Made when:* `flutter test test/store_transport_test.dart test/store_connection_test.dart` passes.
- [ ] **T06 — Conexión: "transporte" and "ruta" rows** · FR-2.a, FR-2.b, FR-2.c, FR-2.d, FR-2.e, FR-2.f, FR-2.g · after T05 · agent: sonnet
  `lib/screens/conexion.dart` per plan §3 (row order, `Segmented<Transport>`, ruta while WS/WSS, port from `portFor`, error texts). Rows in `test/conexion_test.dart` for both sides of `web` and `https`.
  *Made when:* `flutter test test/conexion_test.dart` passes.
- [ ] **T07 — Client factory; Original Conexión rows if 007 is in** · FR-2.a, FR-5.a, FR-5.b · after T02 · agent: main
  `lib/client_factory.dart`, `lib/mqtt_client_io.dart`, `lib/mqtt_client_web.dart`; `lib/mqtt_link.dart` uses `makeClient` with `MqttClient?`. `test/web/client_web_test.dart`: the browser client's server is `wss://broker.hivemq.com/mqtt`, port 8884, protocols `['mqtt']`. If 007 is built: the two rows in `lib/original/conexion.dart` in that card's field look, with its widget test rows.
  *Made when:* a throwaway VM test with the real `MqttLink` connects over WSS to `broker.hivemq.com:8884/mqtt` and receives a message a second client published over TCP on a random-prefix topic (deleted after, logged in §F); `flutter test --platform chrome test/web/client_web_test.dart` passes (or the T04 fallback); `flutter build web` succeeds.
- [ ] **T08 — Wiring, and the app in a browser** · FR-1.a, FR-1.c, FR-3.a, FR-4.a, FR-4.b, FR-4.c · after T03–T07 · agent: main
  `lib/main.dart` per plan §1 (`openBlobs`, `web`/`https`, `|| store.onSaveFailed()`, `onHide`). Run `flutter run -d web-server --web-port 8080` and open it in Firefox: Panel first, the four tabs and the topic editor work, Conexión shows WSS, `/mqtt`, a `climanet-web-` id; change the broker and reload → kept; let history record, switch tab, close and reopen → kept; a private window → works, "-- no se pudo guardar" if the browser refuses (Firefox private windows allow storage for the session, so also try with site data blocked). Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry naming FR-1.a, FR-1.c, FR-4.a, FR-4.b (and FR-4.c if T04 fell back) with who and when; `flutter analyze` clean, `flutter test` passes.

— checkpoint: the app runs in a browser, connects over WSS, remembers its settings and history —

- [ ] **T09 — Live check: station across transports, served build** · FR-5.a, FR-5.b, FR-2.g · after T08 · agent: main
  `flutter build web --release --no-web-resources-cdn`, `python3 -m http.server 8080 -d build/web`. With a random topic prefix saved in the browser: over WS (http page) and over WSS, a second client connected over **TCP** 1883 publishes temperatura, humedad and estado → the Panel shows them; toggle the gate in the browser → the TCP client receives `compuerta/set`. Repeat on `broker.emqx.io` (the station's broker). Note the first-load transfer from the browser's network panel (spec NFR Size). Installed app: run the Android or Windows build with its old `settings.json` → still TCP, connects (FR-3.b live).
  *Made when:* spec §10 "Taken while building" names FR-5.a, FR-5.b with both brokers, both WebSocket transports, the transfer size, who and when.
- [ ] **T10 — Hosting** · FR-1.a · after T09, spec Q5 answered · agent: main
  Per Q5: local network (a short `README.md` section with the build and serve commands of plan §3), or the chosen https host (`--base-href` if under a sub-path), then open the https address on a phone and a computer: connects over WSS, WS refused with "Página https: usa WSS" (FR-2.g live).
  *Made when:* the address in Q5's answer opens the Panel and shows "● EN LÍNEA"; §F logs the address and the date.

## C. What could change

- [ ] **T11 — WebAssembly build** · FR-1.a
  `flutter build web --wasm` loads and runs faster in browsers that support it, falling back to JavaScript elsewhere; its best mode needs the host to send cross-origin isolation headers. Worth it if T09's first load is too slow for the owner.
  *Made when:* the `--wasm` build passes T09's checks and its first-load time is recorded next to the JavaScript one.
- [ ] **T12 — Save history more often in a browser** · FR-4.b
  A crashed tab loses up to a minute (spec NFR Durability). Saving every 15 s in a browser would cut that, at four times the writes.
  *Made when:* a test with a fake timer sees a save every 15 s when `web` is true.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T08, T10, T11 |
| FR-2 | T02, T05, T06, T07, T09 |
| FR-3 | T02, T05, T08 |
| FR-4 | T03, T04, T05, T08, T12 |
| FR-5 | T07, T09 |

Agent split: haiku T01 · sonnet T02–T06 · main T07–T10.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only`; after T01, also `flutter build web --release --no-web-resources-cdn`
and the browser-only tests (plan §3), once the owner approves the profile change.

## F. Log

(empty)

# 008 — Web version · Tasks

Status: built · Spec: `spec.md` · Plan: `plan.md`
Revised 2026-11-20 by spec D12 (T14): the transport parts of T02 and T05–T08 and the release of T11 are superseded; their text below is the 008 build's history.

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows, and 001 plan §2 tokens (Tech) or 007's `lib/original/theme.dart` tokens (Original) for UI.
Tests first, named `008 FR-n.x …`.

Standing warnings:
- Spec questions are all answered (spec §10 D5–D9). Build order across specs: 008 T01–T10 → `009-responsive-layout` → 008 T11 (plan §6).
- 007 is built (`5f757e2`): `Settings` already has `style`; every new field goes through `copyWith` (plan D9), and 007's tests (`style_test`, `original_*_test`) must keep passing.
- `flutter` is `~/fvm/versions/stable/bin/flutter` (001 tasks standing warning). Chrome is not installed; browser-only tests and `-d chrome` use `CHROME_EXECUTABLE=/usr/bin/brave`, and `-d web-server` works with any browser.
- Live checks use a random topic prefix on the public broker so no real gate moves (as in 004 T06, 005 T06).

## A. App (`lib/`, `test/`, `web/`)

- [x] **T01 — Web platform files and first build** · FR-1.b · agent: haiku
  `flutter create --platforms=web .`; `web/index.html` `<title>ClimaNet</title>`, `web/manifest.json` name, short_name, colours per plan §1; `web: ^1.1.1` in `pubspec.yaml`. Show the owner the profile changes of plan §3 and write them on their yes.
  *Made when:* `grep -c '<title>ClimaNet</title>' web/index.html` prints 1, `flutter build web --release --no-web-resources-cdn` finishes and writes `build/web/index.html`, and `flutter analyze` is clean.
- [x] **T02 — Settings: transport, path, `copyWith`, defaults, client ID, port table** · FR-2.e, FR-2.h, FR-2.i, FR-3.a, FR-3.b, FR-3.c, FR-3.f, FR-3.g · agent: sonnet
  *Superseded in part by spec D12 (T14): `Transport`, `path`, their `copyWith` fields, `target`, `wsUrl`, `knownPorts` and `portFor` removed.*
  `lib/persist.dart`: `Transport`, the two fields, `copyWith`, `loadSettings(…, web:)` and `saveSettings(…, web:)` per plan §1–§2 (still on `Directory` until T03), `target`, `wsUrl`, `knownPorts`, `portFor`. `test/settings_target_test.dart`; the FR-3.b/c rows in `test/persist_test.dart`.
  *Made when:* `flutter test test/settings_target_test.dart test/persist_test.dart test/style_test.dart` passes.
- [x] **T03 — `Blobs` for files; persist on top of it** · FR-4.e · after T02 · agent: sonnet
  `lib/blobs.dart`, `lib/blobs_io.dart`; `lib/persist.dart` takes `Blobs`, drops `dart:io`, `save*` return `bool`; the three persist tests on `Blobs(tempDir)` plus fixtures of today's JSON with and without `style` (FR-4.e); `main()` calls `openBlobs()`.
  *Made when:* `flutter test test/persist_test.dart test/persist_topics_test.dart test/persist_history_test.dart` passes, `grep -c "dart:io" lib/persist.dart` prints 0, and `flutter analyze` is clean.
- [x] **T04 — `Blobs` in a browser** · FR-4.a, FR-4.c · after T03 · agent: sonnet
  `lib/blobs_web.dart` per plan §1 (key `climanet/<name>`, every access guarded). `test/web/blobs_web_test.dart` (`@TestOn('browser')`): round trip, missing key → `null`, a value over the quota → `false`.
  *Made when:* `CHROME_EXECUTABLE=/usr/bin/brave flutter test --platform chrome test/web/blobs_web_test.dart` passes and `flutter build web` still succeeds. If no Chromium browser can run it, record why in §F and mark the bullets for T09's live check instead.
- [x] **T05 — Store: transport validation, lines, style keeps transport, save failure** · FR-2.f, FR-2.g, FR-2.h, FR-2.i, FR-2.j, FR-3.d, FR-3.e, FR-3.h, FR-4.c, FR-4.d · after T02 · agent: sonnet
  *Superseded in part by spec D12 (T14): transport and ruta checks, the `https` flag and FR-3.h's transport keeping removed; the lines name `ClimaStore.target`.*
  `lib/store.dart`: `web`/`https` flags, `connectWith` with transport and path through `copyWith`, `setStyle` through `copyWith`, `target` in the connect and failure lines, `onSaveFailed` per plan §1 pseudocode. `test/store_transport_test.dart`.
  *Made when:* `flutter test test/store_transport_test.dart test/store_connection_test.dart test/style_test.dart` passes.
- [x] **T06 — Tech Conexión: "transporte" and "ruta" rows** · FR-2.a, FR-2.b, FR-2.c, FR-2.d, FR-2.e, FR-2.f, FR-2.g · after T05 · agent: sonnet
  *Superseded by spec D12 (T14): the "transporte" and "ruta" rows and their tests removed.*
  `lib/screens/conexion.dart` per plan §3 (row order, `Segmented<Transport>`, ruta while WS/WSS, port from `portFor`, error texts). Rows in `test/conexion_test.dart` for both sides of `web` and `https`.
  *Made when:* `flutter test test/conexion_test.dart` passes.
- [x] **T07 — Original Conexión: "Transporte" and "Ruta" rows** · FR-2.k · after T06 · agent: sonnet
  *Superseded by spec D12 (T14): the "Transporte" and "Ruta" rows and the FR-2.k test removed.*
  `lib/original/conexion.dart` per plan §3 "Original settings card", same store calls as T06. Rows in `test/original_conexion_test.dart`.
  *Made when:* `flutter test test/original_conexion_test.dart test/conexion_test.dart` passes.
- [x] **T08 — Client factory** · FR-2.a, FR-5.a, FR-5.b · after T02 · agent: main
  *Superseded in part by spec D12 (T14): installed = TCP only, browser = WSS on `/mqtt` fixed in code.*
  `lib/client_factory.dart`, `lib/mqtt_client_io.dart`, `lib/mqtt_client_web.dart`; `lib/mqtt_link.dart` uses `makeClient` with `MqttClient?`. `test/web/client_web_test.dart`: the browser client's server is `wss://broker.emqx.io/mqtt`, port 8084, protocols `['mqtt']`.
  *Made when:* a throwaway VM test with the real `MqttLink` connects over WSS to `broker.emqx.io:8084/mqtt` and receives a message a second client published over TCP on a random-prefix topic (deleted after, logged in §F); `flutter test --platform chrome test/web/client_web_test.dart` passes (or the T04 fallback); `flutter build web` succeeds.
- [x] **T09 — Wiring, and the app in a browser** · FR-1.a, FR-1.c, FR-3.a, FR-3.f, FR-4.a, FR-4.b, FR-4.c · after T03–T08 · agent: main
  `lib/main.dart` per plan §1 (`openBlobs`, `web`/`https`, `|| store.onSaveFailed()`, `onHide`). Run `flutter run -d web-server --web-port 8080` and open it in Firefox: Panel first, the four tabs and the topic editor work in both styles, Conexión shows `broker.emqx.io`, WSS, 8084, `/mqtt` and a `climanet-web-` id that changes on reload; change the broker and reload → kept; let history record, switch tab, close and reopen → kept; with site data blocked → works, "-- no se pudo guardar". Record under spec §10 "Taken while building".
  *Made when:* spec §10 has a "Taken while building" entry naming FR-1.a, FR-1.c, FR-3.f, FR-4.a, FR-4.b (and FR-4.c if T04 fell back) with who and when; `flutter analyze` clean, `flutter test` passes.

— checkpoint: the app runs in a browser, connects over WSS to the station's broker, remembers its settings and history —

- [x] **T10 — Live check: station across transports, served build** · FR-5.a, FR-5.b, FR-2.g · after T09 · agent: main
  `flutter build web --release --no-web-resources-cdn`, `python3 -m http.server 8080 --bind 0.0.0.0 -d build/web`. With a random topic prefix saved in the browser, on `broker.emqx.io` and on `broker.hivemq.com`: over WS and over WSS, a second client connected over **TCP** 1883 publishes temperatura, humedad and estado → the Panel shows them; toggle the gate in the browser → the TCP client receives `compuerta/set`. FR-2.g: a throwaway https test server (`openssl` self-signed cert, accepted once in the browser) → WS refused. Note the first-load transfer from the browser's network panel (spec NFR Size). Installed app: run the Android or Windows build with its old `settings.json` → still TCP, same style, connects (FR-3.b, FR-4.e live).
  *Made when:* spec §10 "Taken while building" names FR-5.a, FR-5.b, FR-2.g with both brokers, both WebSocket transports, the transfer size, who and when.

— after `009-responsive-layout` is built —

- [x] **T11 — Local-network release** · FR-1.d, FR-1.a · after T10, 009 · agent: main
  *Superseded by spec D12 (T14): the local-network release is not needed; the README section is removed. The LAN check stays in spec §10 as FR-1.d's evidence.*
  Release build with 009 in; serve it from a PC on the station's network (plan §3); a short `README.md` section with the build and serve commands. Open `http://<pc-ip>:8080` on a phone (390 px class), a tablet-sized browser window (768) and a full-screen desktop browser (1920): each shows 009's layout for its width, connects, and drives the gate under a random prefix.
  *Made when:* §F logs the address, the three window sizes with their layout, and the owner's OK.

— revision —

- [x] **T14 — Fully MQTT: transport fixed per platform (spec D12)** · FR-2.l, FR-2.m, FR-2.n, FR-3.i · agent: main
  `lib/persist.dart`: `Settings` without `transport`/`path` (and their `copyWith` fields), no `Transport`, `knownPorts`, `portFor`, `target`, `wsUrl`; `loadSettings` ignores those keys. `lib/mqtt_client_io.dart` TCP only; `lib/mqtt_client_web.dart` `wss://<broker>/mqtt`. `lib/store.dart`: no `https`, `connectWith` back to 002's three fields, `target` from `web`. Both Conexión screens without the transporte/ruta rows (port stays editable). README "Web version on the local network" removed. Tests for the removed rows and fields removed or adjusted (008 T02/T05–T07 rows, 009 FR-5.b's ruta field); new rows for FR-2.l–n, FR-3.i.
  *Made when:* `flutter analyze` clean, the VM suite and the browser tests pass, `flutter build web --release --no-web-resources-cdn` succeeds, `sdd_check` on 008 reports 0 findings, and `grep -rnwE "Transport|wsUrl|portFor|knownPorts" lib test` prints nothing.

## C. What could change

- [ ] **T12 — WebAssembly build** · FR-1.a
  `flutter build web --wasm` loads and runs faster in browsers that support it, falling back to JavaScript elsewhere; its best mode needs the host to send cross-origin isolation headers. Worth it if T10's first load is too slow for the owner.
  *Made when:* the `--wasm` build passes T10's checks and its first-load time is recorded next to the JavaScript one.
- [ ] **T13 — Save history more often in a browser** · FR-4.b
  A crashed tab loses up to a minute (spec NFR Durability). Saving every 15 s in a browser would cut that, at four times the writes.
  *Made when:* a test with a fake timer sees a save every 15 s when `web` is true.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T09, T11, T12 |
| FR-2 | T02, T05, T06, T07, T08, T10, T14 |
| FR-3 | T02, T05, T09, T14 |
| FR-4 | T03, T04, T05, T09, T13 |
| FR-5 | T08, T10 |

Agent split: haiku T01 · sonnet T02–T07 · main T08–T11.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze` and
`flutter test --reporter failures-only`; after T01, also `flutter build web --release --no-web-resources-cdn`
and the browser-only tests (plan §3), once the owner approves the profile change.

## F. Log

2026-11-20 · round base · `a4bd908` (main), work tree clean, branch `Alfonsonrx/web-build`; flutter 3.44.9 (`~/fvm/versions/3.44.9`, per the coordinator; the standing warning names 3.44.0)
2026-11-20 · T01 · done · `flutter create --platforms=web`; title, apple title, description, manifest name/short_name/colours `#07100A`; `web: ^1.1.1`; the generated `test/widget_test.dart` removed (counter demo, 001 replaced it); release build writes `build/web/index.html`; analyze clean. Profile changes (plan §3) asked of the owner
2026-11-20 · T02 · done · `test/settings_target_test.dart` (FR-2.e, h, i, FR-3.a, f, g, h) + FR-3.b/c rows in `persist_test.dart`; `web` is a required argument (plan §1), so `persist_test` and 007's `style_test` calls gained `web: false` (no assertion changed); `main()` passes `web: false` until T09. A browser blob holding `tcp` (or none) falls back to the browser defaults as a whole: a TCP port under WSS would never connect
2026-11-20 · T03 · done · `lib/blobs.dart` (exports `blobs_io.dart` only until T04 adds the web side), `lib/blobs_io.dart`; persist on `Blobs`, no `dart:io`, `save*` return `bool`; FR-4.e fixtures (settings with and without style, topics, history) and a refused-write row (FR-4.d) in `persist_test.dart`; the persist tests and 007's `style_test` call through `Blobs(dir)` (mechanical); `main()` uses `openBlobs()`
2026-11-20 · T04 · done · `lib/blobs_web.dart` on `localStorage` (`climanet/<name>`, every access guarded), `lib/blobs.dart` now the conditional export; `test/web/blobs_web_test.dart` 3 rows (FR-4.a round trip and missing, FR-4.c 12 MB over the quota → false) pass in Brave via `CHROME_EXECUTABLE=/usr/bin/brave`; VM suite skips them; web build ok
2026-11-20 · T05 · done · `test/store_transport_test.dart` 10 rows (FR-2.f–j, FR-3.d, e, h, FR-4.c, d); `connectWith` takes `transport:`/`path:` as named arguments defaulting to the saved ones, so 002's three-argument calls (screens, tests) keep their meaning; two 002 record-equality assertions in `store_connection_test` gained `pathError: null, transportError: null` (the plan's four-field result; stronger, not weaker)
2026-11-20 · T06 · done · 8 rows in `conexion_test.dart` group "008 transport rows" (FR-2.a–g, FR-3.e at widget level), both sides of `web` and `https`; "transporte" `Segmented<Transport>` with its error under it, "ruta" while WS/WSS, port from `portFor`
2026-11-20 · T07 · done · one FR-2.k row in `original_conexion_test.dart` (order, choices installed/browser, port filling, Ruta under Puerto, "Ruta inválida", https WS refusal, Tech shows its own rows); "Transporte" `PillSegmented` row and "Ruta" `_FieldRow` in the SERVIDOR card through the same store calls
2026-11-20 · T08 · done · `lib/client_factory.dart`, `mqtt_client_io.dart`, `mqtt_client_web.dart`; `MqttLink` on `MqttClient?` + `makeClient`. Throwaway VM test (deleted): real `MqttLink` over WSS `broker.emqx.io:8084/mqtt`, prefix `cn-livetest-aeab89/`: a TCP 1883 client's `temperatura` 23.5 reached the store, and `toggleGate` reached the TCP client as `abrir`. `test/web/client_web_test.dart` passes in Brave (server, port, client ID); its protocols row was dropped: `websocketProtocolString` is `@protected` and a lint suppression would fail the floor; the live WSS connects (here and T09) are what prove `mqtt` is accepted. Web build ok
2026-11-20 · T09 · done · `main()`: `openBlobs`, `web: kIsWeb`, `https` from `Uri.base`, every save through `saved()` → `onSaveFailed`, `onHide` saves; live check recorded in spec §10 "Taken while building" (headless Brave over CDP instead of Firefox: no Firefox driver here); screenshots in the session scratchpad `live/t09-*.png`
2026-11-20 · round 1 · T01–T09 · gates green (analyze clean; 354 VM tests; 4 browser tests in Brave; web release build); floor clean (every removed assert in 002/005/006/007 tests is the same assert through `Blobs(dir)` or the four-field record); review: no findings; no proposed decisions (the code follows the FRs; plan-level choices are in the T02, T05, T08 and T09 lines)
2026-11-20 · T10 · done · resumed after the first worker's terminal was lost mid-T10 (work tree was clean, no servers or emulator left running); live check in spec §10 "Taken while building": emqx and hivemq × WS and WSS, TCP → Panel and browser → TCP `compuerta/set` 4/4, FR-2.g over self-signed https, first load 10.36 MB / 22 requests, installed Android app with its pre-008 settings still TCP. The T09 screenshots in the old session's scratchpad were lost with it; T10's are in `.shots/` in this worktree (git-excluded)
2026-11-20 · round 2 · T10 · no code changed since round 1 (spec and tasks only), so round 1's gates stand; sdd_check 0 findings (the bullets no test cites, FR-1.a–c, FR-4.b, FR-5.b, are recorded live checks in §10; FR-1.d is T11's); no proposed decisions
2026-11-20 · T11 · built, waiting · `README.md` section "Web version on the local network" (build and serve commands, LAN only); the release build with 009 in, served with `python3 -m http.server 8080 --bind 0.0.0.0 -d build/web` at `http://192.168.1.169:8080` for the check and stopped after (every request came from this PC). Headless Brave on that address, a random prefix `cn-lan-…/` per size and a TCP 1883 client on `broker.emqx.io`: 390×844 → bottom bar, one column; 768×1024 → rail, one column; 1920×1080 → rail, two columns; each connected over WSS, showed the TCP client's readings, and its "> ABRIR" reached the TCP client as `compuerta/set` = `abrir`. Screenshots `.shots/t11lan-{390,768,1920}.png` (build worktree, not in git). The owner's phone was left alone, so a real phone on the LAN is the owner's to try. Waiting on the owner's OK
2026-11-20 · round 3 · T11 · gates green (analyze clean; 392 VM tests; 4 browser tests in Brave; web release build); sdd_check 0 findings, FR-1.d now recorded in spec §10; floor clean (the one changed test line in 001's `shell_test` is the app it pumps, on the owner's answer, assertions unchanged); T11 waits on the owner's OK of the release
2026-11-20 · owner · via the coordinator: the LAN release screenshots (390, 768, 1920) OK'd · recorded in spec §10
2026-11-20 · T11 · done · owner's OK on the release; every task in A done, spec built (§C T12–T13 stay optional)
2026-11-20 · owner · via the coordinator: "We will use fully MQTT" · recorded as spec D12 (supersedes D4, D6, D9, D10; FR-2.a–g, FR-2.k, FR-3.d–e, FR-3.h struck; FR-2.l–n, FR-3.i added) · T14 added
2026-11-20 · T14 · done · branch `Alfonsonrx/drop-transport` off `ed29c73`; transport and ruta removed from both Conexión styles, `Settings`, the store and the io client; README serve section removed; tests: 008 transport-row tests (Tech group, Original FR-2.k, store FR-2.f–g, FR-3.d–e, FR-3.h, settings `portFor`/`target`/`wsUrl`/`copyWith`) removed, the rest adjusted; 009 `pointer_keys_test` FR-5.b drops the ruta field; new FR-2.l–n and FR-3.i rows. Live checks for the struck FR-2.g and FR-3.h moved to spec §10 "Superseded by D12"
2026-11-20 · revision gates · T14 · analyze clean; 378 VM tests pass; 4 browser tests pass in Brave; `flutter build web --release --no-web-resources-cdn` ok; sdd_check 007/008/009 0 findings (001–005 keep the same findings as on `ed29c73`); nothing published on the real `climanet/` topics (no live check run)

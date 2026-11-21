# 008 — Web version · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

Revised 2026-11-20 by spec D12 (fully MQTT, transport fixed per platform, no local-network release):
plan D13 says what the code is now; the rows, sections and decisions marked "(spec D12)" below are the
008 build's history and no longer hold.

Stack: Flutter web from this codebase (D1; owner, 2026-11-20, spec D5). The layout by window size is
`009-responsive-layout`; this plan only makes the app compile, connect, store and serve in a browser.

Read 2026-11-20 from the code at `5f757e2` (007 built): `lib/persist.dart` imports `dart:io` and reads
files in the directory `main()` gets from `path_provider`; `Settings` has `broker`, `port`, `clientId` and
007's `style`, and is rebuilt field by field in `ClimaStore.connectWith` and `ClimaStore.setStyle`;
`lib/mqtt_link.dart` builds an `MqttServerClient` (TCP). In a browser the file and socket calls throw at
run time (`dart:io` is unsupported there, and `path_provider` has no browser implementation of the
app-support folder). Everything else in `lib/` (store, topics, history, formats, both themes, widgets,
`lib/screens/`, `lib/original/`) is plain Dart and Flutter and runs in a browser unchanged. `mqtt_client`
10.14.0 (already a dependency) ships `MqttBrowserClient` (WebSocket, on `package:web` 1.1.1, already in
`pubspec.lock` as a transitive dependency), and `MqttServerClient` does WebSocket too (`useWebSocket = true`).

## 1. Module structure

### A. App (`lib/`, `test/`, `web/`)

| File | Holds | FR |
|---|---|---|
| `web/index.html`, `web/manifest.json`, `web/favicon.png`, `web/icons/` | Created by `flutter create --platforms=web .`; `<title>ClimaNet</title>`, manifest `name`/`short_name` "ClimaNet", `background_color`/`theme_color` `C.bg` | FR-1.a–b |
| `pubspec.yaml` | `web: ^1.1.1` as a direct dependency (same version the lock already holds) | FR-4 |
| `lib/blobs.dart` | One line: `export 'blobs_io.dart' if (dart.library.js_interop) 'blobs_web.dart';` | FR-4 |
| `lib/blobs_io.dart` | `class Blobs(Directory dir)`: `String? read(name)`, `bool write(name, text)` (temp file + rename, `false` on a file-system error); `Future<Blobs> openBlobs()` = app-support folder, created if missing (today's `main()` code) | FR-4.e |
| `lib/blobs_web.dart` | `class Blobs()`: `read`/`write` on `window.localStorage` under the key `climanet/<name>`; every access in `try` (a blocked store throws `SecurityError` on access, a full one `QuotaExceededError` on write) → `null` / `false`; `openBlobs()` returns it | FR-4.a, FR-4.c–d |
| `lib/persist.dart` | Takes `Blobs` instead of `Directory` (drops `dart:io`); `save*` return `bool`; ~~`Settings` + `transport` (`Transport { tcp, ws, wss }`), `path` and~~ `copyWith` (spec D12: no transport or path); `loadSettings(b, {required bool web})` with the per-platform defaults (§2), a new client ID on every browser load; `saveSettings(b, s, {required bool web})` leaves `clientId` out in a browser; ~~`Settings.target`, `Settings.wsUrl`; `knownPorts` and `portFor(broker, transport)`~~ (spec D12; the target is `ClimaStore.target`) | FR-2.e, FR-2.h–i, FR-3 |
| `lib/mqtt_link.dart` | `_client` typed `MqttClient?`; builds it with `makeClient(s)`; rest unchanged | FR-2, FR-5 |
| `lib/client_factory.dart` | One line: `export 'mqtt_client_io.dart' if (dart.library.js_interop) 'mqtt_client_web.dart';` | FR-2 |
| `lib/mqtt_client_io.dart` | `makeClient(s)`: TCP → `MqttServerClient.withPort(broker, id, port)` (today's line); WS/WSS → same with server `s.wsUrl`, `useWebSocket = true`, `websocketProtocols = protocolsSingleDefault`; never sets `onBadCertificate` (the platform's certificate check stays on) *(revised by spec D12, plan D13)* | FR-2, FR-5 |
| `lib/mqtt_client_web.dart` | `makeClient(s)`: `MqttBrowserClient.withPort(s.wsUrl, id, port)..websocketProtocols = protocolsSingleDefault` *(revised by spec D12, plan D13)* | FR-2, FR-5 |
| `lib/store.dart` | Constructor gets `web` and `https` (default `false`); `connectWith(broker, portText, clientId, transport, path)` returns `{brokerError, portError, pathError, transportError}` and builds the new settings with `settings.copyWith` (keeps 007's style); `setStyle` uses `copyWith` too (keeps transport and path, FR-3.h); `onConnecting`/`onDisconnected` use `settings.target`; `onSaveFailed()` logs "-- no se pudo guardar" once *(revised by spec D12, plan D13)* | FR-2.f–i, FR-3.d–e, FR-3.h, FR-4.c–d |
| `lib/screens/conexion.dart` | Tech: "transporte" row (`Segmented<Transport>`, 001 FR-5) with `TCP` only when `!store.web`; "ruta" row while WS/WSS; port filled from `portFor` on a pick; the two new error texts *(revised by spec D12, plan D13)* | FR-2.a–g |
| `lib/original/conexion.dart` | Original (007): "Transporte" row (`PillSegmented<Transport>` from `lib/original/widgets.dart`) and "Ruta" `_FieldRow` in the settings card, same rules through the same store calls *(revised by spec D12, plan D13)* | FR-2.k |
| `lib/main.dart` | `openBlobs()` instead of the folder; `loadSettings(b, web: kIsWeb)`; `ClimaStore(web: kIsWeb, https: kIsWeb && Uri.base.scheme == 'https')`; each `save*` call `|| store.onSaveFailed()`; `AppLifecycleListener(onPause, onDetach, onHide: save)`. 007's `ClimaApp`/`Shell` untouched (009 owns the shell) | FR-1.a, FR-3, FR-4.b–c |
| `test/persist_test.dart`, `test/persist_topics_test.dart`, `test/persist_history_test.dart` | `Blobs(tempDir)` instead of the directory; + transport/path rows; 007's style rows keep passing | FR-3, FR-4.e |
| `test/settings_target_test.dart` | `target`, `wsUrl`, `portFor`, `copyWith`, `loadSettings(web:)`, `saveSettings(web:)` *(revised by spec D12, plan D13)* | FR-2.e, FR-2.h–i, FR-3.a–c, FR-3.f–g |
| `test/store_transport_test.dart` | `connectWith` validation, log and failure lines, `setStyle` keeps transport, save failure *(revised by spec D12, plan D13)* | FR-2.f–j, FR-3.d–e, FR-3.h, FR-4.c–d |
| `test/conexion_test.dart`, `test/original_conexion_test.dart` | + the two rows in each style, both sides of `web` *(revised by spec D12, plan D13)* | FR-2.a–g, FR-2.k |
| `test/web/blobs_web_test.dart`, `test/web/client_web_test.dart` | Browser-only, `@TestOn('browser')`, run with `flutter test --platform chrome test/web/` | FR-4.a, FR-4.c, FR-2 |

The ESP8266 sketch (`sketch_nov20a/`) is not touched (spec D3).

### Store additions (pseudocode) — the transport parts revised by spec D12 (plan D13)

```
ClimaStore({..., web = false, https = false})
connectWith(broker, portText, clientId, transport, path) → {brokerError?, portError?, pathError?, transportError?}
  002 checks (broker, port)                                  // 002 FR-1.c–d
  transport != tcp && (!path.startsWith('/') || path.contains(' ')) → pathError "Ruta inválida"   // FR-2.f
  https && transport == ws → transportError "Página https: usa WSS"                                // FR-2.g
  no errors → settings = settings.copyWith(broker, port, clientId, transport, path); saveSettings; connect
setStyle(s)             // settings = settings.copyWith(style: s)          (007 FR-1.c, FR-3.h)
onConnecting()          // log "$ mqtt connect ${settings.target}"        (002 FR-5.a, FR-2.h)
onDisconnected(error)   // connError "No se pudo conectar a ${settings.target}"   (002 FR-2.g, FR-2.i)
onSaveFailed()          // once per store: log err "no se pudo guardar"    (FR-4.c)
```

`Settings.target`: TCP → `broker:port` (today's text, unchanged); WS/WSS → `wss://broker:port/mqtt`.
`Settings.wsUrl`: `wss://broker/mqtt` without the port: both client classes parse it and put the port in
themselves (`uri.replace(port: port)` in 10.14.0's WebSocket connections). The Original Conexión shows
`connError` as it does today, so FR-2.i holds in both styles with no Original-specific code.

## 2. Data model

`settings.json` (file on Android and Windows; the browser key `climanet/settings.json`) gains two fields.
*Spec D12:* it no longer does; `transport` and `path` are neither written nor read (a file holding them
loads with them ignored), and `knownPorts` is gone with the transport choice. The tables below are history.
`topics.json` and `history.json` are unchanged and stored the same way (`climanet/topics.json`,
`climanet/history.json` in a browser).

| Field | Type | Null | Constraint |
|---|---|---|---|
| broker | string | no | 002 |
| port | int | no | 002 |
| clientId | string | no (installed) / absent (browser, FR-3.g) | 002 |
| style | string | yes (missing → `tech`) | 007: `tech` \| `original` |
| transport | string | yes (missing → `tcp`) | `tcp` \| `ws` \| `wss`; in a browser `tcp` or missing → the browser defaults |
| path | string | yes (missing → `/mqtt`) | starts with `/`, no spaces |

```json
{"broker":"broker.emqx.io","port":8084,"style":"tech","transport":"wss","path":"/mqtt"}
```

Defaults when nothing is saved:

| Platform | broker | transport | port | path | clientId |
|---|---|---|---|---|---|
| Installed | `broker.hivemq.com` (002 FR-1.a) | tcp | 1883 | `/mqtt` | `climanet-app-xxxx`, saved |
| Browser | `broker.emqx.io` (spec D7) | wss | 8084 | `/mqtt` | `climanet-web-xxxx`, new at every load (spec D8) |

`knownPorts` (spec D4):

| Broker | tcp | ws | wss |
|---|---|---|---|
| `broker.hivemq.com` | 1883 | 8000 | 8884 |
| `broker.emqx.io` | 1883 | 8083 | 8084 |

## 3. Surface

### ~~Conexión, Tech [CONFIG] (tab 3), on top of 002 plan §3~~ (spec D12: no transporte or ruta row; 002 plan §3 as it was)

Rows, each label 12 `C.muted` in the 76 px column: "broker", **"transporte"**, "puerto", **"ruta"** (only
while WS/WSS), "client_id", then 006's topics row. "transporte": `Segmented<Transport>` with labels
"TCP", "WS", "WSS" (browser: "WS", "WSS"), 44 high, current one highlighted as in 001 plan §3; its error
text 11 `C.red` under it. "ruta": the same field look as "broker" (40 high, `C.panel`, 1 px `C.border`),
text keyboard, error text under it. A pick fills "puerto" from `knownPorts` when the broker field (trimmed)
matches a row; otherwise "puerto" is left alone. While connected the rows stay editable and apply at the
next "[ CONECTAR ]" (002 D3).

### ~~Conexión, Original settings card (007)~~ (spec D12: Broker, Puerto, Client ID as in 007)

Between "Broker" and "Puerto": "Transporte" (label as the card's other `_FieldRow` labels, then a
`PillSegmented<Transport>` "TCP" / "WS" / "WSS", browser "WS" / "WSS"). Under "Puerto" while WS/WSS: a
"Ruta" `_FieldRow` with `error:`. Error texts as in Tech ("Ruta inválida", "Página https: usa WSS"),
in the card's error style.

### Build and serve (~~local network, spec D9~~; spec D12 drops the serve step)

| Use | Command |
|---|---|
| Develop, any browser | `flutter run -d web-server --web-port 8080`, open `http://localhost:8080` (no Chrome needed) |
| Develop in a Chromium browser | `CHROME_EXECUTABLE=/usr/bin/brave flutter run -d chrome` |
| Release build | `flutter build web --release --no-web-resources-cdn` → `build/web/` |
| ~~Serve on the local network (http)~~ (spec D12) | ~~`python3 -m http.server 8080 --bind 0.0.0.0 -d build/web`; open `http://<pc-ip>:8080` from another device~~ |
| Browser-only tests | `CHROME_EXECUTABLE=/usr/bin/brave flutter test --platform chrome test/web/` |

`flutter` here is `~/fvm/versions/stable/bin/flutter` (3.44.0, 001 tasks standing warning). A public https
host is out of scope (spec §7); when the owner says yes it is a static host serving `build/web/` as is,
with `--base-href /<sub>/` under a sub-path.

### Profile changes the build makes (T01, shown to the owner)

- Areas: "App (Flutter; builds for `android/`, `windows/` and `web/`)".
- Local gates: + `flutter build web --release --no-web-resources-cdn` and the browser-only tests.
- Made-when examples: + `flutter run -d web-server` shows the screen with <the state> in a browser.

## 4. Technical decisions

- **D1 — Flutter web from this codebase.** Owner, 2026-11-20 (spec D5). The options as presented:

  | | Flutter web, same codebase | Separate web app (HTML/JS + an MQTT library) | No app (a generic MQTT web client) |
  |---|---|---|---|
  | Code to write | Transport, storage, build (this spec); layout by window size (009) | Every rule of 001–007 again (≈ 200 bullets), and their tests | None |
  | Keeping in sync | One codebase: a rule changes once, the existing tests cover both | Two codebases changed by hand for every spec | — |
  | Look and copy | Identical, both styles | Re-drawn; drifts | Raw topics, no Spanish copy, no charts, no gate UI |
  | First load | Heavy: engine (WebAssembly) + compiled app, a few MB; seconds on a slow phone link | Light, instant | Light |
  | Browser niceties | Text drawn on a canvas: no find-in-page, no browser translate, selection only where enabled | Native text, selection, find, translate | Native |
  | Testing in a browser | Shared code on the VM; a few browser-only files need a browser | All of it in a browser | — |

  The owner's condition, real responsiveness, is 009's. The first-load weight is measured at T10 (spec NFR Size).
- **D2 — Same MQTT library: `MqttBrowserClient` in a browser, `MqttServerClient` elsewhere.** Both extend
  `MqttClient`, so `MqttLink`'s callbacks, auto-reconnect, ping/pong latency (002 D5) and subscription
  code stay as they are; only the constructor differs. *Discarded:* a hand-written WebSocket MQTT client;
  a JavaScript MQTT library through interop (a second client with its own reconnect behaviour). (FR-2, FR-5)
- **D3 — Conditional imports for anything that touches `dart:io` or the browser; `kIsWeb` only for UI
  choices.** `dart:io` file and socket calls throw at run time in a browser and `package:web` does not
  compile on the VM, so a run-time `if (kIsWeb)` cannot keep both in one file. `kIsWeb` is read once in
  `main()` and passed to the store and persist (`web`, `https`), so tests set both sides. Layout never
  reads it (009 D2). (FR-2.b, FR-3.f–g, FR-4)
- **D4 — Browser storage is `localStorage`, same JSON as the files.** Synchronous like today's file reads,
  so `persist.dart` keeps its shape; a week of history is under 1 MB (005 NFR), well inside a browser's
  per-site quota (about 5 MB). *Discarded:* `shared_preferences` (would also move the installed app's
  data: a migration for no gain; 002 D7 turned it down already); IndexedDB (asynchronous, more code, no
  need at this size); memory only (forgets the broker at every reload). (FR-4)
- **D5 — The installed app keeps its files, names and format; only the writing moves behind `Blobs`.**
  All three files are now written temp-file-then-rename (history already was, 005 plan D4); a
  settings or topics write can no longer be cut in half either. (FR-4.e)
- **D6 — Transport and path go in `settings.json`, not `topics.json`.** *(Spec D12: they go nowhere now.)* They describe the broker
  connection (with broker, port and client ID), and 006 FR-3 resubscribes on a topic save without
  reconnecting; a transport in the topic set would make a topic save reconnect. (FR-3)
- **D7 — Release build bundles the engine files (`--no-web-resources-cdn`), default renderer.** By default
  a Flutter web page downloads its engine from Google's CDN; bundling makes the site work on a network
  without internet access to that CDN and keeps visitors' requests off third parties (spec NFR Privacy).
  The WebAssembly build (`--wasm`) waits (T12). (FR-1.a)
- **D8 — Testing.** Everything shared runs on the VM with `flutter test`: settings, targets, port table,
  validation, log lines, the Conexión rows in both styles (both sides of `web` and `https`), and the
  persist round trips through `blobs_io.dart`. The two browser-only files get small `@TestOn('browser')`
  tests run with `--platform chrome` (Chrome is not installed here; a Chromium browser through
  `CHROME_EXECUTABLE` is expected to work, checked in T04). The transport bridge (FR-5) and the full app
  in a browser are live checks against the public broker under a random topic prefix (as 004/005 did),
  recorded in spec §10. *Discarded:* `integration_test` with chromedriver (a driver install and a harness
  for checks a person does once). (all)
- **D9 — 007 is built: `Settings.copyWith`, and the Original Conexión gets the rows.** *(Spec D12: `copyWith` stays for broker, port, client ID and style; the rows are gone.)* Reconciled
  2026-11-20 against `5f757e2`. `connectWith` and `setStyle` rebuild `Settings` from named fields; with two
  more fields each would silently drop what it does not name (a style switch would reset WSS to TCP), so
  both go through one `copyWith`. `lib/original/conexion.dart` has its own `_FieldRow` controllers for
  broker, port and client ID; the two rows follow them (T07). 007's `Shell` (with its `nav` slot and
  style swap) is not touched here; 009 reworks it. (FR-2.k, FR-3.h)
- **D10 — Browser client ID new at every load, not saved.** Spec D8. `loadSettings(web: true)` ignores a
  stored `clientId` and `saveSettings(web: true)` writes none. (FR-3.f–g)
- **D11 — WebSocket subprotocol `mqtt` only (`protocolsSingleDefault`).** Both public brokers answered the
  upgrade with `mqtt` (spec D3); some brokers refuse the library's default list of three; the single
  entry is the library's own fix for that. (FR-2, FR-5)
- **D12 — `onHide` saves on every platform.** On Android a hidden state comes just before paused, so the
  phone saves twice at most; no platform branch in `main()`. (FR-4.b, spec D11)
- **D13 — Transport fixed per platform in code (spec D12, 2026-11-20).** `Settings` is broker, port,
  client ID and style; `copyWith` names those four. `mqtt_client_io.dart` builds
  `MqttServerClient.withPort(broker, id, port)` (plain TCP); `mqtt_client_web.dart` builds
  `MqttBrowserClient.withPort('wss://<broker>/mqtt', id, port)` with D11's subprotocol. `ClimaStore.web`
  picks the text of the log and failure lines (`ClimaStore.target`: `wss://broker:port/mqtt` in a browser,
  `broker:port` installed); the `https` flag, `knownPorts`, `portFor`, `Settings.target` and
  `Settings.wsUrl` are gone. `connectWith(broker, portText, clientId)` returns `{brokerError, portError}`
  as in 002. `loadSettings` reads broker, port, style (and the installed client ID) and nothing else, so
  a file with `transport`/`path` loads with them ignored. (FR-2.h–j, FR-2.l–n, FR-3.i)

## 5. Test strategy

VM tests build the store with recording closures (002 plan §5); persist tests use `Blobs(tempDir)`;
widget tests pump `ConexionScreen` (both styles) at 390×844. Browser-only tests run in a browser. Names
cite `008 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | Live check (T09): `flutter run -d web-server`, open in a browser / Then the Panel with top and tab bars | event |
| FR-1.b | `grep -c '<title>ClimaNet</title>' web/index.html` = 1; live check: the tab reads "ClimaNet" | both sides |
| FR-1.c | The whole VM suite passes unchanged; live check (T09) walks the four tabs, the topic editor and both styles in a browser | both sides |
| FR-1.d | Live check (T11, after 009): the served site at 390, 768 and 1920 px wide shows 009's layout for each, no fixed phone column in Tech | both sides |
| ~~FR-2.a~~ | ~~`web: false` / Then "transporte" between "broker" and "puerto" with TCP, WS, WSS~~ (spec D12) | positive |
| ~~FR-2.b~~ | ~~`web: true` / Then WS and WSS, no TCP; `web: false` / Then TCP present~~ (spec D12) | both sides |
| ~~FR-2.c~~ | ~~Transport WSS / Then a "ruta" field reading `/mqtt`~~ (spec D12) | state |
| ~~FR-2.d~~ | ~~Transport TCP / Then no "ruta" field~~ (spec D12) | state |
| ~~FR-2.e~~ | ~~broker `broker.emqx.io`, pick WSS / Then port 8084; WS / Then 8083; broker `b.example.com`, pick WSS / Then port unchanged~~ (spec D12) | event |
| ~~FR-2.f~~ | ~~WSS, ruta `mqtt` then `/a b` / When Conectar / Then no connect, "Ruta inválida"; TCP with ruta `mqtt` / Then connects~~ (spec D12) | negative |
| ~~FR-2.g~~ | ~~`https: true`, WS / When Conectar / Then no connect, "Página https: usa WSS"; `https: false`, WS / Then connects~~ (spec D12) | negative |
| FR-2.h | Settings WSS b.example.com 8084 `/mqtt` / When `onConnecting` / Then last line "$ mqtt connect wss://b.example.com:8084/mqtt"; TCP / Then "$ mqtt connect b.example.com:1883" | event |
| FR-2.i | WSS settings / When `onDisconnected('refused')` / Then "No se pudo conectar a wss://b.example.com:8084/mqtt" | negative |
| FR-2.j | WSS settings, `onConnected`, 3 messages, `onLatency(40)` / Then "rx 3", "lat 40ms", "desde HH:MM" | state |
| ~~FR-2.k~~ | ~~Style Original / Then "Transporte" between "Broker" and "Puerto"; WSS → "Ruta"; ruta `mqtt` + Conectar → "Ruta inválida"; style Tech / Then the Original rows absent~~ (spec D12) | both sides |
| FR-2.l | `test/web/client_web_test.dart`: browser client server `wss://broker.emqx.io/mqtt`, port 8084 | positive |
| FR-2.m | installed `makeClient` → `MqttServerClient`, server = broker, saved port, `useWebSocket` false | positive |
| FR-2.n | Both styles / Then broker, port, client ID; no transporte/ruta/TCP/WS/WSS; port 8883 typed + Conectar → connects on 8883 | both sides |
| FR-3.a | `loadSettings(emptyBlobs, web: true)` / Then `broker.emqx.io`, wss, 8084, `/mqtt` (spec D12: transport and path no longer fields; the rest checked) | event |
| FR-3.b | Blob `{"broker":"x","port":1884,"clientId":"y","style":"original"}`, `web: false` / Then tcp, `/mqtt`, x, 1884, y, original (spec D12: transport and path no longer fields; the rest checked) | event |
| FR-3.c | Empty blobs, `web: false` / Then hivemq, tcp, 1883, `/mqtt`, id `^climanet-app-` (spec D12: transport and path no longer fields; the rest checked) | event |
| ~~FR-3.d~~ | ~~Fields WS `/ws` / When Conectar / Then `saveSettings` got transport ws, path `/ws`~~ (spec D12) | event |
| ~~FR-3.e~~ | ~~Connected, transport changed to WS / Then no connect call, status unchanged~~ (spec D12) | state |
| FR-3.f | Blob with `clientId: "y"`, `web: true`, two loads / Then neither id is `y`, both match `^climanet-web-[0-9a-f]{4}$` | event |
| FR-3.g | `saveSettings(b, s, web: true)` / Then the stored JSON has no `clientId`; `web: false` / Then it has | both sides |
| ~~FR-3.h~~ | ~~Settings WSS `/ws` / When `setStyle(original)` / Then `saveSettings` got wss, `/ws`, original~~ (spec D12) | event |
| FR-3.i | `settings.json` with `transport: ws`, `path: /ws` / When loaded, installed and browser / Then broker, port, style kept, no crash; the next save has no such keys | negative |
| FR-4.a | Browser test: `write('settings.json', s)` then a new `Blobs().read` / Then `s`; live check: reload keeps a changed broker and the history | event |
| FR-4.b | Live check (T09): history count before and after switching tabs then closing and reopening | event |
| FR-4.c | `onSaveFailed()` twice / Then one "-- no se pudo guardar" line; browser test: `write` with a value over the quota / Then `false` | negative |
| FR-4.d | Store built, `saveSettings` returns false / When Conectar / Then connects with the new settings, `store.settings` holds them | negative |
| FR-4.e | Files written by today's `persist.dart` (fixtures of the current JSON, with and without `style`) / When loaded through `Blobs(dir)` / Then equal | event |
| FR-5.a | Live check (T10): web build over WSS and over WS, a TCP client publishes temp/hum/estado under a random prefix / Then the Panel shows them | event |
| FR-5.b | Live check (T10): toggle the gate in the browser / Then the TCP client receives `compuerta/set` | event |

## 6. Build order

1. Web platform files and the build (T01).
2. Settings fields, defaults and `copyWith`; `Blobs` and persist on it (T02–T04).
3. Store validation and lines; Tech and Original Conexión rows; the client factory (T05–T08).
4. Wiring, live checks in a browser and across transports (T09–T10).
5. Then `009-responsive-layout`.
6. The local-network release, after 009 (T11).

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 web/, main; §3 Build and serve; §4 D1, D7; §5; 009 |
| FR-2 | §1 persist, store, conexion (both styles), client factory, link; §2 knownPorts; §3 Conexión; §4 D2, D3, D9, D11, D13; §5 |
| FR-3 | §1 persist, store, main; §2; §4 D6, D9, D10, D13; §5 |
| FR-4 | §1 blobs, persist, store, main; §2; §4 D4, D5, D12; §5 |
| FR-5 | §1 client factory, link; §4 D2, D11; §5 |

# 008 — Web version · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

This plan assumes the stack of D1 (Flutter web from this codebase), which waits for the owner's answer
to spec Q1. If the owner picks another stack, this plan is rewritten; the spec stays.

Read 2026-11-20 from the code at `d7294fe`: `lib/persist.dart` imports `dart:io` and reads files in the
directory `main()` gets from `path_provider`; `lib/mqtt_link.dart` builds an `MqttServerClient` (TCP).
In a browser both throw at run time (`dart:io` file and socket calls are unsupported there, and
`path_provider` has no browser implementation of the app-support folder). Everything else in `lib/`
(store, topics, history, formats, theme, widgets, screens) is plain Dart and Flutter and runs in a
browser unchanged. `mqtt_client` 10.14.0 (already a dependency) ships `MqttBrowserClient` (WebSocket,
on `package:web` 1.1.1, already in `pubspec.lock` as a transitive dependency), and `MqttServerClient`
does WebSocket too (`useWebSocket = true`).

## 1. Module structure

### A. App (`lib/`, `test/`, `web/`)

| File | Holds | FR |
|---|---|---|
| `web/index.html`, `web/manifest.json`, `web/favicon.png`, `web/icons/` | Created by `flutter create --platforms=web .`; `<title>ClimaNet</title>`, manifest `name`/`short_name` "ClimaNet", `background_color`/`theme_color` `C.bg` | FR-1.a–b |
| `pubspec.yaml` | `web: ^1.1.1` as a direct dependency (same version the lock already holds) | FR-4 |
| `lib/blobs.dart` | One line: `export 'blobs_io.dart' if (dart.library.js_interop) 'blobs_web.dart';` | FR-4 |
| `lib/blobs_io.dart` | `class Blobs(Directory dir)`: `String? read(name)`, `bool write(name, text)` (temp file + rename, `false` on a file-system error); `Future<Blobs> openBlobs()` = app-support folder, created if missing (today's `main()` code) | FR-4.e |
| `lib/blobs_web.dart` | `class Blobs()`: `read`/`write` on `window.localStorage` under the key `climanet/<name>`; every access in `try` (a blocked store throws `SecurityError` on access, a full one `QuotaExceededError` on write) → `null` / `false`; `openBlobs()` returns it | FR-4.a, FR-4.c–d |
| `lib/persist.dart` | Takes `Blobs` instead of `Directory` (drops `dart:io`); `save*` return `bool`; `Settings` + `transport` (`Transport { tcp, ws, wss }`) and `path`; `loadSettings(b, {required bool web})` with the per-platform defaults (§2); `Settings.target` (the text the log and the failure line show); `knownPorts` table and `portFor(broker, transport)` | FR-2.e, FR-2.h–i, FR-3 |
| `lib/mqtt_link.dart` | `_client` typed `MqttClient?`; builds it with `makeClient(s)`; rest unchanged | FR-2, FR-5 |
| `lib/mqtt_client_io.dart` | `makeClient(s)`: TCP → `MqttServerClient.withPort(broker, id, port)` (today's line); WS/WSS → same with server `s.wsUrl`, `useWebSocket = true`, `websocketProtocols = protocolsSingleDefault`; never sets `onBadCertificate` (the platform's certificate check stays on) | FR-2, FR-5 |
| `lib/mqtt_client_web.dart` | `makeClient(s)`: `MqttBrowserClient.withPort(s.wsUrl, id, port)..websocketProtocols = protocolsSingleDefault` | FR-2, FR-5 |
| `lib/client_factory.dart` | One line: `export 'mqtt_client_io.dart' if (dart.library.js_interop) 'mqtt_client_web.dart';` | FR-2 |
| `lib/store.dart` | Constructor gets `web` and `https` (default `false`); `connectWith(broker, portText, clientId, transport, path)` returns `{brokerError, portError, pathError, transportError}`; `onConnecting`/`onDisconnected` use `settings.target`; `onSaveFailed()` logs "-- no se pudo guardar" once | FR-2.f–i, FR-3.d–e, FR-4.c–d |
| `lib/screens/conexion.dart` | "transporte" row (`Segmented<Transport>`, 001 FR-5) with `TCP` only when `!store.web`; "ruta" row while WS/WSS; port filled from `portFor` on a pick; the two new error texts | FR-2.a–g |
| `lib/main.dart` | `openBlobs()` instead of the folder; `loadSettings(b, web: kIsWeb)`; `ClimaStore(web: kIsWeb, https: kIsWeb && Uri.base.scheme == 'https')`; each `save*` call `|| store.onSaveFailed()`; `AppLifecycleListener(onPause, onDetach, onHide: save)` | FR-1.a, FR-3, FR-4.b–c |
| `test/persist_test.dart`, `test/persist_topics_test.dart`, `test/persist_history_test.dart` | `Blobs(tempDir)` instead of the directory; + transport/path rows | FR-3, FR-4.e |
| `test/settings_target_test.dart` | `target`, `wsUrl`, `portFor`, `loadSettings(web:)` | FR-2.e, FR-2.h–i, FR-3.a–c |
| `test/store_transport_test.dart` | `connectWith` validation, log and failure lines, save failure | FR-2.f–j, FR-3.d–e, FR-4.c–d |
| `test/conexion_test.dart` | + the two rows, both sides of `web` | FR-2.a–g |
| `test/web/blobs_web_test.dart`, `test/web/client_web_test.dart` | Browser-only, `@TestOn('browser')`, run with `flutter test --platform chrome test/web/` | FR-4.a, FR-4.c, FR-2 |

The ESP8266 sketch (`sketch_nov20a/`) is not touched (spec D3).

### Store additions (pseudocode)

```
ClimaStore({..., web = false, https = false})
connectWith(broker, portText, clientId, transport, path) → {brokerError?, portError?, pathError?, transportError?}
  002 checks (broker, port)                                  // 002 FR-1.c–d
  transport != tcp && (!path.startsWith('/') || path.contains(' ')) → pathError "Ruta inválida"   // FR-2.f
  https && transport == ws → transportError "Página https: usa WSS"                                // FR-2.g
  no errors → settings = Settings(broker, port, id, transport, path [, style kept]); saveSettings; connect
onConnecting()          // log "$ mqtt connect ${settings.target}"        (002 FR-5.a, FR-2.h)
onDisconnected(error)   // connError "No se pudo conectar a ${settings.target}"   (002 FR-2.g, FR-2.i)
onSaveFailed()          // once per store: log err "no se pudo guardar"    (FR-4.c)
```

`Settings.target`: TCP → `broker:port` (today's text, unchanged); WS/WSS → `wss://broker:port/mqtt`.
`Settings.wsUrl`: `wss://broker/mqtt` without the port: both client classes parse it and put the port in
themselves (`uri.replace(port: port)` in 10.14.0's WebSocket connections).

## 2. Data model

`settings.json` (file on Android and Windows; the browser key `climanet/settings.json`) gains two fields.
`topics.json` and `history.json` are unchanged and stored the same way (`climanet/topics.json`,
`climanet/history.json` in a browser).

| Field | Type | Null | Constraint |
|---|---|---|---|
| broker | string | no | 002 |
| port | int | no | 002 |
| clientId | string | no (installed) / not saved (browser, D10) | 002 |
| transport | string | yes (missing → `tcp`) | `tcp` \| `ws` \| `wss`; in a browser `tcp` or missing → the browser defaults |
| path | string | yes (missing → `/mqtt`) | starts with `/`, no spaces |
| style | string | yes | 007's field, if built; kept as is |

```json
{"broker":"broker.hivemq.com","port":8884,"transport":"wss","path":"/mqtt"}
```

Defaults when nothing is saved:

| Platform | broker | transport | port | path | clientId |
|---|---|---|---|---|---|
| Installed | `broker.hivemq.com` (002 FR-1.a) | tcp | 1883 | `/mqtt` | `climanet-app-xxxx`, saved |
| Browser | `broker.hivemq.com` (Q2) | wss | 8884 | `/mqtt` | `climanet-web-xxxx`, new each load (Q3) |

`knownPorts` (spec D4):

| Broker | tcp | ws | wss |
|---|---|---|---|
| `broker.hivemq.com` | 1883 | 8000 | 8884 |
| `broker.emqx.io` | 1883 | 8083 | 8084 |

## 3. Surface

### Conexión [CONFIG] (tab 3), on top of 002 plan §3

Rows, each label 12 `C.muted` in the 76 px column: "broker", **"transporte"**, "puerto", **"ruta"** (only
while WS/WSS), "client_id", then 006's topics row. "transporte": `Segmented<Transport>` with labels
"TCP", "WS", "WSS" (browser: "WS", "WSS"), 44 high, current one highlighted as in 001 plan §3; its error
text 11 `C.red` under it. "ruta": the same field look as "broker" (40 high, `C.panel`, 1 px `C.border`),
text keyboard, error text under it. A pick fills "puerto" from `knownPorts` when the broker field (trimmed)
matches a row; otherwise "puerto" is left alone. While connected the rows stay editable and apply at the
next "[ CONECTAR ]" (002 D3).

### Build and serve

| Use | Command |
|---|---|
| Develop, any browser | `flutter run -d web-server --web-port 8080`, open `http://localhost:8080` (no Chrome needed) |
| Develop in a Chromium browser | `CHROME_EXECUTABLE=/usr/bin/brave flutter run -d chrome` |
| Release build | `flutter build web --release --no-web-resources-cdn` → `build/web/` (add `--base-href /<sub>/` when served under a sub-path) |
| Serve on the local network (http) | `python3 -m http.server 8080 -d build/web` |
| Browser-only tests | `CHROME_EXECUTABLE=/usr/bin/brave flutter test --platform chrome test/web/` |
| Public https | per spec Q5 (static host: GitHub Pages, Netlify or Cloudflare Pages serve `build/web/` as is) |

`flutter` here is `~/fvm/versions/stable/bin/flutter` (3.44.0, 001 tasks standing warning).

### Profile changes the build makes (T01, shown to the owner)

- Areas: "App (Flutter; builds for `android/`, `windows/` and `web/`)".
- Local gates: + `flutter build web --release --no-web-resources-cdn` and the browser-only tests.
- Made-when examples: + `flutter run -d web-server` shows the screen with <the state> in a browser.

## 4. Technical decisions

- **D1 — Flutter web from this codebase (recommended; waits for spec Q1).** The three options:

  | | Flutter web, same codebase | Separate web app (HTML/JS + an MQTT library) | No app (a generic MQTT web client) |
  |---|---|---|---|
  | Code to write | Transport, storage, build (this spec); wide layout (009) | Every rule of 001–007 again (≈ 200 bullets), and their tests | None |
  | Keeping in sync | One codebase: a rule changes once, 230+ existing tests cover both | Two codebases changed by hand for every spec | — |
  | Look and copy | Identical, including 007 when built | Re-drawn; drifts | Raw topics, no Spanish copy, no charts, no gate UI |
  | First load | Heavy: engine (WebAssembly) + compiled app, a few MB; seconds on a slow phone link | Light, instant | Light |
  | Browser niceties | Text drawn on a canvas: no find-in-page, no browser translate, selection only where enabled | Native text, selection, find, translate | Native |
  | Testing in a browser | Shared code on the VM; a few browser-only files need a browser | All of it in a browser | — |

  The rules are the product and they are already specified, built and tested once; a second
  implementation doubles every future spec. The first-load weight is the real cost; it is measured at
  T09 (spec NFR Size). *Discarded:* separate web app (double maintenance), generic client (not the
  product: no history, no gate controls, no Spanish).
- **D2 — Same MQTT library: `MqttBrowserClient` in a browser, `MqttServerClient` elsewhere.** Both extend
  `MqttClient`, so `MqttLink`'s callbacks, auto-reconnect, ping/pong latency (002 D5) and subscription
  code stay as they are; only the constructor differs. *Discarded:* a hand-written WebSocket MQTT client;
  a JavaScript MQTT library through interop (a second client with its own reconnect behaviour). (FR-2, FR-5)
- **D3 — Conditional imports for anything that touches `dart:io` or the browser; `kIsWeb` only for UI
  choices.** `dart:io` file and socket calls throw at run time in a browser and `package:web` does not
  compile on the VM, so a run-time `if (kIsWeb)` cannot keep both in one file. `kIsWeb` is read once in
  `main()` and passed to the store (`web`, `https`), so tests set both sides. (FR-2.b, FR-4)
- **D4 — Browser storage is `localStorage`, same JSON as the files.** Synchronous like today's file reads,
  so `persist.dart` keeps its shape; a week of history is under 1 MB (005 NFR), well inside a browser's
  per-site quota (about 5 MB). *Discarded:* `shared_preferences` (would also move the installed app's
  data: a migration for no gain; 002 D7 turned it down already); IndexedDB (asynchronous, more code, no
  need at this size); memory only (forgets the broker at every reload). (FR-4)
- **D5 — The installed app keeps its files, names and format; only the writing moves behind `Blobs`.**
  All three files are now written temp-file-then-rename (history already was, 005 plan D4); a
  settings or topics write can no longer be cut in half either. (FR-4.e)
- **D6 — Transport and path go in `settings.json`, not `topics.json`.** The brief offered either. They
  describe the broker connection (with broker, port and client ID), and 006 FR-3 resubscribes on a topic
  save without reconnecting; a transport in the topic set would make a topic save reconnect. (FR-3)
- **D7 — Release build bundles the engine files (`--no-web-resources-cdn`), default renderer.** By default
  a Flutter web page downloads its engine from Google's CDN; bundling makes the site work on networks
  that block it and keeps visitors' requests off third parties (spec NFR Privacy). The WebAssembly build
  (`--wasm`) is faster but wants extra server headers for its best mode; it waits (T11). (FR-1.a)
- **D8 — Testing.** Everything shared runs on the VM with `flutter test`: settings, targets, port table,
  validation, log lines, the Conexión rows (both sides of `web` and `https`), and the persist round trips
  through `blobs_io.dart`. The two browser-only files get small `@TestOn('browser')` tests run with
  `--platform chrome` (Chrome is not installed here; a Chromium browser through `CHROME_EXECUTABLE` is
  expected to work, checked in T04). The transport bridge (FR-5) and the full app in a browser are live
  checks against the public broker under a random topic prefix (as 004/005 did), recorded in spec §10.
  *Discarded:* `integration_test` with chromedriver (a driver install and a harness for checks a person
  does once). (all)
- **D9 — Build after 007 merges.** 007 is being built in parallel and touches the same files (`Settings`,
  `persist.dart`, `conexion.dart`, `main.dart`); building second avoids a three-way merge. If 007 is in,
  T07 adds "transporte" and "ruta" to the Original Conexión card in that card's field look; if 008 lands
  first, 007's Original Conexión needs the two rows (flagged to the coordinator, 007 is not edited here).
- **D10 — Browser client ID is new at every load and not saved (pending spec Q3).** Two tabs with one
  saved ID would knock each other off the broker forever (each reconnect drops the other). If the owner
  answers "save it", `saveSettings` keeps `clientId` in a browser too and spec §6's two-tab row becomes a
  known limit.
- **D11 — WebSocket subprotocol `mqtt` only (`protocolsSingleDefault`).** Both public brokers answered the
  upgrade with `mqtt` (spec D3); some brokers refuse the library's default list of three; the single
  entry is the library's own fix for that. (FR-2, FR-5)
- **D12 — `onHide` saves on every platform.** On Android a hidden state comes just before paused, so the
  phone saves twice at most; no platform branch in `main()`. (FR-4.b, spec D6)

## 5. Test strategy

VM tests build the store with recording closures (002 plan §5); persist tests use `Blobs(tempDir)`;
widget tests pump `ConexionScreen` at 390×844. Browser-only tests run in a browser. Names cite
`008 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | Live check (T08): `flutter run -d web-server`, open in a browser / Then the Panel with top and bottom bars | event |
| FR-1.b | `grep -c '<title>ClimaNet</title>' web/index.html` = 1; live check: the tab reads "ClimaNet" | both sides |
| FR-1.c | The whole VM suite passes unchanged; live check (T08) walks the four tabs and the topic editor in a browser | both sides |
| FR-2.a | `web: false` / Then "transporte" between "broker" and "puerto" with TCP, WS, WSS | positive |
| FR-2.b | `web: true` / Then WS and WSS, no TCP; `web: false` / Then TCP present | both sides |
| FR-2.c | Transport WSS / Then a "ruta" field reading `/mqtt` | state |
| FR-2.d | Transport TCP / Then no "ruta" field | state |
| FR-2.e | broker `broker.emqx.io`, pick WSS / Then port 8084; WS / Then 8083; broker `b.example.com`, pick WSS / Then port unchanged | event |
| FR-2.f | WSS, ruta `mqtt` then `/a b` / When Conectar / Then no connect, "Ruta inválida"; TCP with ruta `mqtt` / Then connects | negative |
| FR-2.g | `https: true`, WS / When Conectar / Then no connect, "Página https: usa WSS"; `https: false`, WS / Then connects | negative |
| FR-2.h | Settings WSS b.example.com 8884 `/mqtt` / When `onConnecting` / Then last line "$ mqtt connect wss://b.example.com:8884/mqtt"; TCP / Then "$ mqtt connect b.example.com:1883" | event |
| FR-2.i | WSS settings / When `onDisconnected('refused')` / Then "No se pudo conectar a wss://b.example.com:8884/mqtt" | negative |
| FR-2.j | WSS settings, `onConnected`, 3 messages, `onLatency(40)` / Then "rx 3", "lat 40ms", "desde HH:MM" | state |
| FR-3.a | `loadSettings(emptyBlobs, web: true)` / Then hivemq, wss, 8884, `/mqtt`, id `^climanet-web-[0-9a-f]{4}$`; two loads / Then two ids | event |
| FR-3.b | Blob `{"broker":"x","port":1884,"clientId":"y"}`, `web: false` / Then tcp, `/mqtt`, x, 1884, y | event |
| FR-3.c | Empty blobs, `web: false` / Then hivemq, tcp, 1883, `/mqtt`, id `^climanet-app-` | event |
| FR-3.d | Fields WS `/ws` / When Conectar / Then `saveSettings` got transport ws, path `/ws` (and no clientId when `web: true`, D10) | event |
| FR-3.e | Connected, transport changed to WS / Then no connect call, status unchanged | state |
| FR-4.a | Browser test: `write('settings.json', s)` then a new `Blobs().read` / Then `s`; live check: reload keeps a changed broker and the history | event |
| FR-4.b | Live check (T08): history count before and after switching tabs then closing and reopening | event |
| FR-4.c | `onSaveFailed()` twice / Then one "-- no se pudo guardar" line; browser test: `write` with a value over the quota / Then `false` | negative |
| FR-4.d | Store built, `saveSettings` returns false / When Conectar / Then connects with the new settings, `store.settings` holds them | negative |
| FR-4.e | Files written by today's `persist.dart` (fixtures of the current JSON) / When loaded through `Blobs(dir)` / Then equal | event |
| FR-5.a | Live check (T09): web build over WSS and over WS, a TCP client publishes temp/hum/estado under a random prefix / Then the Panel shows them | event |
| FR-5.b | Live check (T09): toggle the gate in the browser / Then the TCP client receives `compuerta/set` | event |

## 6. Build order

1. Web platform files and the build (T01).
2. Settings fields and defaults; `Blobs` and persist on it (T02–T04).
3. Store validation and lines; Conexión rows; the client factory (T05–T07).
4. Wiring, live checks in a browser and across transports (T08–T09).
5. Hosting, after spec Q5 (T10).

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 web/, main; §3 Build and serve; §4 D1, D7; §5 |
| FR-2 | §1 persist, store, conexion, client factory, link; §2 knownPorts; §3 Conexión; §4 D2, D3, D11; §5 |
| FR-3 | §1 persist, store, main; §2; §4 D6, D10; §5 |
| FR-4 | §1 blobs, persist, store, main; §2; §4 D4, D5, D12; §5 |
| FR-5 | §1 client factory, link; §4 D2, D11; §5 |

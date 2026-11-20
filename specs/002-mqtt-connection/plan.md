# 002 — MQTT connection · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

Revised 2026-11-19 to the *Tech / ASCII* style (001 D5): status copy, terminal log (FR-5), top bar
(FR-6), topic list struck (FR-3). Round 1 built the original Conexión screen; it is at the git tag
`original-style`.

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/store.dart` | `ClimaStore extends ChangeNotifier`: connection state, settings, `connectWith` validation, message counter, topic registry and `onMessage` dispatch, `publishFor`, the log (`LogLine` list, newest 50) | FR-1.c–d,g, FR-2.e–g,i–l, FR-4.b–c, FR-5 |
| `lib/persist.dart` | `Settings`, `loadSettings(dir)`, `saveSettings(dir, s)` on `settings.json` | FR-1.a–b |
| `lib/mqtt_link.dart` | Wraps `MqttServerClient`: connect/disconnect, subscribe on connect (calls `store.onSubscribed`), publish with retain, ping/pong latency, auto-reconnect; calls the store's connection callbacks | FR-1.e–f, FR-2.d,g–h,k–l, FR-4.a–b, FR-5.c |
| `lib/top_bar.dart` | `TopBar(store, index, goTo)`: prompt with the tab's path, online indicator → `goTo(3)` | FR-6 |
| `lib/screens/conexion.dart` | `ConexionScreen(store)` | FR-1.b–d,g, FR-2.e–g,i–l, FR-5.i |
| `lib/main.dart` | `main()`: `getApplicationSupportDirectory()`, load settings, build store + link, connect; `ClimaApp(screens:, top:)` with tab 3 → `ConexionScreen` and `top: (i, goTo) => TopBar(store, i, goTo)` | FR-1.a,e, FR-6.a |
| `pubspec.yaml` | `mqtt_client`, `path_provider` (+ `path_provider_android: 2.2.23` override, see D9) | — |
| `test/store_connection_test.dart`, `test/persist_test.dart`, `test/conexion_test.dart`, `test/top_bar_test.dart` | §5 | all |

### Store shape (pseudocode) — later specs add fields and handlers, never change these

```
ClimaStore({publish: (topic, payload, retain) → void,
            connect: (Settings) → void, disconnect: () → void,
            saveSettings: (Settings) → void, clock: () → DateTime = DateTime.now,
            settings: Settings})
  conn: disconnected | connecting | connected;  connError: String?
  latencyMs: int?;  msgCount: int;  connectedAt: DateTime?
  topics: List<TopicDef{name, dir: sub|pub, retain, handler: (payload, now) → void}>
  log: List<LogLine{kind: cmd|ok|rx|tx|err, text, value, time}>   // newest last, max 50 (FR-5.j)
  register(TopicDef)                       // called by 003/004 when the store is built
  connectWith(broker, portText, clientId) → {brokerError?, portError?}   // FR-1.b–d
  disconnectNow()                          // log "$ mqtt disconnect" (FR-5.f)
  publishFor(topic, payload)               // uses the TopicDef's retain; log → line (FR-4.b, FR-5.e)
  onMessage(topic, payload)                // msgCount++, log ← line, handler(payload, clock()) (FR-2.e, FR-4.c, FR-5.d)
  onConnecting()                           // log "$ mqtt connect b:p" (FR-5.a)
  onConnected()                            // log "OK CONNACK id=…" (FR-5.b)
  onSubscribed(topic)                      // log "$ mqtt sub topic" (FR-5.c)
  onDisconnected(error?)                   // error → "-- no se pudo conectar"; was connected → "-- conexión cerrada" (FR-5.g–h)
  onLatency(ms)
```

Tests build the store with closures that record calls and a fixed `clock`; no MQTT, no files.

## 2. Data model

`settings.json` in the app-support directory.

| Field | Type | Null | Constraint |
|---|---|---|---|
| broker | string | no | non-empty, trimmed |
| port | int | no | 1–65535 |
| clientId | string | no | default `climanet-app-<4 hex>` |

```json
{"broker":"broker.hivemq.com","port":1883,"clientId":"climanet-app-7f3a"}
```

The log lives in memory only (≤ 50 lines).

## 3. Surface

### Top bar (every tab), artboards' `<header>`

44 high, 1 px `C.border` bottom line. Left (padding 16): "climanet" 12/700 `C.green` + "@arica:" and the
path 12 `C.muted` (`~$`, `~/historial$`, `~/compuerta$`, `~/mqtt$` by tab index). Right: a 44 high cell
with a 1 px `C.border` left line, padding 0 16, `Blink(1.6 s)` dot + label 12/700: "● EN LÍNEA"
`C.green` / "● SIN CONEXIÓN" `C.red`; tapping it calls `goTo(3)`; semantics label "Conexión".

### Screen — tab 3 "CONEXIÓN", artboard `Tech-Conexion.dc.html`

Top to bottom, 16 px gaps, padding 14/16/12:
- `TitleBlock("mismo broker que la estación", "CONEXIÓN_MQTT")`.
- `TermBox("[ESTADO]")`: row of status 20/700 ("● CONECTADO" `C.green` | "◌ CONECTANDO…" `C.muted` | "● DESCONECTADO" `C.red`) and a `TermButton` — connected: "[ DESCONECTAR ]" outline in `C.border2` with `C.text`; otherwise "[ CONECTAR ]" filled `C.green` (disabled while connecting). Under it, when not connected and `connError != null`, the failure line 11 `C.red`. Then a 1 px dashed `C.border` separator and three equal cells 11 `C.muted`: "lat " + value, "rx " + value, "desde " + value (right-aligned), values `C.text`.
- `TermBox("[CONFIG]")`: three rows, label 12 `C.muted` in a 76 px column ("broker", "puerto", "client_id"), field 40 high (44 hit), `C.panel` fill, 1 px `C.border`, radius 2, 13 `C.text`, padding 0 10; "puerto" uses the number keyboard; `errorText` 11 `C.red` under its field.
- `TermBox("[TERMINAL]", legendColor: C.muted, fill: C.panel)`: the newest 10 log lines, 11.5 px, line height 1.45, one line each, no wrap: a 3-character prefix 700 (`$` `C.green`, `OK` `C.green`, `←` `C.green`, `→` `C.cyan`, `--` `C.red`), text (topic or message; `C.text`, `OK` lines `C.muted`, `--` lines `C.red`) with ellipsis, value 700 `C.amber` right; last row "$" + `Blink(0.5 s)` "█" in `C.green`.

## 4. Technical decisions

- **D1 — One `ChangeNotifier` store; each screen wraps its body in `ListenableBuilder(store)`.** Changed in round 1: the Shell builds its screens once (001 FR-2.d), so a builder above the Shell would not rebuild them. *Discarded:* provider/riverpod/bloc — one store, four screens. (all)
- **D2 — `mqtt_client` (`MqttServerClient`, TCP, MQTT 3.1.1).** Runs on Android and Windows, has auto-reconnect and ping/pong callbacks. *Discarded:* `mqtt5_client` (station speaks 3.1.1 at most), a hand-rolled client. (FR-1, FR-2, FR-4)
- **D3 — The store gets `publish`/`connect`/`disconnect`/`saveSettings` closures, not an interface.** `MqttLink` is the only real implementation; tests pass recording closures. (all store FRs)
- **D4 — Topic registry with per-topic handlers.** 003 and 004 call `register` at startup; this spec's code never names a feature topic. (FR-4)
- **D5 — Latency = stopwatch between `pingCallback` and `pongCallback`, keep-alive 20 s.** Confirmed in round 1: mqtt_client 10.14.0 has both callbacks. (FR-2.l)
- **D6 — `autoReconnect: true`; status shows "● DESCONECTADO" while the client retries.** The client resubscribes by itself after a reconnect. (FR-2.h)
- **D7 — Settings in a JSON file next to 005's history file.** *Discarded:* shared_preferences — one more plugin for three fields. (FR-1.a–b)
- **D8 — Field `TextEditingController`s live in the screen's `State`.** `IndexedStack` keeps them (001 FR-2.d). (FR-1.g)
- **D9 — `path_provider_android` pinned to 2.2.23.** Found on the owner's emulator 2026-11-19: 2.3.1 (JNI-based) throws `ClassNotFoundException: Landroid/content/Context;` with jni 1.2.0 before the first frame. The override has a `ponytail:` note to drop it when a fixed release ships. (FR-1.a, FR-1.e)
- **D10 — The log lives in the store, not the link.** Every line has a store event already (connect, CONNACK, message, publish, disconnect), the Panel's RX_LOG (003 FR-6) reads the same list, and store tests can check it without MQTT. The link only adds `onSubscribed`. (FR-5)
- **D11 — The top bar is a Shell slot, not part of each screen.** One widget, one place; the Shell passes the tab index for the path. (FR-6)

## 5. Test strategy

Store tests register two fake topics (`t/sub` SUB, `t/pub` PUB retain). Widget tests pump
`ConexionScreen` or `TopBar` at 390×844 with a prepared store. MQTT wiring is covered by the callback
tests plus a live check recorded in spec §10. Test names cite `002 FR-n.x`. Round 1 tests citing struck
bullets (FR-2.a–d, FR-3.a–d) are retargeted or removed by T09–T11.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | Given an empty temp dir / When `loadSettings` / Then `broker.hivemq.com`, 1883, id matches `^climanet-app-[0-9a-f]{4}$` | event |
| FR-1.b | Given fields `b.example.com`/`1884`/`x` / When Conectar / Then `saveSettings` got them | event |
| FR-1.c | Given port `abc`, then `70000` / When Conectar / Then no connect call, "Puerto inválido" | negative |
| FR-1.d | Given empty broker / When Conectar / Then no connect call, "Ingresa un broker" | negative |
| FR-1.e | Live check: launch with saved settings, app connects without a tap | event |
| FR-1.f | Given connected / When Desconectar / Then disconnect called | event |
| FR-1.g | Given connected / When broker field edited / Then connect not called, status unchanged | state |
| FR-2.e | Given connected / When 1204 messages / Then "rx 1.204"; When reconnected / Then 0 | state |
| FR-2.f | Given connected at 21:12 / Then "desde 21:12" | state |
| FR-2.g | Given connecting / When `onDisconnected('refused')` / Then "No se pudo conectar a b.example.com:1883" | negative |
| FR-2.h | Live check: drop the network while connected; app reconnects without a tap | event |
| FR-2.i | Given connected / Then "● CONECTADO" in `C.green`, "[ DESCONECTAR ]" | state |
| FR-2.j | Given disconnected / Then "● DESCONECTADO" in `C.red`, "[ CONECTAR ]", "lat --", "rx --", "desde --" | state |
| FR-2.k | Given `onConnecting` / Then "◌ CONECTANDO…", button disabled | state |
| FR-2.l | Given connected, no latency / Then "lat --"; When `onLatency(48)` / Then "lat 48ms" | state |
| FR-4.a | Live check: after connect and after a reconnect, a publish on a SUB topic reaches the app | event |
| FR-4.b | When `publishFor('t/pub','y')` / Then publish closure got (`t/pub`, `y`, retain true) | event |
| FR-4.c | When `onMessage('t/sub','x')` / Then the handler got `x` | event |
| FR-5.a | When `onConnecting` with b.example.com:1883 / Then last line "$ mqtt connect b.example.com:1883" | event |
| FR-5.b | When `onConnected` with id `x` / Then last line "OK CONNACK id=x" | event |
| FR-5.c | When `onSubscribed('t/sub')` / Then last line "$ mqtt sub t/sub" | event |
| FR-5.d | When `onMessage('t/sub','x')` / Then last line rx, text `t/sub`, value `x` | event |
| FR-5.e | Connected / When `publishFor('t/pub','y')` / Then last line tx, `t/pub`, `y` | event |
| FR-5.f | When `disconnectNow` / Then last line "$ mqtt disconnect" | event |
| FR-5.g | Given connected / When `onDisconnected()` / Then last line "-- conexión cerrada" | event |
| FR-5.h | Given connecting / When `onDisconnected('refused')` / Then last line "-- no se pudo conectar" | negative |
| FR-5.i | Given 12 lines / Then screen shows lines 3–12 in order, then the "$" prompt | positive |
| FR-5.j | When 60 lines are added / Then the log holds the newest 50 | positive |
| FR-6.a | Pump `TopBar` for index 0–3 / Then "~$", "~/historial$", "~/compuerta$", "~/mqtt$" after "climanet@arica:" | positive |
| FR-6.b | Connected → "● EN LÍNEA" green; disconnected → "● SIN CONEXIÓN" red | state |
| FR-6.c | When the indicator is tapped / Then `goTo(3)` called | event |

## 6. Build order

1. Store connection part (pure) and settings persistence. *(round 1)*
2. `MqttLink` against the real broker. *(round 1)*
3. Conexión screen. *(round 1, original style)*
4. `main.dart` wiring, then the live check. *(round 1)*
5. Store log (T09), top bar (T10), Conexión screen in the Tech style (T11), then the live check (T06).

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 store, persist, mqtt_link, conexion, main; §2; §4 D7, D8, D9; §5 |
| FR-2 | §1 store, mqtt_link, conexion; §3; §4 D5, D6; §5 |
| FR-3 | struck (spec D5); §1 store and conexion lose `topicValue` and the list in T11 |
| FR-4 | §1 store, mqtt_link; §4 D2, D3, D4; §5 |
| FR-5 | §1 store, mqtt_link, conexion; §2; §3 terminal; §4 D10; §5 |
| FR-6 | §1 top_bar, main; §3 top bar; §4 D11; §5 |

# 002 — MQTT connection · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/store.dart` | `ClimaStore extends ChangeNotifier`: connection state, settings, `connectWith` validation, message counter, topic registry and `onMessage` dispatch, `publishFor` | FR-1.c–d,g, FR-2.a–c,e–g, FR-3, FR-4.b–c |
| `lib/persist.dart` | `loadSettings(dir)`, `saveSettings(dir, s)` on `settings.json` | FR-1.a–b |
| `lib/mqtt_link.dart` | Wraps `MqttServerClient`: connect/disconnect, subscribe on connect and reconnect, publish with retain, ping/pong latency, auto-reconnect; calls the store's connection callbacks | FR-1.e–f, FR-2.c–d,g–h, FR-4.a–b |
| `lib/screens/conexion.dart` | `ConexionScreen` | FR-1.b–d,g, FR-2.a–g, FR-3 |
| `lib/main.dart` | `main()`: `getApplicationSupportDirectory()`, load settings, build store + link, connect; passes `ClimaApp(screens: …)` with tab 3 → `ConexionScreen(store)` (`ClimaApp()` keeps the placeholders for 001's tests) | FR-1.a,e |
| `pubspec.yaml` | + `mqtt_client`, `path_provider` | — |
| `test/store_connection_test.dart`, `test/persist_test.dart`, `test/conexion_test.dart` | §5 | all |

### Store shape (pseudocode) — later specs add fields and handlers, never change these

```
ClimaStore({publish: (topic, payload, retain) → void,
            connect: (Settings) → void, disconnect: () → void,
            saveSettings: (Settings) → void, clock: () → DateTime = DateTime.now,
            settings: Settings})
  conn: disconnected | connecting | connected;  connError: String?
  latencyMs: int?;  msgCount: int;  connectedAt: DateTime?
  topics: List<TopicDef{name, dir: sub|pub, retain, handler: (payload, now) → void}>
  lastPayload: Map<topic, String>
  register(TopicDef)                       // called by 003/004 when the store is built
  connectWith(broker, portText, clientId) → {brokerError?, portError?}   // FR-1.b–d
  publishFor(topic, payload)               // uses the TopicDef's retain; records lastPayload (FR-3.b, FR-4.b)
  onMessage(topic, payload)                // msgCount++, lastPayload, handler(payload, clock()) (FR-2.e, FR-4.c)
  onConnecting() / onConnected() / onDisconnected(error?) / onLatency(ms)    // from MqttLink
  topicValue(topic) → payload | "—"        // FR-3.b–d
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

## 3. Surface

- Screen: tab 3 "Conexión" → `ConexionScreen`, artboard `Conexion.dc.html`. Layout top to bottom: header ("Conexión MQTT", "El mismo broker que usa la estación"); status card (radius 22: `IconTile` wifi okSoft/neutralSoft, status 19/600, `broker:port` 12 muted, button — connected: white, 1 px `C.outlineBtn`, "Desconectar"; otherwise `C.action` fill, "Conectar"; failure line under it); stats strip (`C.bg`, radius 14: Latencia / Mensajes / Desde); "SERVIDOR" grouped list (radius 18, 50 px rows, right-aligned borderless `TextField`s: Broker, Puerto (number keyboard), Client ID, `errorText`); "TÓPICOS" grouped list (44 px rows: chip SUB `C.blueSoft`/`C.blueChip` or PUB `C.pubSoft`/`C.pubInk`, mono name with ellipsis, value 14/600 `C.chipInk`).
- Topics: none of its own (spec D1).

## 4. Technical decisions

- **D1 — One `ChangeNotifier` store; each screen wraps its body in `ListenableBuilder(store)`.** Changed in round 1: the Shell builds its screens once (001 FR-2.d), so a builder above the Shell would not rebuild them. *Discarded:* provider/riverpod/bloc — one store, four screens. (all)
- **D2 — `mqtt_client` (`MqttServerClient`, TCP, MQTT 3.1.1).** Runs on Android and Windows, has auto-reconnect and ping/pong callbacks. *Discarded:* `mqtt5_client` (station speaks 3.1.1 at most), a hand-rolled client. (FR-1, FR-2, FR-4)
- **D3 — The store gets `publish`/`connect`/`disconnect`/`saveSettings` closures, not an interface.** `MqttLink` is the only real implementation; tests pass recording closures. (all store FRs)
- **D4 — Topic registry with per-topic handlers.** 003 and 004 call `register` at startup; this spec's code never names a feature topic. (FR-3.a, FR-4)
- **D5 — Latency = stopwatch between `pingCallback` and `pongCallback`, keep-alive 20 s.** If the installed `mqtt_client` lacks `pingCallback`, start the stopwatch on the keep-alive timer; T03 checks which. (FR-2.d)
- **D6 — `autoReconnect: true`; status shows "Desconectado" while the client retries.** (FR-2.h)
- **D7 — Settings in a JSON file next to 005's history file.** *Discarded:* shared_preferences — one more plugin for three fields. (FR-1.a–b)
- **D8 — Field `TextEditingController`s live in the screen's `State`.** `IndexedStack` keeps them (001 FR-2.d). (FR-1.g)

## 5. Test strategy

Store tests register two fake topics (`t/sub` SUB, `t/pub` PUB retain). Widget tests pump
`ConexionScreen` at 390×844 with a prepared store. MQTT wiring is covered by the callback tests plus
a live check recorded in spec §10. Test names cite `002 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | Given an empty temp dir / When `loadSettings` / Then `broker.hivemq.com`, 1883, id matches `^climanet-app-[0-9a-f]{4}$` | event |
| FR-1.b | Given fields `b.example.com`/`1884`/`x` / When Conectar / Then `saveSettings` got them | event |
| FR-1.c | Given port `abc`, then `70000` / When Conectar / Then no connect call, "Puerto inválido" | negative |
| FR-1.d | Given empty broker / When Conectar / Then no connect call, "Ingresa un broker" | negative |
| FR-1.e | Live check: launch with saved settings, app connects without a tap | event |
| FR-1.f | Given connected / When Desconectar / Then disconnect called | event |
| FR-1.g | Given connected / When broker field edited / Then connect not called, status line unchanged | state |
| FR-2.a | Given connected / Then "Conectado", `broker:port`, "Desconectar" | state |
| FR-2.b | Given disconnected / Then "Desconectado", "Conectar", three "—" | state |
| FR-2.c | Given `onConnecting` / Then "Conectando…", button disabled | state |
| FR-2.d | Given connected, no latency / Then "—"; When `onLatency(48)` / Then "48 ms" | state |
| FR-2.e | Given connected / When 1204 messages / Then "1.204"; When reconnected / Then 0 | state |
| FR-2.f | Given connected at 21:12 / Then "21:12" | state |
| FR-2.g | Given connecting / When `onDisconnected('refused')` / Then "No se pudo conectar a b.example.com:1883" | negative |
| FR-2.h | Live check: drop the network while connected; app reconnects without a tap | event |
| FR-3.a | Given 2 registered topics / Then 2 rows in order with SUB/PUB chips | positive |
| FR-3.b | Given connected, `x` on `t/sub`, `y` published on `t/pub` / Then rows `x`, `y` | state |
| FR-3.c | Given disconnected with stored payloads / Then both rows "—" | state |
| FR-3.d | Given connected, nothing on `t/sub` / Then "—" | positive |
| FR-4.a | Live check: after connect and after a reconnect, `mosquitto_pub` on a SUB topic reaches the app | event |
| FR-4.b | When `publishFor('t/pub','y')` / Then publish closure got (`t/pub`, `y`, retain true) | event |
| FR-4.c | When `onMessage('t/sub','x')` / Then the handler got `x` | event |

## 6. Build order

1. Store connection part (pure) and settings persistence.
2. `MqttLink` against the real broker.
3. Conexión screen.
4. `main.dart` wiring, then the live check.

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 store, persist, mqtt_link, conexion, main; §2; §4 D7, D8; §5 |
| FR-2 | §1 store, mqtt_link, conexion; §3; §4 D5, D6; §5 |
| FR-3 | §1 store, conexion; §3; §4 D4; §5 |
| FR-4 | §1 store, mqtt_link; §4 D2, D3, D4; §5 |

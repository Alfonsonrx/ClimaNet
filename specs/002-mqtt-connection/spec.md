# 002 — MQTT connection: broker settings, status and topics

Status: draft · Depends on: `001-foundation`
Design source: artboard *MQTT_CONN* (page *Tech / ASCII*) of the "ClimaNet App – Mockup" canvas, read
2026-11-19 (001 D5), and the top bar shared by all four Tech artboards. Rounds before 2026-11-19 built
the *Conexión MQTT* artboard of page *Original*.

## 1. Context and objective

Every reading and every gate command travels through one MQTT broker that the station also uses.
This spec owns that link: which broker, whether it is up, and what passes through it. It defines no
topics of its own; the features that use the broker (`003-live-panel`, `004-gate-control`) declare
theirs, and this spec subscribes to them, publishes for them and lists them, so an installer can
prove the station and the app talk.

**Objective:** an installer can point the app at the station's broker, see that it is connected and
healthy, and watch what passes through it in a terminal log; every screen says whether the app is
online.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Installer | Sets broker, port and client ID; checks status, latency and topic values. |
| Station operator | Relies on the app being connected; reconnects after a drop. |

## 3. User stories

- As an installer, I want to set the broker, so that the app listens where the station publishes.
- As an installer, I want to see latency and message counts, so that I know data is flowing.
- As an installer, I want to watch messages arrive and leave, so that I can tell a silent station from a wrong topic.
- As an operator, I want every screen to say whether the app is online, so that I know the numbers are live.
- As an operator, I want the app to connect on its own, so that the panel is live when I open it.

## 4. Functional requirements

### FR-1 — Broker settings

The app talks to exactly one broker. Settings survive restarts so nobody retypes them, and the app
connects on launch because every other screen is useless offline. "Conectar" and "Desconectar" below
name the connection button, labelled "[ CONECTAR ]" and "[ DESCONECTAR ]" (FR-2.i–j).

- (a) WHEN the app starts with no saved settings, the app shall use broker `broker.hivemq.com`, port `1883` and client ID `climanet-app-` followed by 4 random lowercase hex characters.
- (b) WHEN the user taps "Conectar", the app shall save the broker, port and client ID shown in the fields.
- (c) IF the port field is not a whole number from 1 to 65535 when "Conectar" is tapped, THEN the app shall show "Puerto inválido" under the field instead of connecting.
- (d) IF the broker field is empty when "Conectar" is tapped, THEN the app shall show "Ingresa un broker" under the field instead of connecting.
- (e) WHEN the app starts, the app shall connect to the saved (or default) broker without a tap.
- (f) WHEN the user taps "Desconectar", the app shall close the connection.
- (g) WHILE connected, the app shall apply edits to the fields only at the next "Conectar".

### FR-2 — Connection status

- ~~(a) WHILE connected, the app shall show "Conectado", `<broker>:<port>` and a "Desconectar" button.~~ Replaced by FR-2.i (001 D7).~~
- ~~(b) WHILE disconnected, the app shall show "Desconectado", a "Conectar" button and "—" for latency, messages and since.~~ Replaced by FR-2.j (001 D7).
- ~~(c) WHILE a connection attempt is in progress, the app shall show "Conectando…" with the connect button disabled.~~ Replaced by FR-2.k (001 D7).
- ~~(d) WHILE connected, the app shall show as latency the round-trip time of the latest keep-alive ping in whole milliseconds ("48 ms"), and "—" until the first one returns.~~ Replaced by FR-2.l (001 D7).
- (e) WHILE connected, the app shall show as messages the count of messages received since this connection opened (001 FR-4.a).
- (f) WHILE connected, the app shall show as since the local time the connection opened, as `HH:MM`.
- (g) IF a connection attempt fails, THEN the app shall show "No se pudo conectar a `<broker>:<port>`".
- (h) WHEN an open connection drops without the user tapping "Desconectar", the app shall try to reconnect with the same settings.
- (i) WHILE connected, the app shall show "● CONECTADO" in green and a "[ DESCONECTAR ]" button.
- (j) WHILE disconnected, the app shall show "● DESCONECTADO" in red, a "[ CONECTAR ]" button and "--" for latency, messages and since.
- (k) WHILE a connection attempt is in progress, the app shall show "◌ CONECTANDO…" with the connect button disabled.
- (l) WHILE connected, the app shall show as latency the round-trip time of the latest keep-alive ping in whole milliseconds ("48ms"), and "--" until the first one returns.

### FR-3 — Topic list

Struck 2026-11-19: the Tech Conexión screen has no topic list; the terminal log (FR-5) shows what
arrives and leaves instead (D5).

- ~~(a) The app shall list every topic declared by the feature specs (003 §3, 004 §3), in their declared order, each with a "SUB" or "PUB" chip.
- ~~(b) WHILE connected, the app shall show beside each SUB topic the last payload received on it, and beside each PUB topic the last payload the app published on it.~~
- ~~(c) WHILE disconnected, the app shall show "—" as every topic's value.~~
- ~~(d) The app shall show "—" for a topic that has had no payload since the app started.~~

### FR-4 — Delivery

- (a) WHEN a connection opens (first time or after a reconnect), the app shall subscribe to every SUB topic declared by the feature specs.
- (b) WHEN a feature publishes while connected, the app shall send the payload on that topic with the retain flag the feature declares.
- (c) WHEN a message arrives on a subscribed topic, the app shall hand its payload, as text, to the feature that declared the topic.

### FR-5 — Terminal log

The log is the installer's proof that the station and the app talk: it shows each step of the
connection and every message in either direction, in the order they happened.

- (a) WHEN a connection attempt starts, the app shall add the line "$ mqtt connect `<broker>`:`<port>`" to the log.
- (b) WHEN a connection opens, the app shall add the line "OK CONNACK id=`<client ID>`".
- (c) WHEN the app subscribes to a topic, the app shall add the line "$ mqtt sub `<topic>`".
- (d) WHEN a message arrives, the app shall add a received line with "←", the topic and the payload.
- (e) WHEN the app publishes, the app shall add a sent line with "→", the topic and the payload.
- (f) WHEN the user taps "Desconectar", the app shall add the line "$ mqtt disconnect".
- (g) WHEN an open connection closes, the app shall add the line "-- conexión cerrada".
- (h) IF a connection attempt fails, THEN the app shall add the line "-- no se pudo conectar".
- (i) The app shall show the newest 10 lines under "[TERMINAL]", oldest first, followed by a "$" prompt and a blinking block cursor (001 FR-6).
- (j) The app shall keep the newest 50 lines and drop older ones.

### FR-6 — Top bar

Every screen opens with the same bar, so the operator always knows whether the numbers are live
and reaches the connection screen from anywhere.

- (a) The app shall show on every screen a top bar reading "climanet@arica:" followed by the screen's path: "~$" on Panel, "~/historial$" on Historial, "~/compuerta$" on Compuerta and "~/mqtt$" on Conexión.
- (b) The app shall show at the right of the top bar "● EN LÍNEA" in green while connected and "● SIN CONEXIÓN" in red otherwise, the dot blinking every 1.6 s (001 FR-6.b).
- (c) WHEN the user taps the online indicator, the app shall show the Conexión tab.

## 5. Non-functional requirements

- **Look:** matches the *MQTT_CONN* artboard and the shared top bar, using 001 plan §2 tokens.
- **Security:** the default broker is public; anyone can publish to the station's topics (D4).
- **Secrets:** if credentials are ever added, they are stored outside `specs/` and never logged.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| App opens with the broker unreachable | Failure line (FR-2.g); retries are the user's "Conectar". |
| Connection drops mid-session | Status "● DESCONECTADO" while retrying (FR-2.h, FR-2.j); log "-- conexión cerrada" (FR-5.g). |
| User edits broker while connected | Nothing changes until "Conectar" (FR-1.g). |
| Port " 1883 " with spaces | Trimmed, accepted. |
| Built before 003/004 | No "$ mqtt sub" lines; nothing else changes. |
| Payload of 200 characters | Log line cut with "…"; the full text is still handed to the feature (FR-4.c). |
| 60 messages in a minute | Log keeps the newest 50 (FR-5.j), shows the newest 10 (FR-5.i). |

## 7. Out of scope

- The topics themselves and their payloads — `003-live-panel`, `004-gate-control`.
- The Panel's last-3-messages box — `003-live-panel` FR-6 (it reads this log).
- Broker authentication / TLS — unowned (D4).
- Background connection while the app is closed — unowned.

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and `flutter test` passes;
- on Windows and Android, the app connects to the broker on launch, a message published from a desktop MQTT client on a declared topic shows in the terminal log, and the screen matches the *MQTT_CONN* artboard side by side.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects FR-1.a, T01, T03) Does the station's broker need a username/password or TLS? The default public broker lets anyone open the gate. If credentials are needed, FR-1 gains fields and the password is stored outside the specs.~~ → D4

## 10. Decisions taken

- **D1 — Topics belong to the features, not to this spec.** The connection spec stays buildable and testable before any feature exists, and a feature's topic question (003 Q1, 004 Q1–Q2) never blocks the connection.
- **D2 — Topic values blank when disconnected.** Here "—" means "nothing is flowing", which is what the installer is checking. The Panel keeps its last values instead (003 FR-1.f).
- **D3 — Field edits wait for "Conectar".** Reconnecting on every keystroke would drop the live session while typing.
- **D4 — No broker login, no TLS.** Owner, 2026-11-18: the station connects anonymously over plain TCP. Accepted risk: on the public broker anyone can publish to the gate topics.
- **D5 — The topic list gives way to the terminal log.** 2026-11-19, following the *MQTT_CONN* artboard (001 D5). The log answers the same installer question (is the station publishing on the right topics?) as a stream instead of a table. Cost: a topic that published once long ago scrolls out of view; the Panel and Compuerta screens still show the latest value of every topic they use. FR-3 is struck; its round 1 code (`topicValue`, the TÓPICOS list) is removed by T11.
- **D6 — The status box no longer shows `<broker>:<port>`.** The Tech artboard drops it; the broker and port are in the config fields and in the log's "$ mqtt connect" line (FR-5.a).
- **D7 — The top bar belongs to this spec.** It shows connection state, which this spec owns; it replaces 003's header pill (003 FR-2.b–c struck). The station name appears as "@arica" (003 D4).

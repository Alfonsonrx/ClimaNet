# 002 — MQTT connection: broker settings, status and topics

Status: draft · Depends on: `001-foundation`
Design source: artboard *Conexión MQTT* of the "ClimaNet App – Mockup" canvas, read 2026-11-18.

## 1. Context and objective

Every reading and every gate command travels through one MQTT broker that the station also uses.
This spec owns that link: which broker, whether it is up, and what passes through it. It defines no
topics of its own; the features that use the broker (`003-live-panel`, `004-gate-control`) declare
theirs, and this spec subscribes to them, publishes for them and lists them, so an installer can
prove the station and the app talk.

**Objective:** an installer can point the app at the station's broker, see that it is connected and
healthy, and see the last payload on every topic the app uses.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Installer | Sets broker, port and client ID; checks status, latency and topic values. |
| Station operator | Relies on the app being connected; reconnects after a drop. |

## 3. User stories

- As an installer, I want to set the broker, so that the app listens where the station publishes.
- As an installer, I want to see latency and message counts, so that I know data is flowing.
- As an installer, I want each topic's last value, so that I can tell a silent station from a wrong topic.
- As an operator, I want the app to connect on its own, so that the panel is live when I open it.

## 4. Functional requirements

### FR-1 — Broker settings

The app talks to exactly one broker. Settings survive restarts so nobody retypes them, and the app
connects on launch because every other screen is useless offline.

- (a) WHEN the app starts with no saved settings, the app shall use broker `broker.hivemq.com`, port `1883` and client ID `climanet-app-` followed by 4 random lowercase hex characters.
- (b) WHEN the user taps "Conectar", the app shall save the broker, port and client ID shown in the fields.
- (c) IF the port field is not a whole number from 1 to 65535 when "Conectar" is tapped, THEN the app shall show "Puerto inválido" under the field instead of connecting.
- (d) IF the broker field is empty when "Conectar" is tapped, THEN the app shall show "Ingresa un broker" under the field instead of connecting.
- (e) WHEN the app starts, the app shall connect to the saved (or default) broker without a tap.
- (f) WHEN the user taps "Desconectar", the app shall close the connection.
- (g) WHILE connected, the app shall apply edits to the fields only at the next "Conectar".

### FR-2 — Connection status

- (a) WHILE connected, the app shall show "Conectado", `<broker>:<port>` and a "Desconectar" button.
- (b) WHILE disconnected, the app shall show "Desconectado", a "Conectar" button and "—" for latency, messages and since.
- (c) WHILE a connection attempt is in progress, the app shall show "Conectando…" with the connect button disabled.
- (d) WHILE connected, the app shall show as latency the round-trip time of the latest keep-alive ping in whole milliseconds ("48 ms"), and "—" until the first one returns.
- (e) WHILE connected, the app shall show as messages the count of messages received since this connection opened (001 FR-4.a).
- (f) WHILE connected, the app shall show as since the local time the connection opened, as `HH:MM`.
- (g) IF a connection attempt fails, THEN the app shall show "No se pudo conectar a `<broker>:<port>`".
- (h) WHEN an open connection drops without the user tapping "Desconectar", the app shall try to reconnect with the same settings.

### FR-3 — Topic list

- (a) The app shall list every topic declared by the feature specs (003 §3, 004 §3), in their declared order, each with a "SUB" or "PUB" chip.
- (b) WHILE connected, the app shall show beside each SUB topic the last payload received on it, and beside each PUB topic the last payload the app published on it.
- (c) WHILE disconnected, the app shall show "—" as every topic's value.
- (d) The app shall show "—" for a topic that has had no payload since the app started.

### FR-4 — Delivery

- (a) WHEN a connection opens (first time or after a reconnect), the app shall subscribe to every SUB topic declared by the feature specs.
- (b) WHEN a feature publishes while connected, the app shall send the payload on that topic with the retain flag the feature declares.
- (c) WHEN a message arrives on a subscribed topic, the app shall hand its payload, as text, to the feature that declared the topic.

## 5. Non-functional requirements

- **Look:** matches the *Conexión MQTT* artboard, using 001 plan §2 tokens.
- **Security:** the default broker is public; anyone can publish to the station's topics (D4).
- **Secrets:** if credentials are ever added, they are stored outside `specs/` and never logged.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| App opens with the broker unreachable | Failure line (FR-2.g); retries are the user's "Conectar". |
| Connection drops mid-session | Status "Desconectado" while retrying (FR-2.h); topic values "—" (FR-3.c). |
| User edits broker while connected | Nothing changes until "Conectar" (FR-1.g). |
| Port " 1883 " with spaces | Trimmed, accepted. |
| Built before 003/004 | Topic list is empty; nothing else changes. |

## 7. Out of scope

- The topics themselves and their payloads — `003-live-panel`, `004-gate-control`.
- The Panel's online pill — `003-live-panel` FR-2.
- Broker authentication / TLS — unowned (D4).
- Background connection while the app is closed — unowned.

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and `flutter test` passes;
- on Windows and Android, the app connects to the broker on launch, a message published from a desktop MQTT client on a declared topic shows on the Conexión screen, and the screen matches its artboard side by side.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects FR-1.a, T01, T03) Does the station's broker need a username/password or TLS? The default public broker lets anyone open the gate. If credentials are needed, FR-1 gains fields and the password is stored outside the specs.~~ → D4

## 10. Decisions taken

- **D1 — Topics belong to the features, not to this spec.** The connection spec stays buildable and testable before any feature exists, and a feature's topic question (003 Q1, 004 Q1–Q2) never blocks the connection.
- **D2 — Topic values blank when disconnected.** Here "—" means "nothing is flowing", which is what the installer is checking. The Panel keeps its last values instead (003 FR-1.f).
- **D3 — Field edits wait for "Conectar".** Reconnecting on every keystroke would drop the live session while typing.
- **D4 — No broker login, no TLS.** Owner, 2026-11-18: the station connects anonymously over plain TCP. Accepted risk: on the public broker anyone can publish to the gate topics.

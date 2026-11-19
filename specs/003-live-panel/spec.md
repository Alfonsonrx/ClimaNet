# 003 — Live panel: current temperature, humidity and distance

Status: draft · Depends on: `001-foundation`, `002-mqtt-connection`
Design source: artboard *Panel en vivo* of the "ClimaNet App – Mockup" canvas, read 2026-11-18 (all
of it except the gate card, which is `004-gate-control` FR-7).

## 1. Context and objective

The station publishes a temperature, a humidity and an ultrasonic distance every few seconds. The
operator's first question on opening the app is "what is it like right now, and is the station
online". This spec reads those three readings from the broker and shows them on the Panel tab, with
a short temperature trend and plain-language labels, under a header that says whether the app is
online.

**Objective:** within one message of connecting, the Panel shows the station's current temperature,
humidity and distance with their labels and the last hour's temperature trend.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Reads the current values and trend; checks the station is online. |

## 3. User stories

- As an operator, I want the three readings on one screen, so that I know the station's state at a glance.
- As an operator, I want "Agradable" or "Ambiente húmedo" next to the numbers, so that I don't interpret them myself.
- As an operator, I want to see when the last reading came, so that I know whether the numbers are fresh.

## 4. Functional requirements

### FR-1 — Reading ingestion

Readings are plain decimal text published by the station (D5).

- (a) WHEN a message arrives on `climanet/temperatura` whose payload parses as a decimal number, the app shall make it the current temperature.
- (b) WHEN a message arrives on `climanet/humedad` whose payload parses as a decimal number, the app shall make it the current humidity.
- (c) WHEN a message arrives on `climanet/distancia` whose payload parses as a decimal number, the app shall make it, rounded to a whole number, the current distance in cm.
- (d) IF a reading payload does not parse as a decimal number, THEN the app shall keep the previous value of that reading.
- (e) WHEN any message arrives, the app shall show "Actualizado `HH:MM:SS`" with that message's local arrival time beside the "Panel en vivo" title.
- (f) WHILE disconnected, the app shall keep showing the last received readings.
- (g) The app shall show "—" for a reading that has not arrived since the app started.

### FR-2 — Header

- (a) The app shall show "ClimaNet" and "Estación · Sede Arica" at the top of the Panel.
- (b) The app shall show a pill reading "En línea" with a green dot while connected (002 FR-2) and "Sin conexión" with a grey dot otherwise.
- (c) WHEN the user taps the pill, the app shall show the Conexión tab.

### FR-3 — Temperature card

- (a) The app shall show the current temperature with one decimal followed by "°C".
- (b) The app shall label the temperature "Fresco" below 18 °C, "Agradable" from 18 to 26 °C inclusive, and "Caluroso" above 26 °C.
- (c) The app shall show as "Mín" and "Máx" the lowest and highest temperature received in the last 60 minutes, one decimal, followed by "°".
- (d) The app shall draw a line of the temperatures received in the last 60 minutes, oldest left, with the newest point marked by a dot, between the captions "Hace 60 min" and "Ahora".
- (e) IF fewer than 2 temperatures were received in the last 60 minutes, THEN the app shall draw no line.

### FR-4 — Humidity card

- (a) The app shall show the current humidity with one decimal followed by "%".
- (b) The app shall fill a ring around the value in proportion to humidity / 100, clamped to 0–1.
- (c) The app shall label humidity "Ambiente seco" below 40 %, "Humedad normal" from 40 to 70 % inclusive, and "Ambiente húmedo" above 70 %.

### FR-5 — Distance card

The marker shows the gate's opening distance next to the reading it applies to.

- (a) The app shall show the current distance as a whole number followed by "cm".
- (b) The app shall fill a bar in proportion to distance / 100 cm, clamped to 0–1.
- (c) The app shall draw a marker on that bar at the opening distance / 100 cm of its width (004 FR-4; 20 cm until it reports another).
- (d) The app shall label the distance "Objeto detectado" when it is below the opening distance and "Sin objetos cerca" otherwise.

## 5. Non-functional requirements

- **Look:** matches the *Panel en vivo* artboard, using 001 plan §2 tokens; the bar animates its fill over 600 ms.
- **Freshness:** a reading shows on screen in the same frame its message is handled.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Station publishes `24,6` (comma) | Not a number → ignored (FR-1.d, D5). |
| Distance above 100 cm | Shown as is; bar full (FR-5.b). |
| Humidity 104 % (sensor glitch) | Shown "104.0", ring full, "Ambiente húmedo". |
| Connection drops | Pill "Sin conexión", values stay (FR-1.f), "Actualizado" shows the age. |
| First reading only | Value shown, no line (FR-3.e), Mín = Máx = that value. |

## 7. Out of scope

- The Panel's gate card — `004-gate-control` FR-7.
- History beyond 60 minutes — `005-history`.
- Alerts on thresholds (too hot, too humid) — unowned.

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and `flutter test` passes;
- publishing each reading from a desktop MQTT client changes the Panel within a second, and the Panel matches its artboard side by side at 390×844.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects FR-1.a–d, T01) Topic names and payloads are assumed from the design note "Tópicos MQTT asumidos (ajustar a los del ESP)": `climanet/temperatura`, `climanet/humedad`, `climanet/distancia`, each a plain-text decimal with "." (e.g. `24.6`). What does the firmware actually publish?~~ → D5
- ~~[NEED CLARIFICATION] Q2 (affects FR-2.a, T03) The header shows "Estación · Sede Arica". Is that fixed for this station, or should it be a setting?~~ → D4

## 10. Decisions taken

- **D1 — Readings stay on screen when offline.** "Actualizado HH:MM:SS" already says how old they are; blanking them would hide the last known state.
- **D2 — Topic names are constants, not settings.** One station, one firmware; editable topics would need a screen nobody asked for.
- **D3 — The distance marker follows the opening distance.** The artboard hard-codes 20 cm; the Compuerta artboard makes the distance adjustable, so the Panel follows it.
- **D4 — Station name is fixed: "Estación · Sede Arica".** Owner, 2026-11-18.
- **D5 — Reading topics are `climanet/temperatura`, `climanet/humedad`, `climanet/distancia`, payloads plain-text decimals with ".".** Owner, 2026-11-18: the firmware publishes `sensor/temperatura`, `sensor/humedad`, `sensor/distancia` today and is being renamed to the `climanet/` prefix; the payload format is the proposed one.

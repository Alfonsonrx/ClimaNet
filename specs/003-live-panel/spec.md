# 003 — Live panel: current temperature, humidity and distance

Status: draft · Depends on: `001-foundation`, `002-mqtt-connection`
Design source: artboard *PANEL_EN_VIVO* (page *Tech / ASCII*) of the "ClimaNet App – Mockup" canvas,
read 2026-11-19 (001 D5): all of it except the gate box (`004-gate-control` FR-7) and the top bar
(`002-mqtt-connection` FR-6). Revised from the *Panel en vivo* artboard (page *Original*) before
anything was built.

## 1. Context and objective

The station publishes a temperature, a humidity and an ultrasonic distance every few seconds. The
operator's first question on opening the app is "what is it like right now, and is the station
online". This spec reads those three readings from the broker and shows them on the Panel tab, with
a short temperature trend drawn in text characters, plain-language labels and the last few messages
received; the top bar above it (002 FR-6) says whether the app is online.

**Objective:** within one message of connecting, the Panel shows the station's current temperature,
humidity and distance with their labels and the last hour's temperature trend.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Reads the current values and trend; checks the station is online. |

## 3. User stories

- As an operator, I want the three readings on one screen, so that I know the station's state at a glance.
- As an operator, I want "AGRADABLE" or "> húmedo" next to the numbers, so that I don't interpret them myself.
- As an operator, I want to see when the last reading came and the last few messages, so that I know whether the numbers are fresh.

## 4. Functional requirements

### FR-1 — Reading ingestion

Readings are plain decimal text published by the station (D5). The topic names below are the defaults; a rename saved in the topic editor applies instead (006 FR-1.c).

- (a) WHEN a message arrives on `climanet/temperatura` whose payload parses as a decimal number, the app shall make it the current temperature.
- (b) WHEN a message arrives on `climanet/humedad` whose payload parses as a decimal number, the app shall make it the current humidity.
- (c) WHEN a message arrives on `climanet/distancia` whose payload parses as a decimal number, the app shall make it, rounded to a whole number, the current distance in cm.
- (d) IF a reading payload does not parse as a decimal number, THEN the app shall keep the previous value of that reading.
- ~~(e) WHEN any message arrives, the app shall show "Actualizado `HH:MM:SS`" with that message's local arrival time beside the "Panel en vivo" title.~~ Replaced by FR-1.h (001 D7).
- (f) WHILE disconnected, the app shall keep showing the last received readings.
- ~~(g) The app shall show "—" for a reading that has not arrived since the app started.~~ Replaced by FR-1.k (001 FR-4.g).

- (h) WHEN any message arrives, the app shall show "rx `HH:MM:SS`" with that message's local arrival time under the "PANEL_EN_VIVO" title.
- (i) The app shall show " · msg #" followed by the message count (002 FR-2.e) after the arrival time.
- (j) The app shall show "rx --:--:--" before the first message since the app started.
- (k) The app shall show "--" for a reading that has not arrived since the app started.

### FR-2 — Header

- ~~(a) The app shall show "ClimaNet" and "Estación · Sede Arica" at the top of the Panel.~~ Replaced by 002 FR-6.a (the top bar's "climanet@arica") and FR-2.d.
- ~~(b) The app shall show a pill reading "En línea" with a green dot while connected (002 FR-2) and "Sin conexión" with a grey dot otherwise.~~ Replaced by 002 FR-6.b.
- ~~(c) WHEN the user taps the pill, the app shall show the Conexión tab.~~ Replaced by 002 FR-6.c.

- (d) The app shall show "// estación meteorológica iot" above the title "PANEL_EN_VIVO" with its blinking cursor (001 FR-6).

### FR-3 — Temperature card

- (a) The app shall show the current temperature with one decimal followed by "°C".
- ~~(b) The app shall label the temperature "Fresco" below 18 °C, "Agradable" from 18 to 26 °C inclusive, and "Caluroso" above 26 °C.~~ Replaced by FR-3.f (001 D7).
- ~~(c) The app shall show as "Mín" and "Máx" the lowest and highest temperature received in the last 60 minutes, one decimal, followed by "°".~~ Replaced by FR-3.g.
- ~~(d) The app shall draw a line of the temperatures received in the last 60 minutes, oldest left, with the newest point marked by a dot, between the captions "Hace 60 min" and "Ahora".~~ Replaced by FR-3.i–j.
- (e) IF fewer than 2 temperatures were received in the last 60 minutes, THEN the app shall draw no line.
- (f) The app shall label the temperature "FRESCO" below 18 °C, "AGRADABLE" from 18 to 26 °C inclusive, and "CALUROSO" above 26 °C.
- (g) The app shall show as "mín" and "máx" the lowest and highest temperature received in the last 60 minutes, one decimal.
- (h) The app shall show as "Δ" the newest minus the oldest temperature received in the last 60 minutes, one decimal, with a "+" sign when not negative ("+1.4", "-0.3").
- (i) The app shall draw the last 60 minutes of temperature as a line of 40 block characters, oldest left, each the average of its 90-second slot, scaled from "▁" at the slot minimum to "█" at the slot maximum over a span of at least 0.4 °C, with a space for a slot with no reading.
- (j) The app shall caption that line "-60m", "-30m" and "ahora" from left to right.

### FR-4 — Humidity card

- (a) The app shall show the current humidity with one decimal followed by "%".
- ~~(b) The app shall fill a ring around the value in proportion to humidity / 100, clamped to 0–1.~~ Replaced by FR-4.d.
- ~~(c) The app shall label humidity "Ambiente seco" below 40 %, "Humedad normal" from 40 to 70 % inclusive, and "Ambiente húmedo" above 70 %.~~ Replaced by FR-4.e (001 D7).

- (d) The app shall draw humidity as "[" + 14 cells + "]", the first round(humidity / 100 × 14) cells "█" (clamped to 0–14) and the rest "░".
- (e) The app shall label humidity "> seco" below 40 %, "> normal" from 40 to 70 % inclusive, and "> húmedo" above 70 %.

### FR-5 — Distance card

The marker shows the gate's opening distance next to the reading it applies to.

- (a) The app shall show the current distance as a whole number followed by "cm".
- ~~(b) The app shall fill a bar in proportion to distance / 100 cm, clamped to 0–1.~~ Replaced by FR-5.e.
- ~~(c) The app shall draw a marker on that bar at the opening distance / 100 cm of its width (004 FR-4; 20 cm until it reports another).~~ Replaced by FR-5.f.
- ~~(d) The app shall label the distance "Objeto detectado" when it is below the opening distance and "Sin objetos cerca" otherwise.~~ Replaced by FR-5.g (001 D7).

- (e) The app shall draw distance as "))" followed by 14 cells of 5 cm each, with "■" in cell ⌊distance / 5⌋ (the last cell for 65 cm or more) and "·" elsewhere.
- (f) The app shall show "¦" in cell ⌊opening distance / 5⌋ of that track (004 FR-4; 20 cm until it reports another), unless "■" is in the same cell.
- (g) The app shall label the distance "! OBJETO CERCA" in red bold when it is below the opening distance and "> despejado" otherwise.

### FR-6 — Received messages

A short tail of the terminal log (002 FR-5) on the Panel shows that data is flowing without leaving the screen.

- (a) The app shall show under "[05] RX_LOG" the 3 newest received messages (002 FR-5.d), newest first, each as `HH:MM:SS` "←" topic and payload.
- (b) IF no message has been received since the app started, THEN the app shall show "-- sin mensajes" in place of the list.

## 5. Non-functional requirements

- **Look:** matches the *PANEL_EN_VIVO* artboard, using 001 plan §2 tokens; the text charts are hidden from screen readers and the values beside them are read instead.
- **Freshness:** a reading shows on screen in the same frame its message is handled.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Station publishes `24,6` (comma) | Not a number → ignored (FR-1.d, D5). |
| Distance 140 cm | Shown "140"; "■" in the last cell (FR-5.e). |
| Humidity 104 % (sensor glitch) | Shown "104.0", bar full, "> húmedo". |
| Connection drops | Top bar "● SIN CONEXIÓN" (002 FR-6.b), values stay (FR-1.f), "rx" shows the age. |
| First reading only | Value shown, no line (FR-3.e), mín = máx = that value, Δ "+0.0". |
| Temperature flat at 24.6 for an hour | Span widened to 0.4 °C, line sits low and flat (FR-3.i). |
| Distance 22, opening distance 20 | "■" and "¦" both in cell 4 → only "■" (FR-5.f). |

## 7. Out of scope

- The Panel's gate card — `004-gate-control` FR-7.
- History beyond 60 minutes — `005-history`.
- Alerts on thresholds (too hot, too humid) — unowned.
- The top bar and online indicator — `002-mqtt-connection` FR-6.

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and `flutter test` passes;
- publishing each reading from a desktop MQTT client changes the Panel within a second, and the Panel matches the *PANEL_EN_VIVO* artboard side by side at 390×844.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects FR-1.a–d, T01) Topic names and payloads are assumed from the design note "Tópicos MQTT asumidos (ajustar a los del ESP)": `climanet/temperatura`, `climanet/humedad`, `climanet/distancia`, each a plain-text decimal with "." (e.g. `24.6`). What does the firmware actually publish?~~ → D5
- ~~[NEED CLARIFICATION] Q2 (affects FR-2.a, T03) The header shows "Estación · Sede Arica". Is that fixed for this station, or should it be a setting?~~ → D4

## 10. Decisions taken

- **D1 — Readings stay on screen when offline.** "Actualizado HH:MM:SS" already says how old they are; blanking them would hide the last known state.
- ~~**D2 — Topic names are constants, not settings.** One station, one firmware; editable topics would need a screen nobody asked for.~~ Reversed by 006 D1 (2026-11-19): the mockup gained a topic editor.
- **D3 — The distance marker follows the opening distance.** The artboard hard-codes 20 cm; the Compuerta artboard makes the distance adjustable, so the Panel follows it.
- **D4 — Station name is fixed: "Estación · Sede Arica".** Owner, 2026-11-18.
- **D5 — Reading topics are `climanet/temperatura`, `climanet/humedad`, `climanet/distancia`, payloads plain-text decimals with ".".** Owner, 2026-11-18: the firmware publishes `sensor/temperatura`, `sensor/humedad`, `sensor/distancia` today and is being renamed to the `climanet/` prefix; the payload format is the proposed one.
- **D6 — Tech / ASCII Panel.** 2026-11-19 (001 D5): the trend, humidity ring and distance bar become text characters; the header moves to 002's top bar; the Panel gains Δ (FR-3.h) and the RX_LOG tail (FR-6). The station name survives as "@arica" in the top bar (D4). Scales the artboard leaves implicit are fixed here: 40 slots of 90 s for the hour (FR-3.i), 5 cm cells on a 0–70 cm track (FR-5.e).

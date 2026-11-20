# 004 — Gate control: state, mode, manual command, opening distance

Status: built · Depends on: `001-foundation`, `002-mqtt-connection`, `003-live-panel`
Design source: artboard *COMPUERTA* and box [04] of *PANEL_EN_VIVO* (page *Tech / ASCII*) of the
"ClimaNet App – Mockup" canvas, read 2026-11-19 (001 D5). Revised from the *Compuerta* artboard and
the Panel gate card (page *Original*) before anything was built.

## 1. Context and objective

The station drives a servo barrier, the "compuerta". In automatic mode the station opens it by
itself when an object comes closer than the opening distance; in manual mode only commands from the
app move it. The operator needs to see what the gate is doing and why, take over by hand, and tune
the distance that triggers it. This spec covers the Compuerta tab and the gate box on the Panel.

**Objective:** the operator sees the gate's reported state, switches between automatic and manual,
opens or closes it by hand, and sets the opening distance, all through the broker.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Watches the gate, switches mode, sends open/close, sets the opening distance. |

## 3. User stories

- As an operator, I want to see whether the gate is open and why, so that I trust what it did on its own.
- As an operator, I want to switch to manual and open or close the gate, so that I can override the sensor.
- As an operator, I want to change the opening distance, so that the gate reacts to the objects that matter.
- As an operator, I want the last few gate movements, so that I can see what happened while I wasn't looking.

## 4. Functional requirements

### FR-1 — Gate state

The state shown is always the state the station reports, never what the app last asked for (§10 D1). The topic names in this spec are the defaults; a rename saved in the topic editor applies instead (006 FR-1.c).

- (a) WHEN a message arrives on `climanet/estado` with payload `abierta` or `cerrada` (any letter case), the app shall make it the current gate state.
- (b) IF a gate-state payload is anything else, THEN the app shall keep the previous gate state.
- ~~(c) The app shall show the gate state as "Abierta" or "Cerrada", and "—" before the first state arrives.~~ Replaced by FR-1.h (001 D7).
- ~~(d) The app shall show the servo angle as "90°" while open and "0°" while closed.~~ Replaced by FR-1.e–g (D6).
- (e) WHEN a message arrives on `climanet/angulo` whose payload parses as a decimal number, the app shall make it, rounded to a whole number, the current servo angle.
- (f) IF an angle payload does not parse as a decimal number, THEN the app shall keep the previous servo angle.
- ~~(g) The app shall show the servo angle as "`<angle>`°", and "—" before the first angle arrives.~~ Replaced by FR-1.i (001 FR-4.g).
- (h) The app shall show the gate state as "ABIERTA" or "CERRADA", and "--" before the first state arrives.
- (i) The app shall show the servo angle as "`<angle>`°", and "--" before the first angle arrives.
- (j) WHEN a message arrives on `climanet/estado` with payload `abierto` or `cerrado` (any letter case), the app shall treat it as `abierta` or `cerrada` (§10 D11).

### FR-2 — Gate mode

- ~~(a) The app shall offer the modes "Automático" and "Manual", with "Automático" selected until the broker reports otherwise.~~ Replaced by FR-2.i (001 D7).
- (b) WHEN the user selects a mode, the app shall publish `auto` or `manual`, retained, to `climanet/compuerta/modo`.
- (c) WHEN a message `auto` or `manual` arrives on `climanet/compuerta/modo`, the app shall select that mode.
- ~~(d) WHILE the mode is Manual, the app shall show a gate action button reading "Abrir" on the Panel and "Abrir compuerta" on the Compuerta tab when the gate is not open, and "Cerrar" / "Cerrar compuerta" when it is open.~~ Replaced by FR-2.j.
- (e) WHILE the mode is automatic, the app shall show no gate action button.
- ~~(f) WHILE the mode is Automático, the app shall show "Se abre sola con un objeto a menos de `<distance>` cm." on the Panel and "Se abre sola cuando un objeto está a menos de `<distance>` cm." on the Compuerta tab, with the opening distance.~~ Replaced by FR-2.k.
- ~~(g) WHILE the mode is Manual, the app shall show "Control manual desde la app." on the Panel.~~ Replaced by FR-2.l.
- ~~(h) WHILE disconnected, the app shall disable the mode selector, the gate action button and the opening-distance slider.~~ Replaced by FR-2.m (the distance has buttons too).
- (i) The app shall offer the modes "AUTO" and "MANUAL", with "AUTO" selected until the broker reports otherwise.
- (j) WHILE the mode is MANUAL, the app shall show a gate action button reading "> ABRIR" on the Panel and "> ABRIR COMPUERTA" on the Compuerta tab when the gate is not open, and "> CERRAR" / "> CERRAR COMPUERTA" when it is open.
- (k) WHILE the mode is AUTO, the app shall show "// abre si dist < `<distance>`cm" on the Panel and "si (dist < `<distance>`cm) abrir() si no cerrar()" on the Compuerta tab, with the opening distance.
- (l) WHILE the mode is MANUAL, the app shall show "// control manual" on the Panel.
- (m) WHILE disconnected, the app shall disable the mode selector, the gate action button and every opening-distance control.

### FR-3 — Manual command

- (a) WHEN the user taps the gate action button, the app shall publish, not retained, to `climanet/compuerta/set` the payload `abrir` if the gate is not open and `cerrar` if it is open.
- (b) WHEN the app publishes a command, the app shall keep showing the previous gate state until a state message arrives.
- (c) IF no gate state matching the last command (`abierta`/`abierto` for `abrir`, `cerrada`/`cerrado` for `cerrar`) arrives within 5 s of publishing it, THEN the app shall show "! sin respuesta" on the Panel's gate box and on the Compuerta tab (§10 D13).
- (d) WHEN a gate state matching the last command arrives, or the user sends another command, the app shall stop showing "! sin respuesta".

### FR-4 — Opening distance

- (a) The app shall offer a slider for the opening distance from 5 to 60 cm in steps of 1, at 20 cm until the broker reports otherwise (dragged across the scale of FR-4.h).
- (b) WHEN the user releases the slider, the app shall publish the opening distance as a whole number, retained, to `climanet/compuerta/umbral`.
- (c) WHEN a message arrives on `climanet/compuerta/umbral` whose payload is a whole number from 5 to 60, the app shall make it the opening distance.
- (d) IF an opening-distance payload is not a whole number from 5 to 60, THEN the app shall keep the previous opening distance.
- ~~(e) The app shall show the opening distance as "`<n>` cm" above the slider.~~ Replaced by FR-4.g (001 D7).
- (f) WHEN the user taps "[-]" or "[+]", the app shall lower or raise the opening distance by 1 cm within 5–60 and publish it as in FR-4.b.
- (g) The app shall show the opening distance as "`<n>`cm" beside "distancia de apertura".
- (h) The app shall draw the opening distance as "5├" + 18 cells + "┤60", with "█" in cell round((distance − 5) / 55 × 17) and "─" elsewhere.

### FR-5 — Event log

- ~~(a) WHEN the gate state changes from a known state to the other one, the app shall record an event with the local time as `HH:MM`.~~ Replaced by FR-5.f.
- ~~(b) WHILE the mode is Automático, the app shall title a recorded event "Abierta automáticamente" with detail "Objeto a `<distance>` cm" for an opening, and "Cerrada automáticamente" with detail "Sin objetos cerca" for a closing.~~ Replaced by FR-5.g.
- ~~(c) WHILE the mode is Manual, the app shall title a recorded event "Abierta manualmente" or "Cerrada manualmente" with detail "Comando enviado a climanet/compuerta/set".~~ Replaced by FR-5.h.
- ~~(d) The app shall show the 3 newest events under "Actividad reciente", newest first, each with a green dot for an opening and a grey dot for a closing.~~ Replaced by FR-5.i.
- ~~(e) IF no event has been recorded, THEN the app shall show "Sin actividad reciente" in place of the list.~~ Replaced by FR-5.j.
- (f) WHEN the gate state changes from a known state to the other one, the app shall record an event with the local time as `HH:MM:SS` and the action "ABRE" for an opening or "CIERRA" for a closing.
- (g) WHILE the mode is AUTO, the app shall give a recorded event the source "auto" and the detail "dist=`<distance>`cm" ("dist=--cm" before the first distance).
- (h) WHILE the mode is MANUAL, the app shall give a recorded event the source "manual" and the detail "pub compuerta/set".
- (i) The app shall show the 4 newest events under "[EVENTOS]", newest first, each as time, action, source and detail, "ABRE" in green and "CIERRA" in amber.
- (j) IF no event has been recorded, THEN the app shall show "-- sin eventos" in place of the list.

### FR-6 — Compuerta tab status

- ~~(a) The app shall show the gate state as the large status text under "Estado actual", green while open and dark otherwise.~~ Replaced by FR-6.e.
- ~~(b) The app shall show a chip with the servo angle (FR-1.g) and a chip "Objeto a `<distance>` cm" ("Objeto a — cm" before the first distance).~~ Replaced by FR-6.f.
- ~~(c) The app shall draw the barrier arm raised 72° while open and level otherwise.~~ Replaced by FR-6.g.
- ~~(d) WHEN the gate state changes, the app shall animate the arm to its new angle over 700 ms with a slight overshoot.~~ Dropped: the text drawing swaps without animation (D9).
- (e) The app shall show the gate state (FR-1.h) as the large status text under "[SERVO] estado", green while open and light otherwise.
- (f) The app shall show "ang=`<angle>`°" (FR-1.i) and "dist=`<distance>`cm" ("dist=--cm" before the first distance) beside the status text.
- (g) The app shall draw the barrier in text characters with the arm across the drawing while the gate is not open and raised upright while it is open.

### FR-7 — Panel gate box

- ~~(a) The app shall show on the Panel a gate card with "Compuerta", "Servomotor · " followed by the servo angle (FR-1.g), and a pill with the gate state ("—" before the first state).~~ Replaced by FR-7.c.
- ~~(b) WHEN the user taps "Detalle" on the gate card, the app shall show the Compuerta tab.~~ Replaced by FR-7.d.
- (c) The app shall show on the Panel a "[04] COMPUERTA" box with a small text drawing of the barrier (as FR-6.g), the gate state (FR-1.h) and "`<angle>`° · `<mode>`" with the mode as "auto" or "manual".
- (d) WHEN the user taps "detalle →" on that box, the app shall show the Compuerta tab.

## 5. Non-functional requirements

- **Look:** matches the *COMPUERTA* artboard and the Panel's box [04], using 001 plan §2 tokens; the barrier drawings are hidden from screen readers, which read the state text instead.
- **Safety:** the app never shows a gate position the station has not reported (FR-1, FR-3.b).
- **Security:** see 002 D4 — on a public broker anyone can publish to `climanet/compuerta/set`.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Mode changed on another phone | Retained `modo` message arrives → mode follows (FR-2.c). |
| Command sent, station never answers | State stays as last reported (FR-3.b). |
| Gate state unknown, MANUAL, user taps | Button reads "> ABRIR"; publishes `abrir` (FR-3.a). |
| Gate state arrives for the first time | No activity event (FR-5.a needs a known previous state). |
| Slider dragged and released twice quickly | Two publishes, the last value wins (retained). |
| "[+]" tapped five times quickly | Five publishes 21…25, the last wins (retained, FR-4.f). |
| "[-]" at 5 cm | Stays 5; no publish (FR-4.f). |
| Station reports `umbral` 80 | Ignored (FR-4.d); slider keeps its value. |
| Angle arrives as `87.6` | Shown "88°" (FR-1.e). |
| Angle 45 while state is `abierta` | "ang=45°"; arm drawn raised, by state (FR-6.g, D6). |
| Gate state unknown | "--"; barrier drawn closed (FR-6.g: "not open"). |

## 7. Out of scope

- The auto-open rule itself — runs on the station's firmware (unowned here).
- Counting openings over time — `005-history` FR-1.c.
- Persisting the event log across restarts — unowned (§10 D4).
- Drawing the arm at the reported angle — unowned; the arm follows the open/closed state (D6).

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and `flutter test` passes;
- with a desktop MQTT client subscribed to `climanet/#`, every mode change, command, slider release and "[-]"/"[+]" tap from the app shows up there, a published `abierta`/`cerrada` swaps the barrier drawing and adds an event row, and the Compuerta tab and the Panel box [04] match their artboards side by side.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects FR-1.a–b, FR-3.a, FR-4.b–d, T01) Payload formats are assumed from the design note "Tópicos MQTT asumidos (ajustar a los del ESP)": `abierta`/`cerrada` for state, `abrir`/`cerrar` for commands, an integer for the opening distance on `climanet/compuerta/umbral`. What does the firmware actually publish and accept?~~ → D6, D7
- ~~[NEED CLARIFICATION] Q2 (affects FR-2.b–c, T01) How does the station learn the mode? The design lists no mode topic; this spec adds a retained `climanet/compuerta/modo` (`auto`/`manual`). Alternatives: the station drops to manual on any `set` command and returns to auto on a separate command, or the app itself runs the auto rule.~~ → D8

## 10. Decisions taken

- **D1 — Gate state is never optimistic.** The mockup flips the state on tap; a lost command would then show a gate that isn't open. The state only changes on a state message (FR-3.b).
- **D2 — Every gate control is disabled while disconnected (FR-2.h).** A publish with no connection is lost silently.
- **D3 — Activity events come from state changes, titled by the current mode.** The state topic carries no cause; the mode at that moment is the best available reason. The first state after start is not an event, because nothing changed.
- **D4 — Activity is kept in memory only.** The list shows 3 recent items; durable counts of openings are `005-history`'s job.
- **D5 — Mode and opening distance are retained on the broker.** A phone that connects later, or the station after a reboot, gets the current values without asking.
- **D6 — The servo angle comes from `climanet/angulo`, not from the state.** Owner, 2026-11-18: the firmware publishes `servo/angulo` (renamed to `climanet/angulo`); a reported angle beats a guessed 90/0. Payload parsed like the readings (003 D5). The arm drawing still follows open/closed, because the illustration is a picture, not a gauge.
- **D7 — Gate payloads as proposed; state on `climanet/estado`.** Owner, 2026-11-18: state `abierta`/`cerrada` on `climanet/estado` (firmware `servo/estado`, renamed to the `climanet/` prefix); commands `abrir`/`cerrar` on `climanet/compuerta/set`, not retained; opening distance a whole number 5–60 on `climanet/compuerta/umbral`, retained. The firmware does not handle `set` or `umbral` yet and must add them.
- **D8 — Mode on a retained `climanet/compuerta/modo` (`auto`/`manual`).** Owner, 2026-11-18; the owner adds the variable and handler to the firmware.
- **D9 — Tech / ASCII gate.** 2026-11-19 (001 D5): copy in terminal voice (FR-1.h, FR-2.i–l), an event log of 4 rows with time to the second and the distance at the moment (FR-5.f–j), the barrier drawn in text characters that swap without animation (FR-6.d dropped, FR-6.g), "[-]"/"[+]" beside the opening-distance scale (FR-4.f). Each "[-]"/"[+]" tap publishes, like a slider release; at a step of 1 cm, waiting for a pause would save few messages and add a timer.
- **D10 — Selecting a mode also selects it in the app at once, while connected.** Owner, 2026-11-20 (proposed in round 1, accepted). FR-2.b only says to publish and FR-2.c selects on arrival; the app is subscribed to the retained `modo`, so the echo confirms it within a round trip, but without the local selection the segment would not move until then. Unlike the gate state (D1), the mode is the app's own setting, not a reported position. Mode payloads are trimmed and case-folded like the gate state (FR-1.a).

- **D11 — Accept the firmware's `Abierto`/`Cerrado`.** Owner, 2026-11-20 (bug: the Compuerta tab showed no state while the terminal log received `Abierto`/`Cerrado` on `climanet/estado`). The station's sketch publishes the masculine words, not the `abierta`/`cerrada` of D7, so FR-1.b discarded every state message; letter case was already folded (FR-1.a). The app now accepts both genders (FR-1.j), so a station flashed either way works.

- **D13 — "! sin respuesta" after 5 s without the commanded state.** Owner, 2026-11-20 (the gate ignored commands while the board still ran the old sketch, and the app gave no sign). 5 s covers the sketch's 2 s loop (it reads MQTT once per loop) plus the round trip to the broker, with margin. Only `estado` confirms: the sketch publishes `angulo` in the same step, and the open angle (179°) is firmware-specific. A late confirmation still clears the indicator. The mode gets no indicator: the sketch never publishes `modo`, so the echo the app receives is the broker returning the app's own retained message, which says nothing about the device.

- **D12 — The station sketch is in the repo and handles the gate topics.** Owner, 2026-11-20. `sketch_nov20a/` (ESP8266) subscribes on connect to `climanet/compuerta/modo`, `set` and `umbral` with the payloads of D7/D8: `umbral` a whole number 5–60 replaces the fixed 7 cm (7 stays until a value arrives); `manual` skips the distance rule; `abrir`/`cerrar` move the servo only in manual. `angulo` and `estado` are now published retained, and again on every connect, so a phone that connects later sees the gate at once and a reboot cannot leave a stale state. WiFi credentials live in a gitignored `sketch_nov20a/secrets.h` (template `secrets.h.example`). Not unit-tested: compile-checked with the ESP8266 core 2.4.2 toolchain. The sketch services MQTT continuously (T11): PubSubClient reads one packet per `client.loop()`, so with one call per 2 s loop the retained `manual` arrived seconds after every connect and the distance rule ran as in AUTO meanwhile.

### Taken while building

- **FR-1.a, FR-1.e, FR-2.b, FR-2.c, FR-3.a, FR-4.b, FR-4.c, FR-4.f** — live check (T06), 2026-11-20, by the build agent: the app's real MQTT link against broker.hivemq.com under a random topic prefix (so no real gate could move); a second client saw `modo` = manual, `set` = abrir, `umbral` = 33 then 34 from the app; its retained `modo` auto and `umbral` 42, `estado` cerrada → abierta and `angulo` 87.6 reached the app (AUTO, 42 cm, ABIERTA, 88°, one event "ABRE auto dist=--cm"). Visual pass of the Compuerta tab and the Panel box [04] next to the Tech artboards: OK by the owner (Alfonsonrx), 2026-11-20, relayed by the coordinator.

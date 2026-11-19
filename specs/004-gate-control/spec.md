# 004 — Gate control: state, mode, manual command, opening distance

Status: draft · Depends on: `001-foundation`, `002-mqtt-connection`, `003-live-panel`
Design source: artboard *Compuerta* and the gate card of *Panel en vivo* in the "ClimaNet App –
Mockup" canvas, read 2026-11-18.

## 1. Context and objective

The station drives a servo barrier, the "compuerta". In automatic mode the station opens it by
itself when an object comes closer than the opening distance; in manual mode only commands from the
app move it. The operator needs to see what the gate is doing and why, take over by hand, and tune
the distance that triggers it. This spec covers the Compuerta tab and the gate card on the Panel.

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

The state shown is always the state the station reports, never what the app last asked for (§10 D1).

- (a) WHEN a message arrives on `climanet/estado` with payload `abierta` or `cerrada` (any letter case), the app shall make it the current gate state.
- (b) IF a gate-state payload is anything else, THEN the app shall keep the previous gate state.
- (c) The app shall show the gate state as "Abierta" or "Cerrada", and "—" before the first state arrives.
- ~~(d) The app shall show the servo angle as "90°" while open and "0°" while closed.~~ Replaced by FR-1.e–g (D6).
- (e) WHEN a message arrives on `climanet/angulo` whose payload parses as a decimal number, the app shall make it, rounded to a whole number, the current servo angle.
- (f) IF an angle payload does not parse as a decimal number, THEN the app shall keep the previous servo angle.
- (g) The app shall show the servo angle as "`<angle>`°", and "—" before the first angle arrives.

### FR-2 — Gate mode

- (a) The app shall offer the modes "Automático" and "Manual", with "Automático" selected until the broker reports otherwise.
- (b) WHEN the user selects a mode, the app shall publish `auto` or `manual`, retained, to `climanet/compuerta/modo`.
- (c) WHEN a message `auto` or `manual` arrives on `climanet/compuerta/modo`, the app shall select that mode.
- (d) WHILE the mode is Manual, the app shall show a gate action button reading "Abrir" on the Panel and "Abrir compuerta" on the Compuerta tab when the gate is not open, and "Cerrar" / "Cerrar compuerta" when it is open.
- (e) WHILE the mode is Automático, the app shall show no gate action button.
- (f) WHILE the mode is Automático, the app shall show "Se abre sola con un objeto a menos de `<distance>` cm." on the Panel and "Se abre sola cuando un objeto está a menos de `<distance>` cm." on the Compuerta tab, with the opening distance.
- (g) WHILE the mode is Manual, the app shall show "Control manual desde la app." on the Panel.
- (h) WHILE disconnected, the app shall disable the mode selector, the gate action button and the opening-distance slider.

### FR-3 — Manual command

- (a) WHEN the user taps the gate action button, the app shall publish, not retained, to `climanet/compuerta/set` the payload `abrir` if the gate is not open and `cerrar` if it is open.
- (b) WHEN the app publishes a command, the app shall keep showing the previous gate state until a state message arrives.

### FR-4 — Opening distance

- (a) The app shall offer a slider for the opening distance from 5 to 60 cm in steps of 1, at 20 cm until the broker reports otherwise.
- (b) WHEN the user releases the slider, the app shall publish the opening distance as a whole number, retained, to `climanet/compuerta/umbral`.
- (c) WHEN a message arrives on `climanet/compuerta/umbral` whose payload is a whole number from 5 to 60, the app shall make it the opening distance.
- (d) IF an opening-distance payload is not a whole number from 5 to 60, THEN the app shall keep the previous opening distance.
- (e) The app shall show the opening distance as "`<n>` cm" above the slider.

### FR-5 — Recent activity

- (a) WHEN the gate state changes from a known state to the other one, the app shall record an event with the local time as `HH:MM`.
- (b) WHILE the mode is Automático, the app shall title a recorded event "Abierta automáticamente" with detail "Objeto a `<distance>` cm" for an opening, and "Cerrada automáticamente" with detail "Sin objetos cerca" for a closing.
- (c) WHILE the mode is Manual, the app shall title a recorded event "Abierta manualmente" or "Cerrada manualmente" with detail "Comando enviado a climanet/compuerta/set".
- (d) The app shall show the 3 newest events under "Actividad reciente", newest first, each with a green dot for an opening and a grey dot for a closing.
- (e) IF no event has been recorded, THEN the app shall show "Sin actividad reciente" in place of the list.

### FR-6 — Compuerta tab status

- (a) The app shall show the gate state as the large status text under "Estado actual", green while open and dark otherwise.
- (b) The app shall show a chip with the servo angle (FR-1.g) and a chip "Objeto a `<distance>` cm" ("Objeto a — cm" before the first distance).
- (c) The app shall draw the barrier arm raised 72° while open and level otherwise.
- (d) WHEN the gate state changes, the app shall animate the arm to its new angle over 700 ms with a slight overshoot.

### FR-7 — Panel gate card

- (a) The app shall show on the Panel a gate card with "Compuerta", "Servomotor · " followed by the servo angle (FR-1.g), and a pill with the gate state ("—" before the first state).
- (b) WHEN the user taps "Detalle" on the gate card, the app shall show the Compuerta tab.

## 5. Non-functional requirements

- **Look:** matches the *Compuerta* artboard and the Panel's gate card, using 001 plan §2 tokens.
- **Safety:** the app never shows a gate position the station has not reported (FR-1, FR-3.b).
- **Security:** see 002 D4 — on a public broker anyone can publish to `climanet/compuerta/set`.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Mode changed on another phone | Retained `modo` message arrives → mode follows (FR-2.c). |
| Command sent, station never answers | State stays as last reported (FR-3.b). |
| Gate state unknown, Manual, user taps | Button reads "Abrir"; publishes `abrir` (FR-3.a). |
| Gate state arrives for the first time | No activity event (FR-5.a needs a known previous state). |
| Slider dragged and released twice quickly | Two publishes, the last value wins (retained). |
| Station reports `umbral` 80 | Ignored (FR-4.d); slider keeps its value. |
| Angle arrives as `87.6` | Shown "88°" (FR-1.e). |
| Angle 45 while state is `abierta` | Chip "45°"; arm drawn raised, by state (FR-6.c, D6). |

## 7. Out of scope

- The auto-open rule itself — runs on the station's firmware (unowned here).
- Counting openings over time — `005-history` FR-1.c.
- Persisting the activity list across restarts — unowned (§10 D4).
- Drawing the arm at the reported angle — unowned; the arm follows the open/closed state (D6).

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and `flutter test` passes;
- with a desktop MQTT client subscribed to `climanet/#`, every mode change, command and slider release from the app shows up there, a published `abierta`/`cerrada` moves the arm and adds an activity row, and the Compuerta tab and the Panel gate card match their artboards side by side.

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

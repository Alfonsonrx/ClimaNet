# 003 — Live panel · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/store.dart` | + `temp`, `hum` (`double?`), `dist` (`int?`), `updatedAt`, `lastHour: List<(DateTime, double)>` (trimmed to 60 min on each add), `threshold = 20` (004 makes it live); `registerReadings()` registering the 3 topics of §3 with their handlers; getters `tempLabel`, `humLabel`, `distLabel`, `lastHourMin`, `lastHourMax` | FR-1.a–e, FR-3.b–c, FR-4.c, FR-5.d |
| `lib/widgets.dart` | + `Sparkline(points, line, fill)` painter: area fill, 2.5 px round line, white dot with lime 2.5 px ring on the last point; nothing under 2 points; exposes computed offsets for tests | FR-3.d–e |
| `lib/screens/panel.dart` | `PanelScreen(store, goTo)`: header, title row, temperature hero, humidity + distance grid; a trailing slot 004 fills with the gate card | FR-1.e–g, FR-2, FR-3, FR-4, FR-5 |
| `lib/main.dart` | call `store.registerReadings()`; Shell tab 0 → `PanelScreen` | FR-1 |
| `test/store_readings_test.dart`, `test/sparkline_test.dart`, `test/panel_test.dart` | §5 | all |

## 2. Data model

In memory only. `lastHour` holds at most one entry per received temperature in the last 60 min
(≈ 720 at the design's rate). `005-history` keeps anything longer.

## 3. Surface

### Topics declared (002 FR-3.a order)

| Dir | Topic | Payload | Retain | FR |
|---|---|---|---|---|
| SUB | `climanet/temperatura` | decimal text, °C | — | FR-1.a |
| SUB | `climanet/humedad` | decimal text, % | — | FR-1.b |
| SUB | `climanet/distancia` | decimal text, cm | — | FR-1.c |

### Screen — tab 0 "Panel", artboard `Main.dc.html`

Top to bottom, 12 px gaps:
- Header: logo `IconTile` (42, radius 13, `C.primary` bg, `C.lime` thermostat), "ClimaNet" grotesk 21/700, "Estación · Sede Arica" 12 muted; `StatusPill` right (okDot/okSoft or offDot/neutralSoft) → `goTo(3)`.
- Title row: "Panel en vivo" grotesk 26/600, "Actualizado HH:MM:SS" 12 muted (baseline aligned).
- Temperature hero: `C.primary`, radius 24, padding 18/18/14; label row (icon + "Temperatura" 14/600 `C.onHero1`, label chip white 14 % alpha); value grotesk 64/600 + "°C" 26/500 `C.onHero2`; Mín/Máx 12 `C.onHero3` with 17/600 white values; `Sparkline` 64 high (lime line, lime 18 % fill); captions 11 `C.onHero2`.
- Two-column grid: humidity `AppCard` (icon + "Humedad" 13/600 `C.blue`; value 30/600 + "%" 15 muted; 40 px `CircularProgressIndicator(value, strokeWidth 5, color C.blue, background C.blueSoft, round cap)`; label 12 muted) and distance `AppCard` (icon `sensors` + "Distancia" 13/600 `C.purple`; value 30/600 + "cm"; 8 px bar track `C.purpleSoft`, fill `C.purple` via `AnimatedFractionallySizedBox` 600 ms, 2×16 px `C.ink` marker at the opening-distance fraction; label 12 muted).
- Slot for 004's gate card.

## 4. Technical decisions

- **D1 — Readings parsed with `double.tryParse(payload.trim())`.** Rejects `24,6`, `NaN` is rejected explicitly. (FR-1.a–d)
- **D2 — Humidity ring is `CircularProgressIndicator(value:)`; distance bar is `AnimatedFractionallySizedBox` in a `Stack`.** *Discarded:* custom painters for both — Flutter already draws them. (FR-4.b, FR-5.b–c)
- **D3 — One `Sparkline` painter, reused nowhere else.** 005's axis chart differs (grid, labels, gaps) and gets its own painter. (FR-3.d–e)
- **D4 — `threshold` field lives in the store from this spec, fixed at 20 until 004.** Keeps 003 buildable before 004. (FR-5.c–d)

## 5. Test strategy

Store tests use a fixed clock and call `onMessage` (002) directly. Widget tests pump `PanelScreen` at
390×844. Test names cite `003 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | When `24.6` on temperatura / Then temp 24.6 | event |
| FR-1.b | When `75.8` on humedad / Then hum 75.8 | event |
| FR-1.c | When `31.6` on distancia / Then dist 32 | event |
| FR-1.d | Given temp 24.6 / When `hot`, `24,6`, `NaN` / Then temp 24.6 | negative |
| FR-1.e | Given clock 21:33:05 / When any message / Then "Actualizado 21:33:05" | event |
| FR-1.f | Given readings, connected / When `onDisconnected()` / Then the values still show | state |
| FR-1.g | Fresh store / Then "—" for each reading | positive |
| FR-2.a | Pump / Then "ClimaNet" and "Estación · Sede Arica" | positive |
| FR-2.b | Connected → "En línea"; disconnected → "Sin conexión" | positive |
| FR-2.c | When pill tapped / Then `goTo(3)` called | event |
| FR-3.a | temp 24.6 / Then "24.6" and "°C" | positive |
| FR-3.b | 17.9 → "Fresco"; 18 and 26 → "Agradable"; 26.1 → "Caluroso" | positive |
| FR-3.c | temps 22.1 (61 min ago), 23.0, 24.6 / Then "23.0°", "24.6°" | positive |
| FR-3.d | 3 temps in the last hour / Then Sparkline has 3 offsets, oldest leftmost, dot at the last | positive |
| FR-3.e | 1 temp / Then Sparkline paints no path | negative |
| FR-4.a | hum 75.8 / Then "75.8" and "%" | positive |
| FR-4.b | hum 75.8 → ring value 0.758; 120 → 1.0 | positive |
| FR-4.c | 39.9 → "Ambiente seco"; 40 and 70 → "Humedad normal"; 70.1 → "Ambiente húmedo" | positive |
| FR-5.a | dist 32 / Then "32" and "cm" | positive |
| FR-5.b | dist 32 → widthFactor 0.32; 140 → 1.0 | positive |
| FR-5.c | threshold 20 → marker at 0.20 of the width; 35 → 0.35 | positive |
| FR-5.d | threshold 20: dist 19 → "Objeto detectado"; 20 → "Sin objetos cerca" | positive |

## 6. Build order

1. Store readings (pure).
2. Sparkline painter.
3. Panel screen, then the live check.

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 store; §3 topics; §4 D1; §5 |
| FR-2 | §1 panel; §3 screen; §5 |
| FR-3 | §1 store, widgets, panel; §3 screen; §4 D3; §5 |
| FR-4 | §1 store, panel; §3 screen; §4 D2; §5 |
| FR-5 | §1 store, panel; §3 screen; §4 D2, D4; §5 |

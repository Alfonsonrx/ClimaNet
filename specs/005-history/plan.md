# 005 — History · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/history.dart` | `History`: per-minute buckets, `add(time, {temp, hum, counted, opening})`, `prune(now)`, `query(range, now)` → `{temp, hum: List<double?>, msgs, opens, xLabels, tempAxis, humAxis, tempStats, humStats}`, `toJson` / `fromJson` | FR-1.a–d, FR-2.b–f,h |
| `lib/store.dart` | + `history` field; in `onMessage` count every message; in the temperatura/humedad handlers add the value; register on 004's `onGateOpened` hook | FR-1.a–c |
| `lib/persist.dart` | + `loadHistory(dir)` (empty on missing/corrupt), `saveHistory(dir, h)` (prunes first, writes to a temp file then renames) | FR-1.d–e |
| `lib/widgets.dart` | + `AxisChart(values: List<double?>, color, axis)`: 3 grid lines (`C.divider`, baseline `C.border2`), y labels 10 px muted in a 30 px gutter, line 2.25 px, 8 % area fill, nulls skipped, "Sin datos suficientes" under 2 points; exposes computed offsets | FR-2.c,e,g |
| `lib/screens/historial.dart` | `HistorialScreen(store)` | FR-2 |
| `lib/main.dart` | load history at start; `Timer.periodic(1 min)` → `saveHistory`; save on `AppLifecycleState.paused`/`detached`; tab 1 → `HistorialScreen` | FR-1.e |
| `test/history_test.dart`, `test/persist_history_test.dart`, `test/axis_chart_test.dart`, `test/historial_test.dart` | §5 | all |

### Query (pseudocode)

```
slots(range, now):
  1h  → 12 slots of 5 min ending at now's minute
  24h → 24 slots of 1 h ending at now's hour
  7d  → 7 slots of 1 day (local midnight) ending today
per slot: temp = Σts / Σtn (null if Σtn == 0); same for hum; msgs += Σc; opens += Σo
axis(values): lo = floor(min − 0.5), hi = ceil(max + 0.5), mid = (lo + hi) / 2
stats(values non-null): min, avg, max
xLabels: 1h  → ["-60 min","-45","-30","-15","Ahora"]
         24h → [hh(now−24h), hh(now−18h), hh(now−12h), hh(now−6h), "Ahora"] as "HH:00"
         7d  → weekdayEs of each of the 7 days
```

## 2. Data model

`history.json` in the app-support directory (next to 002's `settings.json`). One row per minute that
saw a message.

| Field | Type | Meaning |
|---|---|---|
| m | int | minutes since epoch (UTC) |
| ts / tn | double / int | temperature sum / count |
| hs / hn | double / int | humidity sum / count |
| c | int | messages received |
| o | int | gate openings (closed→open) |

```json
{"v":1,
 "rows":[{"m":29903520,"ts":49.1,"tn":2,"hs":151.4,"hn":2,"c":12,"o":1},
         {"m":29903521,"ts":24.7,"tn":1,"hs":75.9,"hn":1,"c":6,"o":0}]}
```

Sums + counts (not averages) so any slot (5 min, hour, day) averages exactly. Worst case 10 080 rows
≈ 600 KB.

## 3. Surface

Screen — tab 1 "Historial", artboard `Historial.dc.html`, top to bottom with 12 px gaps:
- Header: "Historial" grotesk 26/600, "Lecturas recibidas desde el broker MQTT" 13 muted.
- `PillSegmented` ranges, track `C.trackAlt`, radius 14 / segments 10.
- Two stat tiles (white, radius 16, padding 12/14): "Mensajes recibidos", "Aperturas de compuerta", 12 muted label + grotesk 22/600.
- Temperature card (radius 20, padding 14/16): `device_thermostat` + "Temperatura" 14/600 `C.orange`, unit "°C" right; `AxisChart` 106 high in `C.orange`; x labels 11 muted (left gutter 30); stats row Mín / Promedio / Máx (11 muted + grotesk 16/600), top border `C.divider`.
- Humidity card: same, `water_drop_outlined` + "Humedad" `C.blue`, unit "%".

No topics of its own.

## 4. Technical decisions

- **D1 — History in one JSON file, rewritten at most once a minute.** *Discarded:* sqflite (needs ffi setup on Windows), shared_preferences (not for 600 KB). `ponytail:` full rewrite per save; switch to append-only lines if saves show up in frame timing. (FR-1)
- **D2 — Buckets keyed by UTC minute, slots computed in local time.** Clock changes can't duplicate rows; day slots still start at local midnight. (FR-1.a, FR-2.b)
- **D3 — `AxisChart` is its own painter**, not 003's `Sparkline`: it has a grid, labels and gaps. *Discarded:* fl_chart — two plain line charts. (FR-2.c,e,g)
- **D4 — Write via temp file + rename.** A kill mid-write leaves the previous file, never a half one. (FR-1.e)
- **D5 — The screen re-queries on every store notification.** A query over ≤ 10 k rows is well under a frame; no cache. `ponytail:` add a per-minute cache if profiling shows it. (FR-2)

## 5. Test strategy

`History` tests are pure with fixed times. The store hook is tested through `onMessage`. Persistence
uses `Directory.systemTemp.createTempSync()`. Widget tests pump at 390×844. Test names cite
`005 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | When temps 24 and 25 in one minute / Then bucket ts 49, tn 2 | event |
| FR-1.b | When 3 messages on any topics in one minute / Then c 3 | event |
| FR-1.c | Given closed / When `abierta` / Then o 1; open → open / Then still 1 | event |
| FR-1.d | Given rows 8 and 6 days old / When prune / Then only the 6-day row is left | positive |
| FR-1.e | Given History saved to a temp dir / When reloaded / Then equal rows; corrupt file → empty | event |
| FR-2.a | First pump / Then "24 horas" selected | positive |
| FR-2.b | Given a reading every minute for 7 days / Then query lengths 12 / 24 / 7 with averages of their slots | positive |
| FR-2.c | Given hours 3–5 empty / Then nulls there; AxisChart offsets skip them | positive |
| FR-2.d | now = Wed 14:20 → 24 h labels "14:00", "20:00", "02:00", "08:00", "Ahora"; 7 d ends "Mié" | positive |
| FR-2.e | temps 21.2…23.1 → "24", "22.0", "20"; humidity mid printed without decimals | positive |
| FR-2.f | Given range values / Then Mín, Promedio, Máx one decimal | positive |
| FR-2.g | 1 point / Then "Sin datos suficientes" | negative |
| FR-2.h | 1204 messages, 3 openings in range / Then "1.204", "3" | positive |

## 6. Build order

1. `History` (pure).
2. Store hook and persistence.
3. `AxisChart`.
4. Historial tab, then `main.dart` save timer, then the live check.

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 history, store, persist, main; §2; §4 D1, D2, D4; §5 |
| FR-2 | §1 history + pseudocode, widgets, historial; §3; §4 D3, D5; §5 |

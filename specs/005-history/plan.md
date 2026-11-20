# 005 — History · Implementation plan

Status: built · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

Revised 2026-11-19 for the *Tech / ASCII* Historial (spec D5) before anything was built: recording and
persistence are unchanged; the charts, labels and counts are drawn as text.

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/history.dart` | `History`: per-minute buckets, `add(time, {temp, hum, counted, opening})`, `prune(now)`, `query(range, now)` → `{temp, hum: List<double?>, msgs, opens, xLabels, tempStats, humStats}`, `toJson` / `fromJson`; pure text functions `textChart(values, decimals)` → 7 labelled rows or `null`, `axisLines(labels)` → 2 lines, `statsTable(tempStats, humStats)` → 6 lines | FR-1.a–d, FR-2.b–c,k–n,p |
| `lib/store.dart` | + `history` field; in `onMessage` count every message; in the temperatura/humedad handlers add the value; register on 004's `onGateOpened` hook | FR-1.a–c |
| `lib/persist.dart` | + `loadHistory(dir)` (empty on missing/corrupt), `saveHistory(dir, h)` (prunes first, writes to a temp file then renames) | FR-1.d–e |
| `lib/screens/historial.dart` | `HistorialScreen(store)` | FR-2 |
| `lib/main.dart` | load history at start; `Timer.periodic(1 min)` → `saveHistory`; save on `AppLifecycleState.paused`/`detached`; tab 1 → `HistorialScreen` | FR-1.e |
| `test/history_test.dart`, `test/text_chart_test.dart`, `test/persist_history_test.dart`, `test/historial_test.dart` | §5 | all |

### Query and text chart (pseudocode)

```
slots(range, now):
  1h  → 12 slots of 5 min ending at now's minute
  24h → 24 slots of 1 h ending at now's hour
  7d  → 7 slots of 1 day (local midnight) ending today
per slot: temp = Σts / Σtn (null if Σtn == 0); same for hum; msgs += Σc; opens += Σo
stats(values non-null): min, avg, max
xLabels: 1h  → ["-60m","-45","-30","-15","ahora"]
         24h → [hh(now−24h), hh(now−18h), hh(now−12h), hh(now−6h)] as "HHh", then "ahora"
         7d  → weekdayEs of each of the 7 days

textChart(values, dec):                                   // C = 36 columns, R = 7 rows
  pts = values with nulls filled by linear interpolation between neighbours,
        trailing nulls take the last value                // FR-2.c
  columns whose slot position lies before the first known slot are blank   // spec D7
  if count(non-null values) == 0: return null             // FR-2.o
  v = resample(pts, 36)                                   // linear, ends kept    FR-2.k
  lo = floor(min(v) − 1); hi = ceil(max(v) + 0.5)         // FR-2.m
  lv[c] = max(1, round((v[c] − lo) / (hi − lo) · 7 · 8))  // eighths of a row
  row r (6 → 0): label (hi | (hi+lo)/2 | lo at r = 6 | 3 | 0, else blank) padded to 5, "┤",
                 then per column: r < lv/8 ? '█' : (r == lv/8 and lv%8 > 0 ? '▁▂▃▄▅▆▇'[lv%8 − 1] : ' ')

axisLines(labels): "     └" + 36 '─' with '┬' at each label's column (spread evenly over 0..35),
                   then the labels under them: first left-aligned, last right-aligned, others centred

statsTable(t, h): ┌──────┬───────┬───────┬───────┐ / │      │ MÍN   │ PROM  │ MÁX   │ / ├…┤ /
                  │ TEMP │ 23.0° │ … / │ HUM  │ 68%   │ … / └…┘   ("--" for a missing value)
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

Screen — tab 1 "HISTORIAL", artboard `Tech-Historial.dc.html`, under 002's top bar; padding 14/16/12,
16 px gaps:
- `TitleBlock("lecturas recibidas por mqtt", "HISTORIAL")`, then "rx_msgs 17.280 │ aperturas 41" 11 `C.muted` with the numbers in `C.text`.
- `Segmented` ranges 1H / 24H / 7D, 40 high (44 hit), `labelOf` brackets the selected label.
- `TermBox("[TEMP] °C", legendColor: C.amber)`: `textChart(temp, 1)` 12 px `C.amber`, line height 1.05, in `Semantics(label: "Gráfico de temperatura")`; `axisLines` 12 px `C.muted`, line height 1.3, `ExcludeSemantics`; or "-- sin datos suficientes" 11 `C.muted`.
- `TermBox("[HUM] %", legendColor: C.cyan)`: same with `textChart(hum, 0)`, "Gráfico de humedad".
- `TermBox("[RESUMEN]", fill: C.panel)`: `statsTable` 12 px `C.text`, line height 1.25.

No topics of its own.

## 4. Technical decisions

- **D1 — History in one JSON file, rewritten at most once a minute.** *Discarded:* sqflite (needs ffi setup on Windows), shared_preferences (not for 600 KB). `ponytail:` full rewrite per save; switch to append-only lines if saves show up in frame timing. (FR-1)
- **D2 — Buckets keyed by UTC minute, slots computed in local time.** Clock changes can't duplicate rows; day slots still start at local midnight. (FR-1.a, FR-2.b)
- **D3 — `AxisChart` painter.** Reversed 2026-11-19 (spec D5): charts are text built by `textChart` (001 plan D10), tested as strings. *Discarded:* fl_chart — the design is glyphs. (FR-2.k, FR-2.m)
- **D4 — Write via temp file + rename.** A kill mid-write leaves the previous file, never a half one. (FR-1.e)
- **D5 — The screen re-queries on every store notification.** A query over ≤ 10 k rows is well under a frame; no cache. `ponytail:` add a per-minute cache if profiling shows it. (FR-2)
- **D6 — Gaps are filled by interpolation before resampling.** Resampling straight over nulls would compress time; interpolating keeps every column at its time and is what "join the neighbouring points" means for a column chart. Columns before the first reading are blank, not filled (spec D7, 2026-11-20). (FR-2.c, FR-2.k)

## 5. Test strategy

`History` and the text functions are pure with fixed times. The store hook is tested through
`onMessage`. Persistence uses `Directory.systemTemp.createTempSync()`. Widget tests pump at 390×844.
Test names cite `005 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | When temps 24 and 25 in one minute / Then bucket ts 49, tn 2 | event |
| FR-1.b | When 3 messages on any topics in one minute / Then c 3 | event |
| FR-1.c | Given closed / When `abierta` / Then o 1; open → open / Then still 1 | event |
| FR-1.d | Given rows 8 and 6 days old / When prune / Then only the 6-day row is left | positive |
| FR-1.e | Given History saved to a temp dir / When reloaded / Then equal rows; corrupt file → empty | event |
| FR-2.b | Given a reading every minute for 7 days / Then query lengths 12 / 24 / 7 with averages of their slots | positive |
| FR-2.c | Given hours 3–5 empty / Then nulls there; `textChart` columns over those hours lie between their neighbours | positive |
| FR-2.i | First pump / Then 24H selected | positive |
| FR-2.j | First pump / Then "[24H]", "1H", "7D"; tap 1H → "[1H]", "24H" | state |
| FR-2.k | Rising values / Then 7 rows, each 5 + 1 + 36 chars; bottom row all "█"; a column at hi tops with "█" in row 6 | positive |
| FR-2.l | now = Wed 14:20 → 24H labels "14h", "20h", "02h", "08h", "ahora"; 7D ends "mi"; 1H "-60m"…"ahora" | positive |
| FR-2.m | temps 21.2…23.1 → labels "24.0", "22.0", "20.0"; humidity 68…74 → "75", "71", "67" | positive |
| FR-2.n | Given range values / Then table rows "TEMP", "HUM" with MÍN/PROM/MÁX, "23.0°", "68%" | positive |
| FR-2.o | No points / Then "-- sin datos suficientes"; 1 point / Then drawn from its slot | negative |
| FR-2.p | 1204 messages, 3 openings in range / Then "rx_msgs 1.204 │ aperturas 3" | positive |

## 6. Build order

1. `History` and text functions (pure).
2. Store hook and persistence.
3. Historial tab, then `main.dart` save timer, then the live check.

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 history, store, persist, main; §2; §4 D1, D2, D4; §5 |
| FR-2 | §1 history + pseudocode, historial; §3; §4 D3, D5, D6; §5 |

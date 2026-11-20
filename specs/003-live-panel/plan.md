# 003 — Live panel · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

Rewritten 2026-11-19 for the *Tech / ASCII* Panel (spec D6) before anything was built.

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/store.dart` | + `temp`, `hum` (`double?`), `dist` (`int?`), `lastMessageAt` (`DateTime?`), `lastHour: List<(DateTime, double)>` (trimmed to 60 min on each add), `threshold = 20` (004 makes it live); `registerReadings()` registering the 3 topics of §3 with their handlers; `lastMessageAt` set in `onMessage` | FR-1.a–d,f,h |
| `lib/readings.dart` | Pure functions, no Flutter: `tempLabel(t)`, `humLabel(h)`, `distLabel(d, thr)` → `(text, near)`, `hourStats(lastHour)` → `(min, max, delta)?`, `sparkline(lastHour, now)` → 40-char string or `''`, `humBar(h)` → `[` + 14 cells + `]`, `distTrack(d, thr)` → `))` + 14 cells | FR-3.e–i, FR-4.d–e, FR-5.e–g |
| `lib/screens/panel.dart` | `PanelScreen(store, goTo, {gateBox})`: title block, rx line, temperature box, humidity + distance row, the `gateBox` slot 004 fills, RX_LOG | FR-1.f,h–k, FR-2.d, FR-3, FR-4, FR-5, FR-6 |
| `lib/main.dart` | call `store.registerReadings()`; Shell tab 0 → `PanelScreen` | FR-1 |
| `test/store_readings_test.dart`, `test/readings_test.dart`, `test/panel_test.dart` | §5 | all |

### Text charts (pseudocode)

```
sparkline(lastHour, now):
  if lastHour.length < 2: return ''                                    // FR-3.e
  slot k in 0..39 covers [now − (40−k)·90 s, now − (39−k)·90 s)
  v[k] = average of the temps in slot k, or null
  lo = min(v non-null); span = max(max(v non-null) − lo, 0.4)
  char[k] = v[k] == null ? ' ' : '▁▂▃▄▅▆▇█'[round((v[k] − lo) / span · 7)]   // FR-3.i

humBar(h):   n = clamp(round(h / 100 · 14), 0, 14);  '[' + '█'·n + '░'·(14 − n) + ']'   // FR-4.d

distTrack(d, thr):
  obj = d == null ? null : min(13, d ~/ 5);  mark = min(13, thr ~/ 5)
  '))' + for i in 0..13: i == obj ? '■' : i == mark ? '¦' : '·'                       // FR-5.e–f

hourStats(lastHour): (min, max, newest − oldest)                                       // FR-3.g–h
delta text: (d >= 0 ? '+' : '') + d.toStringAsFixed(1)
```

## 2. Data model

In memory only. `lastHour` holds one entry per received temperature in the last 60 min (≈ 720 at
the station's rate). `005-history` keeps anything longer. The RX_LOG reads 002's `log` (rx lines).

## 3. Surface

### Topics declared (002 FR-4 order; registered by key, names are 006's defaults)

| Dir | Topic | Payload | Retain | FR |
|---|---|---|---|---|
| SUB | `climanet/temperatura` | decimal text, °C | — | FR-1.a |
| SUB | `climanet/humedad` | decimal text, % | — | FR-1.b |
| SUB | `climanet/distancia` | decimal text, cm | — | FR-1.c |

### Screen — tab 0 "PANEL", artboard `Tech-Panel.dc.html`

Under 002's top bar; padding 14/16/12, 16 px gaps:
- `TitleBlock("estación meteorológica iot", "PANEL_EN_VIVO")`, then "rx HH:MM:SS · msg #1.204" 11 `C.muted` (`clockDash` before the first message).
- `TermBox("[01] TEMPERATURA", legendColor: C.amber)`, 8 px gaps: row of value 54/700 `C.amber` (−0.04 em) + "°C" 18/500 `C.muted`, and the label chip right (11/700 `C.amber`, padding 4/8, 1 px `C.amberDim`, radius 2); sparkline 13 px `C.amber`, line height 1.1, `ExcludeSemantics`; captions "-60m" "-30m" "ahora" 10 `C.muted`, spaced between; a 1 px dashed `C.border` top line, then "mín 23.0", "máx 24.6", "Δ +1.4" 11 `C.muted` with values in `C.text`, 14 px gaps.
- Row of two equal `TermBox`es, 12 px gap: "[02] HUMEDAD" (`C.cyan`): value 28/700 + "%" 14 `C.muted`; `humBar` 12 `C.cyan`; label 11 `C.muted`. "[03] DISTANCIA" (`C.purple`): value 28/700 + "cm" 14 `C.muted`; `distTrack` 12 `C.purple`; label 11, `C.red` 700 when near, `C.muted` otherwise.
- `gateBox` slot (004 FR-7).
- `TermBox("[05] RX_LOG", legendColor: C.muted, fill: C.panel)`, 3 px gaps: up to 3 rows 11 px, no wrap: time `C.muted`, "←" `C.green`, topic `C.text` with ellipsis, payload 700 `C.amber`; or "-- sin mensajes" `C.muted`.

## 4. Technical decisions

- **D1 — Readings parsed with `double.tryParse(payload.trim())`.** Rejects `24,6`; `NaN` and infinities are rejected explicitly. (FR-1.a–d)
- **D2 — Text charts are strings built by pure functions (001 plan D10).** Each chart is tested as a string; the later original style (001 D6) reuses `hourStats` and the labels and draws its own painters. *Discarded:* `CustomPainter` per chart — the design is glyphs. (FR-3.i, FR-4.d, FR-5.e–f)
- **D3 — Sparkline averages 90-second slots instead of taking the last 40 readings.** A time axis keeps "-30m" true when the station publishes unevenly or the app was disconnected; empty slots show as spaces. (FR-3.i)
- **D4 — `threshold` field lives in the store from this spec, fixed at 20 until 004.** Keeps 003 buildable before 004. (FR-5.f–g)
- **D5 — RX_LOG reads 002's log instead of keeping its own list.** One record of what arrived; the Panel filters rx lines and takes the newest 3. (FR-6.a)

## 5. Test strategy

`readings_test.dart` is pure. Store tests use a fixed clock and call `onMessage` (002) directly. Widget
tests pump `PanelScreen` at 390×844. Test names cite `003 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | When `24.6` on temperatura / Then temp 24.6 | event |
| FR-1.b | When `75.8` on humedad / Then hum 75.8 | event |
| FR-1.c | When `31.6` on distancia / Then dist 32 | event |
| FR-1.d | Given temp 24.6 / When `hot`, `24,6`, `NaN` / Then temp 24.6 | negative |
| FR-1.f | Given readings, connected / When `onDisconnected()` / Then the values still show | state |
| FR-1.h | Given clock 21:33:05 / When any message / Then "rx 21:33:05" | event |
| FR-1.i | Given 1204 messages / Then "· msg #1.204" | positive |
| FR-1.j | Fresh store / Then "rx --:--:--" | positive |
| FR-1.k | Fresh store / Then "--" for each reading | positive |
| FR-2.d | Pump / Then "// estación meteorológica iot" and "PANEL_EN_VIVO" | positive |
| FR-3.a | temp 24.6 / Then "24.6" and "°C" | positive |
| FR-3.e | 1 temp / Then `sparkline` returns `''` and no sparkline row shows | negative |
| FR-3.f | 17.9 → "FRESCO"; 18 and 26 → "AGRADABLE"; 26.1 → "CALUROSO" | positive |
| FR-3.g | temps 22.1 (61 min ago), 23.0, 24.6 / Then "mín 23.0", "máx 24.6" | positive |
| FR-3.h | same / Then "Δ +1.6"; 24.6 then 24.3 → "Δ -0.3" | positive |
| FR-3.i | readings rising over the hour / Then 40 chars, first "▁", last "█"; a flat hour → all "▁"; an empty 90 s slot → " " at its index | positive |
| FR-3.j | Pump with 2+ temps / Then "-60m", "-30m", "ahora" | positive |
| FR-4.a | hum 75.8 / Then "75.8" and "%" | positive |
| FR-4.d | 75.8 → `[███████████░░░]` (11 filled); 0 → 14 "░"; 120 → 14 "█" | positive |
| FR-4.e | 39.9 → "> seco"; 40 and 70 → "> normal"; 70.1 → "> húmedo" | positive |
| FR-5.a | dist 32 / Then "32" and "cm" | positive |
| FR-5.e | dist 32 → "■" at cell 6; 140 → cell 13; null → no "■" | positive |
| FR-5.f | thr 20, dist 32 → "¦" at cell 4; dist 22 → cell 4 is "■", no "¦" | positive |
| FR-5.g | thr 20: dist 19 → "! OBJETO CERCA" (near); 20 → "> despejado" | positive |
| FR-6.a | 4 rx lines + 1 tx line / Then 3 newest rx rows, newest first, "21:33:05 ← climanet/humedad 75.8" | positive |
| FR-6.b | Fresh store / Then "-- sin mensajes" | negative |

## 6. Build order

1. Store readings (pure) and `readings.dart` (pure) — independent.
2. Panel screen, then the live check.

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 store, panel; §3 topics; §4 D1; §5 |
| FR-2 | §1 panel; §3 screen; §5 (FR-2.a–c struck → 002 FR-6) |
| FR-3 | §1 readings, panel; §1 pseudocode; §3 screen; §4 D2, D3; §5 |
| FR-4 | §1 readings, panel; §3 screen; §4 D2; §5 |
| FR-5 | §1 readings, panel; §3 screen; §4 D2, D4; §5 |
| FR-6 | §1 panel; §2; §3 screen; §4 D5; §5 |

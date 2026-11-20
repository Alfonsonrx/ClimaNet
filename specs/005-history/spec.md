# 005 — History: recording readings and the Historial tab

Status: built · Depends on: `001-foundation`, `002-mqtt-connection`, `003-live-panel`, `004-gate-control`
Design source: artboard *HISTORIAL* (page *Tech / ASCII*) of the "ClimaNet App – Mockup" canvas, read
2026-11-19 (001 D5). Revised from the *Historial* artboard (page *Original*) before anything was built.

## 1. Context and objective

The Panel shows "now" and the last hour. Operators also want trends: did it get hot this afternoon,
is humidity climbing this week, how often did the gate open. The station keeps no history (D4), so
the app records what it receives and draws temperature and humidity over the last hour, 24 hours and
7 days, with message and gate-opening counts.

**Objective:** the Historial tab shows temperature and humidity charts and counts for the selected
range, from readings the app recorded, surviving app restarts.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Reads trends and counts over time. |
| Installer | Uses the "rx_msgs" count to see whether the station published steadily. |

## 3. User stories

- As an operator, I want temperature and humidity over 1 hour, 24 hours and 7 days, so that I can see trends.
- As an operator, I want min, average and max for the range, so that I don't read them off a chart.
- As an operator, I want to know how many times the gate opened, so that I can spot unusual activity.

## 4. Functional requirements

### FR-1 — Recording

Minute buckets keep a week small enough to rewrite as one file (plan D1).

- (a) WHEN a temperature or humidity reading is accepted (003 FR-1), the app shall add it to the history bucket of its arrival minute.
- (b) WHEN any message arrives, the app shall count it in the history bucket of its arrival minute.
- (c) WHEN the gate state changes from closed to open (004 FR-5.a), the app shall count one opening in the history bucket of that minute.
- (d) The app shall discard history buckets older than 7 days.
- (e) WHEN the app starts, the app shall restore the history recorded before it was closed.

### FR-2 — Historial tab

- ~~(a) The app shall offer the ranges "Última hora", "24 horas" and "7 días", with "24 horas" selected when the tab first opens.~~ Replaced by FR-2.i–j (001 D7).
- (b) The app shall plot for "Última hora" 12 points (each the average of a 5-minute slot), for "24 horas" 24 points (one per hour) and for "7 días" 7 points (one per day), each range ending now.
- (c) The app shall leave out a slot with no readings and join the neighbouring points.
- ~~(d) The app shall label the x axis "-60 min", "-45", "-30", "-15", "Ahora" for "Última hora"; the clock hours `HH:00` at 24, 18, 12 and 6 hours ago then "Ahora" for "24 horas"; and the 7 weekday abbreviations of the 7 days ending today for "7 días".~~ Replaced by FR-2.l.
- ~~(e) The app shall label the y axis with lo = ⌊min − 0.5⌋, hi = ⌈max + 0.5⌉ and their midpoint, the midpoint with one decimal for temperature and none for humidity.~~ Replaced by FR-2.m.
- ~~(f) The app shall show "Mín", "Promedio" and "Máx" of the range's readings, one decimal.~~ Replaced by FR-2.n.
- ~~(g) IF a range has fewer than 2 points for a chart, THEN the app shall show "Sin datos suficientes" in place of that chart's line.~~ Replaced by FR-2.o.
- ~~(h) The app shall show "Mensajes recibidos" and "Aperturas de compuerta" as the counts in the selected range (001 FR-4.a).~~ Replaced by FR-2.p.

- (i) The app shall offer the ranges "1H", "24H" and "7D", with "24H" selected when the tab first opens.
- (j) The app shall show the selected range's label in brackets ("[24H]").
- (k) The app shall draw each chart as columns of block characters 36 wide and 7 rows high, the range's points linearly resampled to 36 columns, each column filled from the bottom row with "█" and topped by "▁"…"▇" for the remainder, at least one eighth of a row high.
- (l) The app shall label the x axis "-60m", "-45", "-30", "-15", "ahora" for "1H"; the clock hours as `HHh` at 24, 18, 12 and 6 hours ago then "ahora" for "24H"; and the 7 weekday abbreviations of the 7 days ending today (001 FR-4.f) for "7D".
- (m) The app shall label the top, middle and bottom rows of the y axis with hi = ⌈max + 0.5⌉, (hi + lo) / 2 and lo = ⌊min − 1⌋, with one decimal for temperature and none for humidity.
- (n) The app shall show under "[RESUMEN]" a table with columns "MÍN", "PROM" and "MÁX" and rows "TEMP" (one decimal, "°") and "HUM" (whole number, "%") for the range's readings.
- (o) IF a range has no points for a chart, THEN the app shall show "-- sin datos suficientes" in place of that chart.
- (p) The app shall show "rx_msgs `<n>` │ aperturas `<n>`" under the title with the message and gate-opening counts of the selected range (001 FR-4.a).

## 5. Non-functional requirements

- **Look:** matches the *HISTORIAL* artboard, using 001 plan §2 tokens; each chart reads to screen readers as "Gráfico de temperatura" / "Gráfico de humedad", and the table carries the numbers.
- **Size:** the history file stays under 1 MB at a week of one reading every 5 s.
- **Durability:** at most the last minute of history is lost when the app is killed.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| App was closed for 3 hours | 24 h chart has a gap there, joined (FR-2.c); counts exclude that time. |
| First run, no history | Both charts "-- sin datos suficientes"; table "--"; counts 0. |
| History file corrupt | Treated as empty; a new file replaces it on the next save. |
| Range switched while a message arrives | Charts redraw with the new reading included. |
| Clock moved back an hour | Buckets keyed by UTC minute; nothing duplicated. |

## 7. Out of scope

- History kept by the station or a server — unowned (D4).
- Exporting history (CSV, share) — unowned.
- Distance history — unowned (the artboard charts only temperature and humidity).

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and `flutter test` passes;
- after an hour of live data, closing and reopening the app keeps the Historial charts, and the tab matches the *HISTORIAL* artboard side by side at 390×844.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects FR-1.a–e, FR-2.b–h, T01, T03, T05) Does anything other than the app keep history (the station, a server, retained messages)? This spec records history in the app, so it only covers time the app was open and connected.~~ → D4

## 10. Decisions taken

- **D1 — "24 horas" is the default range**, as in the artboard.
- **D2 — Ranges end now and roll.** The artboard's fixed "00:00…24:00" labels would mislabel a rolling day; labels follow the actual slot times instead (FR-2.d).
- **D3 — Gaps are joined, not drawn as breaks.** With an app-recorded history, gaps are normal (the app was closed); breaks would make most charts look broken.
- **D4 — Only the app keeps history.** Owner, 2026-11-18: no station, server or retained history; gaps where the app was closed are expected (D3).
- **D5 — Tech / ASCII history.** 2026-11-19 (001 D5): ranges "1H/24H/7D" with the selected one bracketed, column charts of block characters 36 × 7 resampled from the slot averages (FR-2.k), axis labels in terminal voice (FR-2.l), y axis with a full unit of headroom below (lo = ⌊min − 1⌋, as the artboard draws it, FR-2.m), a MÍN/PROM/MÁX table (FR-2.n) and the counts on one line under the title (FR-2.p). The slot averaging (FR-2.b), gap joining (FR-2.c) and recording (FR-1) are unchanged.
- **D6 — The [RESUMEN] MÍN and MÁX are the lowest and highest minute averages in the range, and PROM is the average of every reading in it.** Owner, 2026-11-20 (proposed in round 1, accepted). FR-2.n says "the range's readings", but history keeps per-minute sums, not single readings (plan §2), so a single reading's extreme inside a minute is not recoverable. Plan §1 took the stats over the plotted slot values, which on 7D would show the min of daily averages; minute averages are the closest the stored data gets to the readings.
- **D7 — Chart columns before the first reading stay blank.** Owner, 2026-11-20 (from T09, found on device in T06): filling the empty slots before the first reading with its value made 5 minutes of data look like a full hour on 1H; now the data covers only its own part of the width. Gaps between readings are still joined (D3, FR-2.c). Slots after the last reading keep repeating its value: owner, 2026-11-20, asked after T09 and chose to keep it.
- **D8 — One known slot draws a chart; only a range with no points shows "-- sin datos suficientes" (FR-2.o).** Owner, 2026-11-20 (T10, found on the owner's phone): 1H and 7D showed the message while 24H drew, because every reading of the last hour sat in one 5-min slot and every reading of the week in today's slot. With D7, one known slot draws from its position to the right edge.

### Taken while building

- **FR-1.e** — on-device check (T06), 2026-11-20, by the build agent: debug build on emulator-5554 with a random topic prefix; a second client published readings every 5 s for 3.5 min plus gate toggles; Home (save on pause), force-stop, relaunch → Historial kept "rx_msgs 121 │ aperturas 2", the [RESUMEN] values and, past the next slot boundary, both 1H charts; device config restored after. Visual pass of the Historial tab next to the Tech artboard (T07): OK by the owner (Alfonsonrx), 2026-11-20, relayed by the coordinator.

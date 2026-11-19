# 005 — History: recording readings and the Historial tab

Status: draft · Depends on: `001-foundation`, `002-mqtt-connection`, `003-live-panel`, `004-gate-control`
Design source: artboard *Historial* of the "ClimaNet App – Mockup" canvas, read 2026-11-18.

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
| Installer | Uses "Mensajes recibidos" to see whether the station published steadily. |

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

- (a) The app shall offer the ranges "Última hora", "24 horas" and "7 días", with "24 horas" selected when the tab first opens.
- (b) The app shall plot for "Última hora" 12 points (each the average of a 5-minute slot), for "24 horas" 24 points (one per hour) and for "7 días" 7 points (one per day), each range ending now.
- (c) The app shall leave out a slot with no readings and join the neighbouring points.
- (d) The app shall label the x axis "-60 min", "-45", "-30", "-15", "Ahora" for "Última hora"; the clock hours `HH:00` at 24, 18, 12 and 6 hours ago then "Ahora" for "24 horas"; and the 7 weekday abbreviations of the 7 days ending today for "7 días".
- (e) The app shall label the y axis with lo = ⌊min − 0.5⌋, hi = ⌈max + 0.5⌉ and their midpoint, the midpoint with one decimal for temperature and none for humidity.
- (f) The app shall show "Mín", "Promedio" and "Máx" of the range's readings, one decimal.
- (g) IF a range has fewer than 2 points for a chart, THEN the app shall show "Sin datos suficientes" in place of that chart's line.
- (h) The app shall show "Mensajes recibidos" and "Aperturas de compuerta" as the counts in the selected range (001 FR-4.a).

## 5. Non-functional requirements

- **Look:** matches the *Historial* artboard, using 001 plan §2 tokens.
- **Size:** the history file stays under 1 MB at a week of one reading every 5 s.
- **Durability:** at most the last minute of history is lost when the app is killed.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| App was closed for 3 hours | 24 h chart has a gap there, joined (FR-2.c); counts exclude that time. |
| First run, no history | Both charts "Sin datos suficientes"; counts 0. |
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
- after an hour of live data, closing and reopening the app keeps the Historial charts, and the tab matches its artboard side by side at 390×844.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects FR-1.a–e, FR-2.b–h, T01, T03, T05) Does anything other than the app keep history (the station, a server, retained messages)? This spec records history in the app, so it only covers time the app was open and connected.~~ → D4

## 10. Decisions taken

- **D1 — "24 horas" is the default range**, as in the artboard.
- **D2 — Ranges end now and roll.** The artboard's fixed "00:00…24:00" labels would mislabel a rolling day; labels follow the actual slot times instead (FR-2.d).
- **D3 — Gaps are joined, not drawn as breaks.** With an app-recorded history, gaps are normal (the app was closed); breaks would make most charts look broken.
- **D4 — Only the app keeps history.** Owner, 2026-11-18: no station, server or retained history; gaps where the app was closed are expected (D3).

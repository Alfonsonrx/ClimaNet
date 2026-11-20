# 009 — Wide layout: tab column and two-column screens

Status: draft · Depends on: `001-foundation` … `006-topic-config` (built), `008-web-version` (FR-3.b names its "ruta" field); `007-original-style` if built (FR-1.g)
No design artboard exists for wide windows (Q4). The boxes, their copy and their look are the *Tech /
ASCII* artboards' unchanged; this spec only places them.

## 1. Context and objective

The app was designed for a phone: one column, a bottom bar. On a wider window it keeps that column
480 px wide in the middle (001 FR-3.a), which is right on a phone and on a narrow Windows window but
leaves most of a laptop screen empty once the app runs in a browser (008). On a wide window the
operator wants the readings, the gate and the log in view without scrolling, and a mouse and keyboard
that behave as on any desktop program.

This spec adds one wide arrangement. It changes no rule, copy or box; on narrow windows (every phone)
nothing changes at all.

**Objective:** on a window at least 900 px wide, the tabs sit in a column on the left and each screen
lays its boxes out in two columns; a mouse shows a pointing hand over what can be clicked, and Enter
connects from the broker fields.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Watches readings, gate and log side by side on a computer screen. |
| Installer | Types broker settings with a keyboard; keeps the terminal log in view while connecting. |

## 3. User stories

- As an operator on a laptop, I want the temperature, the gate and the received messages in one view, so that I don't scroll to see whether the station is alive.
- As an installer, I want the terminal log beside the settings, so that I see each connection attempt while I type.
- As a mouse user, I want a pointing hand over buttons, so that I know what is clickable.
- As a keyboard user, I want Enter to connect, so that I don't reach for the mouse after typing the broker.

## 4. Functional requirements

### FR-1 — Wide shell

Below 900 px the phone layout stays exactly as it is (001 FR-3.a). From 900 px up, a column of tabs
on the left costs less height than a bottom bar and leaves two screen columns of at least 336 px, the
narrowest that fits a 36-column history chart (plan D1).

- (a) WHERE the window is at least 900 px wide, the app shall show the four tabs as a column on the left, under the top bar, instead of the bottom bar.
- (b) WHERE the window is at least 900 px wide, the app shall show the top bar across the full window width.
- (c) WHERE the window is at least 900 px wide, the app shall keep each screen's content at most 960 px wide, centred in the space right of the tab column.
- (d) WHERE the window is less than 900 px wide, the app shall keep 001 FR-3.a's layout: content 480 px wide and centred, the bottom bar at the bottom.
- (e) WHEN the window is resized across 900 px, the app shall keep the selected tab, the selections and the field contents of every screen (001 FR-2.d).
- (f) WHERE the window is at least 900 px wide, the app shall show each tab in the column as its glyph and label on one row, the current tab highlighted in green with a 2 px green bar on its left edge.
- (g) WHERE the style is Original (007), the app shall keep 001 FR-3.a's layout at every width. (Q3)

### FR-2 — Two-column screens

Each screen keeps its boxes and their order: on a narrow window it shows the left column's boxes, then
the right column's, which is today's order. The title and the controls that apply to the whole screen
span both columns.

- (a) WHERE the window is at least 900 px wide, the app shall show the Panel with the title and the "rx … · msg #…" line across, [01] TEMPERATURA and the [02] HUMEDAD / [03] DISTANCIA pair in the left column, and [04] COMPUERTA and [05] RX_LOG in the right column.
- (b) WHERE the window is at least 900 px wide, the app shall show Historial with the title, the counts line and the range choice across, [TEMP] in the left column, [HUM] in the right column, and [RESUMEN] across under both.
- (c) WHERE the window is at least 900 px wide, the app shall show Compuerta with the title across, [SERVO] estado and [MODO] in the left column, and [UMBRAL] and [EVENTOS] in the right column.
- (d) WHERE the window is at least 900 px wide, the app shall show Conexión with the title across, [ESTADO] and [CONFIG] in the left column, and [TERMINAL] in the right column.
- (e) WHERE the window is at least 900 px wide, the app shall show the topic editor (006) as a single column at most 480 px wide, centred.
- (f) WHERE the window is less than 900 px wide, the app shall show every screen as one column with today's box order.

### FR-3 — Mouse and keyboard

These hold at every width and on every platform: a Windows mouse and a browser mouse behave the same.

- (a) WHEN a mouse pointer is over a tappable element, the app shall show the pointing-hand cursor.
- (b) WHILE disconnected, WHEN the user presses Enter in the "broker", "puerto", "ruta" or "client_id" field, the app shall connect as "[ CONECTAR ]" does, with the same checks (002 FR-1.b–d, 008 FR-2.f–g).
- (c) WHILE connected, WHEN the user presses Enter in one of those fields, the app shall leave the connection as it is (002 FR-1.g).

## 5. Non-functional requirements

- **Look:** the tab column and the column gaps use 001 plan §2 tokens; no new colour, font or box.
- **Accessibility:** the tab column keeps the bottom bar's semantics (a selected tab per label) and the 44×44 touch area (001 FR-3.c).
- **Language:** no new copy.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Window exactly 900 px | Wide layout (FR-1.a). 899 px: phone layout (FR-1.d). |
| Window 2560 px wide | Content 960 px centred right of the tab column (FR-1.c); the rest is background. |
| Resized across 900 while typing a broker | Field keeps its text and the focus may move; the tab stays (FR-1.e). |
| Resized across 900 while the topic editor is open | Editor stays open with its edits (FR-2.e, FR-1.e). |
| Phone in landscape (under 900 px wide) | Phone layout. |
| Tablet in landscape (900 px or more) | Wide layout; taps work as on a phone. |
| Left column taller than the right one | Each column as tall as its boxes; the screen scrolls as one (001 FR-3.b). |
| Panel box links to Compuerta | Same as today: the tab column highlights COMPUERTA (001 FR-2.c). |
| Enter with an invalid port | "Puerto inválido", no connection (FR-3.b, 002 FR-1.c). |
| Original style on a wide window | 480 px column and its own bottom bar (FR-1.g, Q3). |

## 7. Out of scope

- A dashboard showing all four screens at once — Q1 option C; unowned unless chosen.
- More terminal lines on a wide Conexión — tasks §C (T09).
- Keyboard shortcuts between tabs — unowned.
- The Original style's wide layout — unowned (Q3).
- A wide artboard on the mockup canvas — Q4.

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and `flutter test` passes;
- in a browser at 1280×800 and 1920×1080, on Windows with the window dragged across 900 px, and in a browser at 390 px wide, the screens match FR-1 and FR-2, and the owner has approved the screenshots.

## 9. Open questions

- [NEED CLARIFICATION] Q1 (affects FR-1, FR-2, T01–T06) **Which wide layout?** (A) keep the 480 px phone column everywhere: nothing to build, this spec is dropped; (B) tab column and two-column screens, this spec as written (recommended: the most screen used for the least change, every box and rule unchanged); (C) one dashboard page with all four screens at once from about 1400 px: the most at a glance, but the tabs, the links between screens and the top bar's path stop meaning anything, and the terminal and the gate controls crowd each other.
- [NEED CLARIFICATION] Q2 (affects FR-1.a–f, T01) **Windows too?** Recommended yes: the rule is about window width, and a maximised Windows window has the same empty space as a browser. The alternative applies FR-1 and FR-2 only in a browser.
- [NEED CLARIFICATION] Q3 (affects FR-1.g, T01) **Original style on wide windows?** Recommended: keep the 480 px column (FR-1.g as written); a two-column Original look is a second design with no artboard. The alternative drops FR-1.g and builds the Original screens' columns too (about four more tasks).
- [NEED CLARIFICATION] Q4 (affects T08) **Design first?** Recommended: build from this spec and approve screenshots in T08. The alternative adds wide artboards to the "ClimaNet App – Mockup" canvas before T01.

## 10. Decisions taken

- **D1 — One breakpoint, 900 px of window width.** At 900 px the tab column takes 180 px; the remaining 720 px less 16 px padding on each side and a 16 px gap leave two columns of 336 px, just over the ~324 px a 36-column history chart with its axis needs (005 FR-2.k). At the 960 px cap each column is 464 px, about the phone column's content width.
- **D2 — Box order never changes; only placement.** Narrow is left column then right column, which equals today's order on every screen, so a phone sees no difference and no box needs new copy.
- **D3 — The topic editor stays a centred single column.** It is one form read top to bottom (006 D6); splitting it would put the [DIFF] away from the fields it describes.
- **D4 — Mouse and keyboard rules apply on every platform.** Windows has had a mouse since 001; the same code serves both, so a platform split would be extra code for a worse Windows app.

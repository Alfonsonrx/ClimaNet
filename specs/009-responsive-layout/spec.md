# 009 — Responsive layout: size classes for every window

Status: draft · Depends on: `001-foundation` … `007-original-style` (built), `008-web-version` (008 FR-1.d requires this spec; FR-5.b named its "ruta" field, which 008 D12 removed on 2026-11-20)
No design artboard for wider windows (owner, 2026-11-20: build first, then approve screenshots, D7). The
boxes, their copy and their look are the *Tech / ASCII* artboards' unchanged; this spec only places and
sizes them.

## 1. Context and objective

The app was designed for a phone: one column, a bottom bar. On any wider window it keeps that column
480 px wide in the middle (001 FR-3.a). The owner tried a Linux desktop build and it looked exactly like
that: the Android layout pinned in the window, everything else empty. With the web version (008) the
app runs in windows of every size, and the owner asked for real responsiveness, not one wide switch.

This spec replaces 001 FR-3.a in the Tech style with three size classes chosen from the window's width
alone, on every target: a phone, a tablet, a browser, Windows, and any desktop build that comes later
(Linux, macOS). Widths are fluid inside each class with a maximum content width so lines stay readable;
the tab bar moves to the side when the window is wide enough; screens split into two columns when two
columns fit; history charts grow with their box. Resizing a window re-lays everything out live. No rule,
copy or box of 001–008 changes; a phone in portrait looks as it does today, only without the 480 px
limit.

**Objective:** at any window width, on any target, the Tech style uses the window: one fluid column with
a bottom bar on a phone, a side tab rail with one column on a medium window, a side rail with two
columns on a wide window; a mouse shows a pointing hand over what can be clicked, and Enter connects.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Reads readings, gate and log on a phone, a tablet or a desktop window, resized at will. |
| Installer | Types broker settings with a keyboard; keeps the terminal log in view while connecting. |

## 3. User stories

- As an operator on a laptop, I want the temperature, the gate and the received messages in one view, so that I don't scroll to see whether the station is alive.
- As an operator, I want the layout to follow my window as I resize it, so that half a screen and full screen both look right.
- As an installer, I want the terminal log beside the settings on a wide window, so that I see each connection attempt while I type.
- As an operator with large system text, I want nothing cut off, so that I can read the app at my text size.
- As a mouse or keyboard user, I want a pointing hand over buttons and Enter to connect, so that the app behaves like a desktop program.

## 4. Functional requirements

### FR-1 — Size classes, on every target

Three classes by window width: **compact** below 600 px, **medium** from 600 to 899 px, **expanded**
from 900 px (D1 gives the reasons for each value). The class depends on the width only, never on the
platform, so a browser, a Windows window and a future Linux build of the same width look the same, and
a tablet or a phone in landscape gets the layout its width deserves.

- (a) The app shall pick the size class from the window's width: compact below 600 px, medium from 600 px to 899 px, expanded from 900 px.
- (b) The app shall lay out a window of a given width the same way on every target platform (Android, iOS, Windows, Linux, macOS and a browser).
- (c) WHEN the window is resized, the app shall lay out every visible screen for the new width without a restart.
- (d) WHEN the window is resized across a size-class boundary, the app shall keep the selected tab, the selections, the field contents, and an open topic editor with its edits (001 FR-2.d).

### FR-2 — Shell per size class

- (a) WHERE the size class is compact, the app shall show the bottom bar (001 FR-2.e) and let each screen's content fill the window width less 16 px on each side.
- (b) WHERE the size class is medium or expanded, the app shall show the four tabs as a rail on the left, under the top bar, instead of the bottom bar.
- (c) WHERE the size class is medium or expanded, the app shall show each rail tab as its glyph over its label, the current one highlighted in green with a 2 px green bar on its left edge.
- (d) WHERE the size class is medium, the app shall keep each screen's content at most 720 px wide, centred in the space right of the rail.
- (e) WHERE the size class is expanded, the app shall keep each screen's content at most 1200 px wide, centred in the space right of the rail.
- (f) The app shall show the top bar across the full window width.
- (g) The app shall scroll a screen from anywhere in the space right of the rail (or above the bottom bar), also outside the content's width.
- (h) WHERE the style is Original (007), the app shall keep 001 FR-3.a's layout at every width: content 480 px wide and centred, with the Original bottom bar.

### FR-3 — Screens per size class

Each screen keeps its boxes and their order. In two columns, the left column's boxes then the right
column's equal today's order, so the single column and the two columns read the same.

- (a) WHERE the size class is compact or medium, the app shall show every screen as one column with today's box order.
- (b) WHERE the size class is expanded, the app shall show the Panel with the title and the "rx … · msg #…" line across, [01] TEMPERATURA and the [02] HUMEDAD / [03] DISTANCIA pair in the left column, and [04] COMPUERTA, [05] RX_LOG and [06] ESTILO in the right column.
- (c) WHERE the size class is expanded, the app shall show Historial with the title, the counts line and the range choice across, [TEMP] in the left column, [HUM] in the right column, and [RESUMEN] across under both.
- (d) WHERE the size class is expanded, the app shall show Compuerta with the title across, [SERVO] estado and [MODO] in the left column, and [UMBRAL] and [EVENTOS] in the right column.
- (e) WHERE the size class is expanded, the app shall show Conexión with the title across, [ESTADO] and [CONFIG] in the left column, and [TERMINAL] in the right column.
- (f) The app shall show the topic editor (006) as one column, at most 720 px wide and centred when the size class is medium or expanded.

### FR-4 — Text, charts and panels at each size

Body text keeps one size everywhere: a bigger window shows more, not bigger words. Only the drawings
whose detail grows with width scale: the history charts and the Panel's temperature sparkline.

- (a) WHERE the size class is compact, the app shall draw the history charts and the Panel's sparkline at their 005/003 sizes, shrinking them only to fit their box.
- (b) WHERE the size class is medium or expanded, the app shall draw the history charts and the Panel's sparkline at the largest size that fits their box's width, at most 1.5 times their compact size.
- (c) The app shall draw every other text at the same size in every size class.
- (d) WHERE the size class is expanded, the app shall show the newest 20 lines under [TERMINAL] instead of 002 FR-5.i's 10.
- (e) WHILE the platform's text size is set to 130 %, the app shall show every Tech screen at 390, 768, 1280 and 1920 px wide without any box overflowing.

### FR-5 — Mouse and keyboard

These hold at every size and on every target: a Windows mouse and a browser mouse behave the same.

- (a) WHEN a mouse pointer is over a tappable element, the app shall show the pointing-hand cursor.
- (b) WHILE disconnected, WHEN the user presses Enter in the "broker", "puerto" ~~, "ruta"~~ or "client_id" field, the app shall connect as "[ CONECTAR ]" does, with the same checks (002 FR-1.b–d~~, 008 FR-2.f–g~~; the ruta field and its checks removed by 008 D12).
- (c) WHILE connected, WHEN the user presses Enter in one of those fields, the app shall leave the connection as it is (002 FR-1.g).

## 5. Non-functional requirements

- **Look:** the rail and the column gaps use 001 plan §2 tokens; no new colour, font or box.
- **Accessibility:** the rail keeps the bottom bar's semantics (a selected tab per label) and the 44×44 touch area (001 FR-3.c); browser zoom changes the window's width in logical pixels, so zooming in moves the app to a smaller size class instead of breaking it.
- **Testing:** widget tests pump the whole app at 390×844, 768×1024, 1280×800 and 1920×1080 and at the boundaries 599/600 and 899/900, and assert the shell and the box placement for each class (plan §5).
- **Language:** no new copy.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Window exactly 600 px / 599 px | Medium (rail) / compact (bottom bar). |
| Window exactly 900 px / 899 px | Expanded (two columns) / medium (one column). |
| Window 2560 px wide | Content 1200 px centred right of the rail (FR-2.e); the rest is background. |
| Phone in portrait (360–430 px) | Compact: today's look, content full width (FR-2.a). |
| Phone in landscape (about 844 px) | Medium: the rail saves the bottom bar's height on a short screen. |
| Tablet portrait (768 px) / landscape (1024 px) | Medium / expanded; taps work as on a phone. |
| Browser zoomed to 200 % on a 1280 px window | 640 logical px: medium. |
| Resized across a boundary while typing a broker | Field keeps its text; the focus may move; the tab stays (FR-1.d). |
| Resized while the topic editor is open | Editor stays open with its edits (FR-1.d, FR-3.f). |
| Left column taller than the right one | Each column as tall as its boxes; the screen scrolls as one (001 FR-3.b). |
| Panel box links to Compuerta | Same as today: the rail highlights COMPUERTA (001 FR-2.c). |
| Enter with an invalid port | "Puerto inválido", no connection (FR-5.b, 002 FR-1.c). |
| Original style on any window | 480 px column and its own bottom bar (FR-2.h). |
| Mouse wheel over the empty side of a wide screen | The screen scrolls (FR-2.g). |

## 7. Out of scope

- A dashboard showing all four screens at once — unowned (the owner chose the tab rail and two columns, D2).
- A Linux or macOS build folder — unowned (tasks §C T12); the layout already applies to them (FR-1.b).
- Keyboard shortcuts between tabs — unowned.
- The Original style's wider layouts — unowned (D5).
- Wider artboards on the mockup canvas — not made (D7).

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and `flutter test` passes, including the size sweep of §5 Testing;
- in a browser resized live from 390 to 1920 px, and on Windows with the window dragged across 600 and 900 px, the screens follow FR-1 to FR-4, and the owner has approved the screenshots at 390, 768, 1280 and 1920 px.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects FR-1, FR-2, T01–T06) Which wide layout: keep the phone column, tab column and two-column screens, or one dashboard page.~~ → D2
- ~~[NEED CLARIFICATION] Q2 (affects FR-1.a–f, T01) Windows too, or only in a browser.~~ → D3
- ~~[NEED CLARIFICATION] Q3 (affects FR-1.g, T01) Original style on wide windows.~~ → D5
- ~~[NEED CLARIFICATION] Q4 (affects T08) Wide artboards before building, or build then approve screenshots.~~ → D7

## 10. Decisions taken

- **D1 — Compact < 600, medium 600–899, expanded ≥ 900.** 600 is Material 3's compact/medium boundary: phones in portrait are all narrower, and at 600 px an 88 px rail plus 16 px gutters leaves 480 px of content, the phone design's own column, so a medium window never gives a screen less room than it was drawn for. 900 is where two columns fit: (900 − 88 − 2 × 16 − 16) / 2 = 382 px each, above the ~324 px a 36-column history chart with its axis needs (005 FR-2.k), with room for each box's padding; Material's 840 would leave 352 px, too tight for the Panel's [02]/[03] pair inside a column. The maximum widths keep lines readable: 720 px is about 90 characters of the 12–13 px monospaced body text in one column; 1200 px gives two columns of 576 px, where a chart at its 1.5× cap still fits. No class above expanded: past 1200 px a third column would split boxes that belong together, so the content stays centred.
- **D2 — A tab rail plus two-column screens (layout B).** Owner, 2026-11-20 (Q1). Every box and rule stays as it is; the most screen used for the least change.
- **D3 — Every non-phone target, not only the browser.** Owner, 2026-11-20 (Q2, recommended), sharpened by the Linux build that showed the phone column: the rule is about width (FR-1.b), so Windows, a browser and any future desktop build share it.
- **D4 — One rail for medium and expanded.** A wider expanded column with labels beside the glyphs would be a second variant of the same control for 90 px of width; the glyph-over-label rail is the bottom bar's item turned on its side.
- **D5 — The Original style keeps the 480 px column.** Owner, 2026-11-20 (Q3, recommended). Its cards and painted charts have no wider design; FR-2.h keeps 001 FR-3.a for it at every width.
- **D6 — Only charts scale; body text never does.** A bigger font on a bigger window fills space without showing more; the charts are drawings whose resolution grows with width. The 1.5× cap stops a chart becoming a poster on a 1920 px screen. The platform text size (FR-4.e) is the user's choice and is honoured at every class.
- **D7 — No wider artboards: build, then the owner approves screenshots.** Owner, 2026-11-20 (Q4, recommended). T11 is that approval.
- **D8 — Mouse and keyboard rules apply on every target.** Windows has had a mouse since 001; the same code serves both, so a platform split would be extra code for a worse desktop app.
- **D9 — Rewritten 2026-11-20 before any build.** The first draft (`009-wide-layout`, one 900 px switch) was reworked on the owner's answers into size classes; no bullet had been cited by a test or built, so the FR ids were laid out afresh.

### Taken while building

- **FR-1.b, FR-1.c, FR-2.b, FR-2.e, FR-3.b, FR-3.c, FR-3.d, FR-3.e, FR-4.b** — browser visual pass (T11), 2026-11-20, by the build agent: the release build (`--no-web-resources-cdn`) served on `127.0.0.1`, driven in headless Brave 157 (Chromium) over the DevTools protocol (not Firefox: no driver here, as in 008 T09), a week of history seeded in the page's storage and live readings from a TCP client on `broker.emqx.io` under a random prefix (`cn-t11-…/`). Each Tech screen at 390×844, 768×1024, 1280×800 and 1920×1080: the bottom bar at 390, the rail at 768, 1280 and 1920 (FR-2.b); content capped and centred right of the rail, 1200 px at 1920 (FR-2.e); Panel, Historial, Compuerta and Conexión in two columns at 1280 and 1920 as FR-3.b–e place them, one column at 390 and 768. The history chart, measured on its semantics node, is 302 px wide at 390 and 454 px (1.50×) at 768, 1280 and 1920 (FR-4.b, the cap with the real font; widget tests check the rule under the test font). Live resize in one page with no reload, on Conexión, 390 → 599 → 600 → 768 → 899 → 900 → 1280 → 1920 and back to 390: bottom bar below 600 and rail from 600, two columns from 900 and one below, the tab stayed on Conexión throughout (FR-1.c; FR-1.d's state is the widget sweep, T08). FR-1.b live: a browser only; the same widths on every `TargetPlatform` are the widget test, and the Windows drag across 600 and 900 px is the owner's (no Windows host here). Screenshots: `.shots/t11-<width>-<screen>.png`, `.shots/t11-1920-topicos.png` and `.shots/t11-resize-1920.png` in the build worktree (not in git), for the owner's OK.
- **FR-1.b, FR-1.c, FR-2.b, FR-2.e, FR-3.b–e, FR-4.b: the owner's OK** — owner, 2026-11-20 (through the coordinator): the T11 screenshots approved; the Windows drag across 600 and 900 px skipped, the browser check being enough. FR-1.b's other targets rest on the widget test that pumps every `TargetPlatform`.
- **001 FR-3.a's test runs on the Original style** — owner, 2026-11-20 (T03): its assertions (480 px wide, centred at 600 on a 1200 px window) stay; it pumps the Original style, which keeps 001 FR-3.a at every width (FR-2.h), since this spec replaces FR-3.a for Tech.


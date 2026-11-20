# 001 — Foundation: app shell, look and shared formats

Status: draft · Supersedes: the Flutter counter demo · Depends on: none
Design source: page *Tech / ASCII* of the "ClimaNet App – Mockup" canvas (artboards *PANEL_EN_VIVO*,
*HISTORIAL*, *COMPUERTA*, *MQTT_CONN*), read 2026-11-19 (D5). The page *Original* (read 2026-11-18) is
the reference for a later switchable style (D6). Followed by `002-mqtt-connection`, `003-live-panel`,
`004-gate-control`, `005-history`, which fill the four tabs this spec creates.

## 1. Context and objective

ClimaNet is a small weather-and-gate station: an ESP board publishes temperature, humidity and the
distance read by an ultrasonic sensor to an MQTT broker, and drives a servo "compuerta" (a barrier
arm). The app is the station's only human interface. This spec builds what every screen shares:
the app's name, its look (a dark terminal style: one monospaced font, outlined boxes, charts drawn
with text characters), the four-tab bottom bar, and the way numbers and times are written. Building it first lets the four feature specs be built in
parallel on top of it.

The whole UI is in Spanish (Chile), because the station's users are Spanish speakers, written in a
terminal voice (uppercase titles, `//` comments, `[ CONECTAR ]` buttons; D7). Every quoted on-screen
string below is literal copy.

**Objective:** the app opens as "ClimaNet" on Android and Windows, shows four empty tabs in the
terminal look, and offers the shared controls and formats the feature specs reuse.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Moves between the four tabs; reads every number in the shared formats. |
| Installer | Launches the app on Android or Windows. |

## 3. User stories

- As an operator, I want a bottom bar with the four areas, so that I reach any of them in one tap.
- As an operator, I want a screen to stay as I left it when I come back, so that I don't redo a choice.
- As an operator, I want numbers written the way I write them (1.204; 21:33), so that I read them without thinking.

## 4. Functional requirements

### FR-1 — App identity

The demo's "Flutter Demo" title and `climanet` label are placeholders that users would see.

- (a) The app shall show "ClimaNet" as its title in the window title bar and the task switcher.
- (b) The app shall show "ClimaNet" as its Android launcher label.
- ~~(c) The app shall render text in Inter, Space Grotesk and JetBrains Mono from font files shipped inside the app.~~ Replaced by FR-1.d (D5).
- (d) The app shall render all text, including the box-drawing and block characters the charts use, in JetBrains Mono from font files shipped inside the app.

### FR-2 — Navigation

- ~~(a) The app shall show a bottom bar with "Panel", "Historial", "Compuerta" and "Conexión", the current one highlighted.~~ Replaced by FR-2.e (D7).
- (b) WHEN the app starts, the app shall show the Panel.
- (c) WHEN a link on one screen points to another tab, the app shall show that tab and highlight it in the bottom bar.
- (d) WHEN the user returns to a tab, the app shall show it with the selections, scroll position and field contents it had when left.
- (e) The app shall show a bottom bar with "PANEL", "HISTORIAL", "COMPUERTA" and "CONEXIÓN", the current one highlighted.

### FR-3 — Layout

The design is phone-only; Windows windows can be any size.

- (a) WHERE the window is wider than 480 px, the app shall keep the content 480 px wide and centred.
- (b) IF a screen's content is taller than the space above the bottom bar, THEN the app shall let that content scroll.
- (c) The app shall give every tappable element a touch area of at least 44×44 px.

### FR-4 — Shared formats

Every feature spec writes numbers and times the same way.

- (a) The app shall write whole numbers of 1000 or more with "." as thousands separator ("1.204", "120.960").
- (b) The app shall write clock times in 24-hour form, zero-padded, as `HH:MM` or `HH:MM:SS`.
- (c) The app shall write decimal readings with one decimal and "." as decimal separator ("24.6").
- ~~(d) The app shall write a value that has not arrived yet as "—".~~ Replaced by FR-4.g (D7).
- ~~(e) The app shall abbreviate weekdays as "Lun", "Mar", "Mié", "Jue", "Vie", "Sáb", "Dom".~~ Replaced by FR-4.f (D7).
- (f) The app shall abbreviate weekdays as "lu", "ma", "mi", "ju", "vi", "sa", "do".
- (g) The app shall write a value that has not arrived yet as "--", and a clock time that has not happened yet as "--:--:--".

### FR-5 — Segmented control

The same control picks gate mode (004) and history range (005).

- (a) WHEN the user taps an unselected option of a segmented control, the app shall select that option.
- (b) WHILE a segmented control is disabled, the app shall ignore taps on it.
- (c) The app shall expose each option to screen readers as a button with its selected state.

### FR-6 — Blinking cursor

The terminal look blinks a cursor after each screen title and the connection dot (002 FR-6); blinking
is decoration, so it yields to the platform's reduce-motion setting.

- (a) The app shall show a "_" cursor after each screen title, visible and hidden in turn every 0.5 s.
- (b) WHILE the platform asks for reduced motion, the app shall show every blinking element steadily visible.

## 5. Non-functional requirements

- **Look:** colours, type, borders and spacing match the *Tech / ASCII* artboards; the token table lives in plan §2 and every later spec uses it.
- **Platforms:** Android and Windows.
- **Offline fonts:** fonts render with no network access.
- **Accessibility:** text meets 4.5:1 contrast (the design's colours already do); icon-only controls carry a screen-reader label; text-drawn charts and art carry a screen-reader label or are hidden from it.
- **Language:** all UI copy in Spanish (Chile), terminal voice (D7).

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Windows window 1600 px wide | Content 480 px, centred; bottom bar spans the content width (FR-3.a). |
| Window shorter than 844 px | Screen content scrolls; bottom bar stays (FR-3.b). |
| Number 999 | "999" — no separator (FR-4.a). |
| Time 09:05:03 | "09:05:03" (FR-4.b). |
| Reduce motion on | Title cursors and the connection dot stay visible, no blinking (FR-6.b). |

## 7. Out of scope

- Each tab's content — `002-mqtt-connection` (Conexión), `003-live-panel` (Panel), `004-gate-control` (Compuerta and the Panel gate card), `005-history` (Historial).
- The *Original* (light) style and a switch between styles — `007-original-style` (D6).
- Other languages, tablet layouts — unowned.
- iOS, macOS, Linux, web builds — unowned (no platform folders exist).

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test;
- `flutter analyze` is clean and `flutter test` passes;
- `flutter run -d windows` (or an Android emulator) opens "ClimaNet" showing the Panel tab and a working bottom bar in the *Tech / ASCII* colours and font.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects: none) The profile's spec language is still "English (confirm)". Keep specs in English with Spanish UI copy?~~ → D4

## 10. Decisions taken

- **D1 — One spec per feature, this one first.** The original single spec was split so that each open question blocks only its own feature (owner, 2026-11-18).
- **D2 — Spanish copy written inline, no translation setup.** One language; a translation layer would be scaffolding for a need nobody has.
- **D3 — Content capped at 480 px.** The design is drawn at 390 px; stretching cards across a desktop window would break every proportion.
- **D4 — Specs in English, UI copy in Spanish (Chile).** Owner, 2026-11-18; the profile now says so.
- **D5 — The app is built in the *Tech / ASCII* style.** Owner, 2026-11-19, after the canvas gained that page. Specs 001–005 were revised to it before 003–005 were built, so only 001's look and 002's Conexión screen are rebuilt. The original-style code is kept at the git tag `original-style`.
- **D6 — The *Original* style becomes a switchable option later, not now.** Owner, 2026-11-19. Building both now would double every screen for a choice nobody has asked to make yet. To keep the later switch cheap, every label and derived value (thresholds, min/max/Δ, cell counts) lives outside the widgets with its own tests, and all colours and fonts come from the one token set in plan §2. Specified as `007-original-style`.
- **D7 — Spanish copy in terminal voice.** Owner, 2026-11-19, choosing between the mockup's English terminal words, Spanish terminal words and the plain Spanish copy: "● CONECTADO", "[ CONECTAR ]", "lat · rx · desde", "--" for a missing value. Where the mockup's copy is English it is translated; where it is already Spanish it is kept.

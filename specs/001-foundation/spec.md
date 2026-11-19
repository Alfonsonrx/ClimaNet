# 001 — Foundation: app shell, look and shared formats

Status: draft · Supersedes: the Flutter counter demo · Depends on: none
Design source: the "ClimaNet App – Mockup" canvas (artboards *Panel en vivo*, *Historial*, *Compuerta*,
*Conexión MQTT*), read 2026-11-18. Followed by `002-mqtt-connection`, `003-live-panel`,
`004-gate-control`, `005-history`, which fill the four tabs this spec creates.

## 1. Context and objective

ClimaNet is a small weather-and-gate station: an ESP board publishes temperature, humidity and the
distance read by an ultrasonic sensor to an MQTT broker, and drives a servo "compuerta" (a barrier
arm). The app is the station's only human interface. This spec builds what every screen shares:
the app's name, its look (colours, fonts, cards, segmented controls), the four-tab bottom bar, and
the way numbers and times are written. Building it first lets the four feature specs be built in
parallel on top of it.

The whole UI is in Spanish (Chile), because the station's users are Spanish speakers. Every quoted
on-screen string below is literal copy.

**Objective:** the app opens as "ClimaNet" on Android and Windows, shows four empty tabs in the
design's look, and offers the shared controls and formats the feature specs reuse.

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
- (c) The app shall render text in Inter, Space Grotesk and JetBrains Mono from font files shipped inside the app.

### FR-2 — Navigation

- (a) The app shall show a bottom bar with "Panel", "Historial", "Compuerta" and "Conexión", the current one highlighted.
- (b) WHEN the app starts, the app shall show the Panel.
- (c) WHEN a link on one screen points to another tab, the app shall show that tab and highlight it in the bottom bar.
- (d) WHEN the user returns to a tab, the app shall show it with the selections, scroll position and field contents it had when left.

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
- (d) The app shall write a value that has not arrived yet as "—".
- (e) The app shall abbreviate weekdays as "Lun", "Mar", "Mié", "Jue", "Vie", "Sáb", "Dom".

### FR-5 — Segmented control

The same control picks gate mode (004) and history range (005).

- (a) WHEN the user taps an unselected option of a segmented control, the app shall select that option.
- (b) WHILE a segmented control is disabled, the app shall ignore taps on it.
- (c) The app shall expose each option to screen readers as a button with its selected state.

## 5. Non-functional requirements

- **Look:** colours, type, radii and spacing match the artboards; the token table lives in plan §2 and every later spec uses it.
- **Platforms:** Android and Windows.
- **Offline fonts:** fonts render with no network access.
- **Accessibility:** text meets 4.5:1 contrast (the design's colours already do); icon-only controls carry a screen-reader label.
- **Language:** all UI copy in Spanish (Chile).

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Windows window 1600 px wide | Content 480 px, centred; bottom bar spans the content width (FR-3.a). |
| Window shorter than 844 px | Screen content scrolls; bottom bar stays (FR-3.b). |
| Number 999 | "999" — no separator (FR-4.a). |
| Time 09:05:03 | "09:05:03" (FR-4.b). |

## 7. Out of scope

- Each tab's content — `002-mqtt-connection` (Conexión), `003-live-panel` (Panel), `004-gate-control` (Compuerta and the Panel gate card), `005-history` (Historial).
- Dark theme, other languages, tablet layouts — unowned.
- iOS, macOS, Linux, web builds — unowned (no platform folders exist).

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test;
- `flutter analyze` is clean and `flutter test` passes;
- `flutter run -d windows` opens a "ClimaNet" window showing the Panel tab and a working bottom bar in the design's colours and fonts.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects: none) The profile's spec language is still "English (confirm)". Keep specs in English with Spanish UI copy?~~ → D4

## 10. Decisions taken

- **D1 — One spec per feature, this one first.** The original single spec was split so that each open question blocks only its own feature (owner, 2026-11-18).
- **D2 — Spanish copy written inline, no translation setup.** One language; a translation layer would be scaffolding for a need nobody has.
- **D3 — Content capped at 480 px.** The design is drawn at 390 px; stretching cards across a desktop window would break every proportion.
- **D4 — Specs in English, UI copy in Spanish (Chile).** Owner, 2026-11-18; the profile now says so.

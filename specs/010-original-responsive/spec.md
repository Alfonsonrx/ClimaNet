# 010 — Responsive Original style: size classes for the light look

Status: built · Supersedes: 009 FR-2.h and 009 D5 (D1 here); 001 FR-3.a and 001 D3, which only the Original style still kept · Depends on: `001-foundation` … `009-responsive-layout` (built), with 008 D12 (Conexión without "Transporte" and "Ruta", merged at `387e9cb`; D2)
No design artboard for wider windows (owner, 2026-11-20: build, then approve screenshots, as 009 D7; D11).
The cards, their copy and their look are the *Original* artboards' unchanged (007); this spec only places
and sizes them.

## 1. Context and objective

009 made the Tech style follow the window: three size classes by width, a side tab rail from 600 px,
two columns from 900 px, charts that grow with their box. The Original style (007) was left out on
purpose: it had no wider design, so it kept the phone column 480 px wide in the middle of any window
(009 FR-2.h, D5). On a laptop or a browser the Original look is now the only one that shows the
Android layout pinned in an empty window, and the owner wants it responsive too.

This spec gives the Original style 009's size classes, breakpoints and live re-layout, so both looks
answer to the same widths: one fluid column with the bottom bar on a phone, a rail with one column on
a medium window, a rail with two columns on a wide window. It decides the Original's own rail, how each
of its five screens splits, how far its painted charts grow, and brings 009's mouse and Enter rules to
its controls. No rule, copy or card of 001–009 changes; a phone in portrait looks as it does today.

**Objective:** at any window width, on any target, the Original style uses the window the way the Tech
style does since 009, in its own look.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Reads readings, gate and history in the light look on a phone, a tablet or a desktop window, resized at will. |
| Installer | Types broker settings and edits topics in the light look with a keyboard and mouse. |

## 3. User stories

- As an operator who prefers the light look, I want it to fill my laptop window, so that I don't read a phone strip in the middle of the screen.
- As an operator, I want the temperature card and the gate card side by side on a wide window, so that I see both without scrolling.
- As an operator, I want switching looks on a wide window to keep the same layout idea, so that both looks feel like the same app.
- As an installer, I want Enter to connect and a pointing hand over buttons in the light look too, so that it behaves like a desktop program.

## 4. Functional requirements

### FR-1 — Size classes in the Original style

The classes are 009's (compact < 600, medium 600–899, expanded ≥ 900, by width only, 009 FR-1.a–b
and D1); one rule for both looks, so a window never changes layout just because the look changed.

- (a) WHILE the style is Original, the app shall lay out each window by 009 FR-1.a's size class of its width: compact below 600 px, medium from 600 px to 899 px, expanded from 900 px.
- (b) WHILE the style is Original, the app shall lay out a window of a given width the same way on every target platform (Android, iOS, Windows, Linux, macOS and a browser).
- (c) WHILE the style is Original, WHEN the window is resized, the app shall lay out every visible screen for the new width without a restart.
- (d) WHILE the style is Original, WHEN the window is resized across a size-class boundary, the app shall keep the selected tab, the Historial range, the Conexión field contents, and an open topic editor with its edits.
- (e) WHEN the user switches style on a medium or expanded window, the app shall show the new style's layout for that width with the same tab selected (007 FR-1.d).

### FR-2 — Original shell per size class

- (a) WHERE the size class is compact, WHILE the style is Original, the app shall show the Original bottom bar (007 FR-2.a) and let each screen's content fill the window width less 20 px on each side.
- (b) WHERE the size class is medium or expanded, WHILE the style is Original, the app shall show the four tabs as a rail on the left, the full height of the window, instead of the bottom bar (D7).
- (c) WHERE the size class is medium or expanded, WHILE the style is Original, the app shall show each rail tab with the bottom bar's icon over its label, the current one with the bottom bar's highlight.
- (d) WHERE the size class is medium, WHILE the style is Original, the app shall keep each screen's content at most 720 px wide, centred in the space right of the rail.
- (e) WHERE the size class is expanded, WHILE the style is Original, the app shall keep each screen's content at most 1200 px wide, centred in the space right of the rail.
- (f) WHILE the style is Original, the app shall scroll a screen from anywhere in the space right of the rail (or above the bottom bar), also outside the content's width.

### FR-3 — Original screens per size class

Each screen keeps its cards and their order. In two columns, the left column's cards then the right
column's equal today's order, so one column and two columns read the same (the rule of 009 FR-3).

- (a) WHERE the size class is compact or medium, WHILE the style is Original, the app shall show every screen as one column with today's card order.
- (b) WHERE the size class is expanded, WHILE the style is Original, the app shall show the Panel with the "ClimaNet" header row and the "Panel en vivo" line across, the Temperatura card and the Humedad / Distancia pair in the left column, and the Compuerta card and the "Estilo" card in the right column.
- (c) WHERE the size class is expanded, WHILE the style is Original, the app shall show Historial with the title, the range choice and the two count tiles across, the Temperatura chart card in the left column and the Humedad chart card in the right column.
- (d) WHERE the size class is expanded, WHILE the style is Original, the app shall show Compuerta with the title across, the "Estado actual" card and the mode card in the left column, and the "Distancia de apertura" card and "Actividad reciente" with its list in the right column.
- (e) WHERE the size class is expanded, WHILE the style is Original, the app shall show Conexión with the title across, the connection card and "SERVIDOR" (Broker, Puerto, Client ID; D2) in the left column, and "TÓPICOS" in the right column (D8).
- (f) WHERE the size class is medium or expanded, WHILE the style is Original, the app shall show the topic editor (007 FR-3) as one column at most 720 px wide, centred.
- (g) WHERE the size class is medium or expanded, WHILE the style is Original, the app shall keep the topic editor's bottom bar across the window, with its status line and buttons inside the same 720 px width as the column above it.

### FR-4 — Charts, drawings and text at each size

Body text keeps one size everywhere (009 D6). The painted charts already stretch to their card's width;
what grows is their height, so a wide chart is not a flat line (D9). The reference widths are the
charts' widths on the 390 px artboard: 288 px for a history chart's plot, 314 px for the sparkline.

- (a) WHERE the size class is compact, WHILE the style is Original, the app shall draw the history charts 106 px high and the Panel's sparkline 64 px high.
- (b) WHERE the size class is medium or expanded, WHILE the style is Original, the app shall draw each history chart and the Panel's sparkline at its compact height times its width over its reference width, at least 1 and at most 1.5 times.
- (c) WHERE the size class is medium or expanded, WHILE the style is Original, the app shall draw the Compuerta barrier scene at most 360 px wide, centred in its card (D5).
- (d) WHILE the style is Original, the app shall draw every other text and drawing at the same size in every size class.
- (e) WHILE the style is Original and the platform's text size is set to 130 %, the app shall show every Original screen and the topic editor at 390, 768, 1280 and 1920 px wide without any card overflowing.

### FR-5 — Mouse and keyboard in the Original style

009 FR-5 holds at every size; this FR names the Original controls it covers (D6).

- (a) WHILE the style is Original, WHEN a mouse pointer is over a tappable element, the app shall show the pointing-hand cursor.
- (b) WHILE the style is Original and the app is disconnected, WHEN the user presses Enter in the "Broker", "Puerto" or "Client ID" field, the app shall connect as "Conectar" does, with the same checks (002 FR-1.b–d).
- (c) WHILE the style is Original and the app is connected or connecting, WHEN the user presses Enter in one of those fields, the app shall leave the connection as it is (002 FR-1.g).

## 5. Non-functional requirements

- **Look:** the rail, gutters and column gaps use the original tokens (007 plan §1 `O`, 001 plan §2 at the tag `original-style`); no new colour, font or card.
- **Accessibility:** the rail keeps the bottom bar's semantics (a selected tab per label) and the 44×44 touch area (001 FR-3.c); browser zoom moves the app to a smaller size class, as in 009 §5.
- **Testing:** widget tests pump the whole app in the Original style at 390×844, 768×1024, 1280×800 and 1920×1080 and at the boundaries 599/600 and 899/900, and assert the shell and the card placement for each class (plan §5); a screenshot pass at the four widths goes to the owner.
- **One behaviour:** the Tech layout of 009 is unchanged; its tests keep passing except the two that pinned Original to 480 px (D3).
- **Language:** no new copy.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Window exactly 600 px / 599 px | Rail / bottom bar (FR-2.a–b). At 600 the content is 600 − 80 − 40 = 480 px, the phone design's own column. |
| Window exactly 900 px / 899 px | Two columns / one column (FR-3.a–e). At 900 each column is (900 − 80 − 40 − 12) / 2 = 384 px. |
| Window 2560 px wide | Content 1200 px centred right of the rail; the rest is background (FR-2.e). |
| Phone in portrait (360–430 px) | Compact: today's look (FR-2.a). |
| Window 480–599 px (narrow browser, small tablet split) | Compact, now fluid: the cards widen past 480 px, as Tech does since 009. |
| Style switched at 1280 px on Compuerta | Tech rail and columns ↔ Original rail and columns; Compuerta stays selected (FR-1.e). |
| Resized while the topic editor is open | Editor stays open with its edits; its bottom bar follows the width (FR-1.d, FR-3.g). |
| History range "7 días" with one known slot at 1920 | One line to the right edge (007 D8) at the grown height (FR-4.b). |
| Left column taller than the right one | Each column as tall as its cards; the screen scrolls as one. |
| Panel "Detalle" link | Same as today: the rail highlights Compuerta (001 FR-2.c). |
| Enter with an invalid port | "Puerto inválido", no connection (FR-5.b, 002 FR-1.c). |
| Settings file from before 008 D12 (holds transport and path) | Loads with them ignored (008 D12); Conexión shows Broker, Puerto, Client ID at every width. |

## 7. Out of scope

- Wider artboards on the mockup canvas — not made (D11).
- A dashboard with all four screens at once — unowned (009 D2 chose the rail and two columns).
- Changing the Tech layout of 009 — never in this spec; only its Original exception goes (D1).
- A Linux or macOS build folder — 009 tasks §C T12.
- Removing the "Transporte" and "Ruta" rows — the other branch's change (D2).

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and `flutter test` passes, including the Original size sweep of §5 Testing and every 009 test except the two D3 retires;
- in a browser resized live from 390 to 1920 px in the Original style, the screens follow FR-1 to FR-4, and the owner has approved the Original screenshots at 390, 768, 1280 and 1920 px.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects FR-2.b, FR-2.c, T02, T03) Original navigation at medium and expanded.~~ → D7
- ~~[NEED CLARIFICATION] Q2 (affects FR-3.e, T07) Original Conexión at expanded.~~ → D8
- ~~[NEED CLARIFICATION] Q3 (affects FR-4.a, FR-4.b, T05) Do the painted charts grow taller on wider windows?~~ → D9
- ~~[NEED CLARIFICATION] Q4 (affects FR-2.d, FR-2.e, FR-3.f, T01) Content caps.~~ → D10
- ~~[NEED CLARIFICATION] Q5 (affects T11) Wide artboards first, or build and then approve screenshots?~~ → D11

## 10. Decisions taken

- **D1 — 009 FR-2.h and 009 D5 are superseded; with them, 001 FR-3.a and 001 D3 lapse.** Owner, 2026-11-20 (the request for this spec): the Original style gets the size classes too. 009 FR-2.h kept 001 FR-3.a's 480 px column for the Original style only, because it had no wider design (009 D5); 001 FR-3.a and D3 had already been replaced for Tech by 009, so once this spec is built no style keeps the 480 px column. Recorded here, not by editing 001, 007 or 009: those specs stay as they were built, and this decision is the pointer. 007 has no text pinning the width; its "matches the artboard at 390×844" (007 §5) still holds, since compact is unchanged. 009 tasks §C T13 ("Original style wider layouts") is what this spec does.
- **D2 — Conexión is planned without "Transporte" and "Ruta", and built after that change merges.** Owner's coordinator, 2026-11-20: another branch was removing those two rows from Conexión in both styles (the transport fixed per platform). Planning the Original Conexión around rows that were about to go would have made FR-3.e and FR-5.b wrong on arrival; building before the merge would have conflicted in the same file. The change merged as 008 D12 (`387e9cb`); this spec was rebased onto it on 2026-11-20 before any build, and SERVIDOR is Broker, Puerto, Client ID.
- **D3 — The two tests that pin the Original style to 480 px are replaced, not kept.** 001's `shell_test` "001 FR-3.a content is 480 px wide…" (moved to the Original style by the owner on 2026-11-20, 009 §10) and 009's "009 FR-2.h Original keeps the 480 px column…" test rules this spec supersedes (D1); a test of a superseded rule can only fail. They are deleted in the same task that adds the 010 FR-2 shell tests at the same widths, and the deletion is logged in tasks §F, so the floor check sees why two test names went.
- **D4 — Compact Original is fluid below 600 px, with its own 20 px gutters.** 009 FR-2.a's rule for Tech, with the Original screens' existing 20 px side padding instead of Tech's 16. On phones (≤ 430 px) nothing changes; between 480 and 599 px the cards widen, as Tech's do.
- **D5 — The barrier scene stops at 360 px and centres.** The scene (007, 004 FR-6.c–d at the tag) is a fixed drawing: the arm is 232 px long and the object block sits 30 px from the box's right edge. In a 600 px card the object would stand far beyond the arm's reach and the scene would read wrong; 360 px is the 318 px phone scene plus a little room, so the arm still reaches over the object.
- **D6 — 009's mouse and Enter rules extend to the Original controls.** 009 D8 put them on every target; the Original style's Material buttons and bar already show the pointing hand, but its own pills, status pill and text links (and the Enter key on its fields) do not. A desktop user who picks the light look should not lose them.

- **D7 — The Original gets its own side rail from 600 px.** Owner, 2026-11-20 (Q1, recommended): Material's navigation rail, 80 px wide, white with a 1 px border line, the bottom bar's four icons and labels always shown and its pale-green highlight, the full height of the window. It mirrors Tech's rail, so a style switch keeps the layout idea, and at 600 px it leaves the 480 px phone column. *Discarded:* a top tab row (no other wide screen of the app puts tabs there); the bottom bar at every width (the pinned-phone look this spec removes).
- **D8 — Original Conexión at expanded: the connection card and SERVIDOR left, TÓPICOS right.** Owner, 2026-11-20 (Q2, recommended): Tech's [ESTADO] + [CONFIG] | [TERMINAL] split, and after D2 the two columns are about the same height. *Discarded:* card left with both lists right (a short left column); one column at every width.
- **D9 — Painted charts grow taller with their width, at most 1.5×.** Owner, 2026-11-20 (Q3, recommended): 106 → up to 159 px for history, 64 → up to 96 px for the sparkline, 009 D6's cap. *Discarded:* fixed heights (a wide chart reads as a flat line).
- **D10 — The Original uses 009's caps: 720 / 1200 px, 720 px for the topic editor.** Owner, 2026-11-20 (Q4, recommended): one rule for both looks. *Discarded:* narrower Original caps (a second rule for the same widths).
- **D11 — Build, then the owner approves screenshots.** Owner, 2026-11-20 (Q5, recommended), as 009 D7: the cards and copy are the artboards', only placement changes. T11 is that approval.

- **D12 — The Original style draws at standard density on every target.** Owner, 2026-11-21 (accepted round 1's proposal). Found in T03: Material's default density is compact on Windows, Linux and macOS, so the Original buttons were 4 px shorter there than on a phone or in a browser, and FR-1.b (one layout per width on every target) failed. The original theme now sets the standard density, the one the artboards are drawn at; on Android and in a browser nothing changes, while on desktop the Original buttons and fields get 4 px taller.

### Taken while building

- **FR-1.b, FR-1.c, FR-2.b, FR-2.e, FR-3.b, FR-3.c, FR-3.d, FR-3.e, FR-4.b, FR-4.c** — browser visual pass (T11), 2026-11-21, by the build agent: the release build (`--no-web-resources-cdn`) served on `127.0.0.1`, driven in headless Brave over the DevTools protocol, style Original and a week of history seeded in the page's storage, the topic prefix set to a random `cn-t11-…/` and live readings published to it on `broker.emqx.io` (plain MQTT, QoS 0, not retained; nothing sent to `climanet/`). Each Original screen and the topic editor at 390×844, 768×1024, 1280×800 and 1920×1080: the bottom bar at 390, the 80 px rail at 768, 1280 and 1920 (FR-2.b); content 1200 px centred right of the rail at 1920 (FR-2.e); Panel, Historial, Compuerta and Conexión in two columns at 1280 and 1920 as FR-3.b–e place them, one column at 390 and 768; the history charts taller at 768 than at 390 (FR-4.b); the barrier scene 360 px and centred from 768 (FR-4.c); the editor a 720 px column with its bottom bar across the window. Live resize on Conexión in one page with no reload, 390 → 599 → 600 → 899 → 900 → 1280 → 1920 → 390: the bar below 600 and the rail from 600, two columns from 900, the tab kept (FR-1.c). FR-1.b live: a browser only; the other targets are the widget test that pumps every `TargetPlatform`. Screenshots in `.shots/t11-<width>-<screen>.png` and `.shots/t11-resize-<width>.png` of this workspace (git-excluded), for the owner's OK.
- **FR-1.b, FR-1.c, FR-2.b, FR-2.e, FR-3.b–e, FR-4.b, FR-4.c: the owner's OK** — owner, 2026-11-21 (through the coordinator): the T11 screenshots approved.

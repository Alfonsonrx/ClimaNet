# 011 — Branding and wording from the updated mockup

Status: built · Depends on: `007-original-style`, `009-responsive-layout`,
`010-original-responsive` (all built or in code)
Supersedes: the header text of 003 FR-2.a (at the tag `original-style`) as applied by 007 FR-2.c; the
"ClimaNet" header row named in 010 FR-3.b; the comment above the Tech Panel title (003 FR-2.d) below the
expanded size class; in the Original style (007 FR-2.c–d), the Panel title of 003 FR-1.e (also named in
010 FR-3.b) and where its "Actualizado" text sits, the "no object" text of 003 FR-5.d and 004 FR-5.b, and the
automatic-mode sentence of 004 FR-2.f.
Design source: the "ClimaNet App – Mockup" canvas, 2026-11-27: on page *Original*, the header of the
Panel artboard and the new wording there and on *Compuerta*; on page *Tech / ASCII*, the header of
*PANEL_EN_VIVO*; on page *Web*, the headers of *Web · Original* and *Web · Tech / ASCII*. The Tech headers
and the wording were added to the canvas that day, after its first read (D9, D15).

## 1. Context and objective

ClimaNet is a project of the Ingeniería en Informática career at Santo Tomás Instituto Profesional,
Sede Arica. The mockup now says so at the top of the Panel in both styles. Original gets the school's
logo, the ClimaNet wordmark and the career and campus, where there was a thermometer tile and two lines
of text. Tech gets the school's logo in terminal green, with the career and campus as text. The mockup
also rewords the Original Panel title, the automatic-mode sentence and the "no object" text.

**Objective:** a person opening the Panel, in either style, sees which school, career and campus the
station belongs to, at every window width, and reads the mockup's wording in the Original style.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Reads the Panel in either style on a phone, a tablet or a wide window. |
| School and project team | Show the station as work of their career and campus. |

## 3. User stories

- As the project team, I want the school's logo, the career and the campus on the Panel, so that anyone looking at the station knows where it comes from.
- As an operator, I want the header to fit my phone, also with enlarged text, so that nothing is cut off.
- As an operator who uses the Original style, I want its title, gate sentence and distance label to say what happens in plain words, so that I don't have to guess.

## 4. Functional requirements

### FR-1 — Brand marks

The school logo is on the Panel in both styles (D9); the wordmark image is Original's, because Tech
writes the product name in text. The images ship with the app because the panel has to look right with
no internet access beyond the broker.

- (a) WHILE the style is Original, the app shall show on the Panel the Santo Tomás Instituto Profesional logo and the ClimaNet wordmark in place of the thermometer tile, the "ClimaNet" text and "Estación · Sede Arica".
- (b) The app shall draw the logo and wordmark images from files shipped with the app.
- (c) WHILE the style is Original, the app shall name the two marks "Santo Tomás Instituto Profesional" and "ClimaNet" to a screen reader.
- (d) The app shall keep each image's proportions (logo 12:5, wordmark 35:6) at every size.
- ~~(e) WHILE the style is Tech, the app shall show neither mark.~~ Dropped: D9.
- (f) The app shall show neither the logo nor the wordmark on Historial, Compuerta, Conexión or the topic editor.

### FR-2 — Original header below the expanded size class

The phone mockup's card: school and connection first, product and career below.

- (a) WHERE the size class is compact or medium, WHILE the style is Original, the app shall show a white card whose first row holds the logo, 40 px high, at the left and the connection pill at the right.
- (b) WHERE the size class is compact or medium, WHILE the style is Original, the app shall show in that card, below a divider line, the wordmark, 26 px high, at the left and "Ingeniería en Informática" over "Sede Arica" right-aligned at the right.

### FR-3 — Original header in the expanded size class

The web mockup's brand card. The pill stays, because the mockup's connection card belongs to the web
dashboard that is not being built (D1, D4).

- (a) WHERE the size class is expanded, WHILE the style is Original, the app shall show a white card holding, left to right, the logo 64 px high, a vertical divider line, and the wordmark 38 px high over "Ingeniería en Informática · Sede Arica".
- (b) WHERE the size class is expanded, WHILE the style is Original, the app shall show the connection pill outside that card, at the right end of the header row.
- (c) WHERE the size class is expanded, WHILE the style is Original, the app shall show the header across both columns, above the "Monitoreo en Tiempo Real" title.

### FR-4 — Fit

The mockups are drawn at 390 and 1440 px; real phones are narrower and people enlarge text. The heights
in FR-2, FR-3, FR-5 and FR-6 are the sizes where there is room. Where there isn't, text gives way before
the Tech logo (D14) and the Original wordmark, and the Original logo gives way to the pill (D20).

- (a) The app shall show the Panel header of both styles, and the Original title line (FR-7), without overflow at window widths of 320, 360, 390, 599, 600, 899, 900, 1280 and 1920 px with the platform's text size at 100 % and at 130 %.
- (b) IF the Original logo and the connection pill do not both fit in their row, THEN the app shall shrink the logo.
- (c) IF a line of header text other than a Panel title is wider than the room left for it, THEN the app shall wrap it onto more lines.
- (d) WHILE the style is Tech, the app shall keep the school logo at its full height (FR-5.a, FR-6.a) at every width and text size of (a).
- (e) IF the "PANEL_EN_VIVO" title is wider than the room left for it, THEN the app shall shrink it, keeping it on one line.
- (f) WHILE the style is Original, the app shall keep the wordmark at its full height (FR-2.b, FR-3.a) at every width and text size of (a).

### FR-5 — Tech header below the expanded size class

The phone mockup puts the logo beside the title block. The top bar ("climanet@arica") is unchanged.

- (a) WHERE the size class is compact or medium, WHILE the style is Tech, the app shall show the terminal-green school logo, 46 px high, at the right of the title block (comment lines, title and "rx … · msg #…" line), centred on its height.
- (b) WHERE the size class is compact or medium, WHILE the style is Tech, the app shall show "// Ingeniería en Informática" over "// Sede Arica · estación IoT" above the "PANEL_EN_VIVO" title, in place of "// estación meteorológica iot".
- (c) WHILE the style is Tech, the app shall name the logo "Santo Tomás Instituto Profesional" to a screen reader.

### FR-6 — Tech header in the expanded size class

The brand part of the web mockup's header: logo, then a box drawn with text characters (D11).

- (a) WHERE the size class is expanded, WHILE the style is Tech, the app shall show across both columns, left to right, the terminal-green school logo 66 px high, a box drawn with text characters, and the title block.
- (b) WHERE the size class is expanded, WHILE the style is Tech, the app shall write inside that box, on three lines, "C L I M A N E T", "Ingeniería en Informática" and "Sede Arica".
- (c) WHERE the size class is expanded, WHILE the style is Tech, the app shall name the box "ClimaNet, Ingeniería en Informática, Sede Arica" to a screen reader.
- (d) WHERE the size class is expanded, WHILE the style is Tech, the app shall keep "// estación meteorológica iot" as the comment above the "PANEL_EN_VIVO" title.

### FR-7 — Original wording

The mockup's new texts (D15). The title is longer than the old one, so the arrival time has to be able
to move under it. Only the words and the title line change. When "Actualizado" first appears (003 FR-1.e),
when the sentence and the label show, and "! sin respuesta" taking the sentence's place on the Panel
(004 FR-3.c) stay as they are; before the first distance there is no distance label.

- (a) WHILE the style is Original, the app shall title the Panel "Monitoreo en Tiempo Real" in place of "Panel en vivo".
- (b) WHILE the style is Original and "Actualizado `HH:MM:SS`" fits on the title's line, the app shall show it at the right end of that line.
- (c) IF the Original title and "Actualizado `HH:MM:SS`" do not fit on one line, THEN the app shall show that text on its own line below the title.
- (d) IF the Original title is wider than the Panel's content, THEN the app shall wrap it onto more lines.
- (e) WHILE the style is Original and the gate mode is Automático, the app shall word the automatic-mode sentence on the Panel and on the Compuerta tab as "Compuerta se abre automáticamente a menos de `<distance>` cm.", with the opening distance.
- (f) WHILE the style is Original and a received distance is not below the opening distance, the app shall label the Panel's distance "Sin obstáculos cerca".
- (g) WHILE the style is Original, the app shall give a "Cerrada automáticamente" event the detail "Sin obstáculos cerca".

## 5. Non-functional requirements

- **Offline:** the marks show with no internet access beyond the broker (FR-1.b).
- **Look:** headers use each style's existing colours and fonts; no new font and no new third-party component.
- **Accessibility:** the images and the text box carry names for a screen reader (FR-1.c, FR-5.c, FR-6.c); the connection pill keeps its 44 px touch area (001 FR-3.c).
- **One behaviour:** a given width looks the same on every target platform (010 FR-1.b).
- **Testing:** widget tests at the widths and text sizes of FR-4.a with the app's own fonts; a screenshot pass of both styles goes to the owner.
- **Language:** new copy is Spanish (Chile).

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| 599 px / 600 px | The same phone header in both styles; only the tab rail appears (FR-2, FR-5). |
| 899 px / 900 px | Phone header / wide header (FR-2, FR-3, FR-5, FR-6). |
| Original at 360 px, 100 % text | The career text wraps beside a full-size wordmark (FR-4.c, FR-4.f). |
| Original at 320 px, 130 % text, disconnected | The school logo shrinks, the pill does not (FR-4.b, D20). |
| Tech at 320 px, 130 % text | Full-size logo; text wraps and "PANEL_EN_VIVO" shrinks (FR-4.c–e). |
| No message received yet | No "Actualizado" text and no distance label, as today (FR-7). |
| Original at 390 px after a message | "Actualizado" sits under the title (FR-7.c). |
| Manual gate mode | The manual-mode text is unchanged; the new sentence does not show (FR-7.e). |
| The gate does not answer | "! sin respuesta" takes the sentence's place on the Panel (004 FR-3.c). |
| Style switched on the Panel | The other style's header shows at once (007 FR-1.d). |

## 7. Out of scope

- The *Web* page's single-page dashboards: no tabs or rail, connection card, topic table — unowned (D1).
- The sticker's station illustration — unowned (D7).
- Rewording the Tech style — unowned (D16).
- Marks on tabs other than the Panel — never in this spec (FR-1.f).
- Changing the default style — stays as 007 FR-1.b has it (D9).

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and the tests pass, with earlier tests changed only where `tasks.md` names them;
- the owner has checked the Panel on a phone and in a browser (D22, in place of screenshots).

## 9. Open questions

None.

## 10. Decisions taken

- **D1 — Branding only.** Owner, 2026-11-27. The *Web* page's single-page dashboards (no tabs or rail, connection card, topic table) are not built here.
- ~~**D2 — Tech stays the default and gets no marks.** Owner, 2026-11-27. 007 FR-1.b is unchanged, and no Tech artboard carries a logo. So a new install shows the marks only after the user picks "Original".~~ Replaced by D9: the canvas added Tech branding. Tech is still the default.
- **D3 — The wide Original card starts at the expanded class; medium uses the phone card.** At 600 px the wide card and pill need about 650 px and only about 480 px are left beside the rail (bundled fonts, 100 % text).
- **D4 — The pill stays in the expanded class.** It already shows the state and opens Conexión (007 FR-2.c's 003 FR-2.b–c, unchanged).
- **D5 — The title and "Actualizado" stay outside the brand card.** The web mockup folds them into it; one line in one place for every width is less to change.
- **D6 — The Original images are the mockup's own two crops**, white-backed, so they sit only on white cards. The wordmark's few leftover pixels of the sticker's green swoosh are painted white.
- **D7 — The sticker's illustration is left out**, as in the mockups. "Estación IoT" appears only where a mockup writes it: the Tech comment line (FR-5.b).
- ~~**D8 — Small spec.** Five tasks, one area, no data change, no new screen.~~ Reversed by D21. The owner never agreed to it: the 2026-11-27 analysis mentioned a one-file spec, and the owner's answer chose only the scope and the default style.
- **D9 — Tech gets the school logo too.** Owner, 2026-11-27: the Santo Tomás additions to the Tech versions are important. 007 FR-1.b is unchanged (Tech is the default), so a new install now shows the logo.
- **D10 — The wide Tech header also starts at the expanded class; medium uses the phone header**, so both styles change shape at the same width (D3).
- **D11 — From *Web · Tech / ASCII* only the brand part is built: the logo and the text box.** Its "./dashboard --live" line, "CLIMANET/DASHBOARD" title and connection box belong to the dashboard (D1).
- **D12 — The Tech arrival line keeps "msg #"** (003 FR-1.i) where the mockup writes "pkt #".
- **D13 — The green logo is the mockup's own third image**, with a transparent background, so it sits on the dark ground.
- **D14 — In Tech the logo keeps its size and the text gives way.** The owner marked the logo as the important part; at 360 px and wider with 100 % text everything fits without shrinking.
- **D15 — The new wording is part of this spec.** The owner listed the texts changed on the mockup on 2026-11-27 and left open which spec takes them. This spec is not built and already changes the same Panel and title, so a second spec would only supersede it.
- **D16 — Only the Original style is reworded.** The changed texts are on Original artboards; Tech still writes "PANEL_EN_VIVO", "! OBJETO CERCA" and "> despejado".
- **D17 — "obstáculos" carries its accent,** as the mockup writes it and Spanish requires; the owner's message typed it without.
- **D18 — One gate sentence for both places.** The mockup writes the new one on the Panel and on Compuerta, which had two different old ones.
- **D19 — The Original title is drawn at 22 px (was 26), as the phone mockup, at every width** (010 FR-4.d).
- **D20 — In Original the wordmark keeps its size and the career text wraps; in the first row the logo shrinks, not the pill.** Proposed 2026-11-27, owner to confirm. Measured with the bundled fonts: at 360 px and 100 % text the wordmark and the text miss fitting side by side by 10 px; wrapping breaks no word down to 320 px at 130 %. At 320 px and 130 % the logo and the "Sin conexión" pill need 261 px of 250, and the pill is the control.
- **D21 — A full spec: spec, plan and tasks.** Owner, 2026-11-27, as 010. The tasks are split to 20–30 minutes each; FR ids are unchanged.
- **D22 — The owner's own check replaces T09's screenshots.** Owner, 2026-11-28: T09 is not necessary.

### Taken while building

- **The finished headers and wording: the owner's check** — owner, 2026-11-28: verified on a phone and in a browser, all correctly applied. No screenshot pass was run (D22).

# 007 — Original style: a switchable second look

Status: built · Depends on: `001-foundation` … `006-topic-config` (built in the *Tech / ASCII* style first)
Design source: page *Original* of the "ClimaNet App – Mockup" canvas: artboards *Panel en vivo*,
*Historial*, *Compuerta*, *Conexión MQTT* and *Editar tópicos*, read 2026-11-19. Comes from the backlog
item "Original style as a switchable option" (001 D6).

## 1. Context and objective

The app is built in the dark *Tech / ASCII* style (001 D5). The canvas also has the first design: a
light style with cards, rounded controls, painted charts and plain Spanish copy, which some operators
may find easier to read in daylight. The owner chose to build Tech first and offer the original look
later as a choice (001 D6). Since 001–006 were written, every behaviour is defined once and only copy
and drawing differ between the two looks; the specs keep the original copy as struck bullets. This
spec brings those bullets back while the Original style is chosen, adds the original topic editor,
and lets the user switch between the two looks.

**Objective:** the user picks Tech or Original and every screen redraws in that look, with the same
data, the same rules and the same connection.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Picks the look that reads best for them; reads every screen in it. |
| Installer | Edits topics and settings in either look. |

## 3. User stories

- As an operator, I want a light look with plain words, so that I can read the station outdoors.
- As an operator, I want my choice remembered, so that I don't pick it at every start.
- As an installer, I want switching looks to keep the connection and the data, so that I can compare them on a live station.

## 4. Functional requirements

### FR-1 — Style choice

- (a) The app shall offer a choice between the styles "Tech" and "Original" at the end of the Panel (D6).
- (b) The app shall use the Tech style until the user picks another.
- (c) WHEN the user picks a style, the app shall redraw every screen in that style.
- (d) WHEN the user picks a style, the app shall keep the selected tab, the connection, the received readings, the gate state and the history.
- (e) WHEN the app starts, the app shall restore the style saved before it was closed.

### FR-2 — Original screens

Each bullet names the original rules (struck in the Tech revision of 2026-11-19, kept in their specs
as written) that apply in the Original style, and the Tech rules they stand in for. Every other rule
of 001–006 applies in both styles unchanged.

- (a) WHILE the style is Original, the app shall apply 001 FR-1.c, FR-2.a, FR-4.d and FR-4.e instead of 001 FR-1.d, FR-2.e, FR-4.f, FR-4.g and FR-6, in the look of 001 plan §2 at the git tag `original-style`.
- (b) WHILE the style is Original, the app shall apply 002 FR-2.a–d and FR-3.a–d instead of 002 FR-2.i–l, FR-5.i and FR-6.
- (c) WHILE the style is Original, the app shall apply 003 FR-1.e, FR-1.g, FR-2.a–c, FR-3.b–d, FR-4.b–c and FR-5.b–d instead of 003 FR-1.h–k, FR-2.d, FR-3.f–j, FR-4.d–e, FR-5.e–g and FR-6.
- (d) WHILE the style is Original, the app shall apply 004 FR-1.c, FR-1.g, FR-2.a, FR-2.d, FR-2.f–h, FR-4.e, FR-5.a–e, FR-6.a–d and FR-7.a–b instead of 004 FR-1.h–i, FR-2.i–m, FR-4.f–h, FR-5.f–j, FR-6.e–g and FR-7.c–d.
- (e) WHILE the style is Original, the app shall apply 005 FR-2.a and FR-2.d–h instead of 005 FR-2.i–p.
- (f) WHILE the style is Original, the app shall show the topic editor of FR-3 instead of 006 FR-2.a–c and FR-2.g–n.

### FR-3 — Original topic editor

The rules of the topic set (006 FR-1), its validation (006 FR-2.d–f) and its effects (006 FR-3) are the
same in both styles; this FR is the original look and copy of the editor.

- (a) WHILE the style is Original, the app shall show "Editar" beside the "TÓPICOS" header of the Conexión screen.
- (b) WHEN the user taps "Editar", the app shall open the editor titled "Tópicos MQTT" with "Cámbialos si tu estación publica en otros tópicos" and a "‹ Conexión" back link.
- (c) The app shall show in that editor the "Prefijo base" field with "Se antepone a todos los tópicos de abajo.", the received topics under a "SUB" chip and "LA ESTACIÓN PUBLICA" labelled "Temperatura", "Humedad", "Distancia", "Estado", "Ángulo" and "Modo", and the published topics under a "PUB" chip and "LA APP PUBLICA" labelled "Comando" and "Umbral".
- (d) The app shall draw an invalid field's border red and a valid changed field's border green.
- (e) The app shall show the status "Revisa los tópicos en rojo: sin espacios, sin # ni +." or "Revisa los tópicos en rojo: hay tópicos repetidos." while a field is invalid, otherwise "`<n>` cambio(s) sin guardar" while names differ from the saved set, otherwise "Sin cambios respecto a lo guardado".
- (f) WHILE a field is invalid or no name differs from the saved set, the app shall disable "Guardar y resuscribir".
- (g) WHEN the user taps "Guardar y resuscribir", the app shall save the topic set (006 FR-2.l) and show "Guardado · suscrito a `<n>` tópicos".
- (h) WHEN the user taps "Restaurar", the app shall fill the fields with the default prefix and suffixes without saving and show "Tópicos predeterminados restaurados (sin guardar)".
- (i) WHEN the user taps "‹ Conexión" or goes back, the app shall return to the Conexión screen and drop unsaved edits.

## 5. Non-functional requirements

- **Look:** each screen matches its *Original* artboard side by side at 390×844, using the original tokens (001 plan §2 at the tag `original-style`).
- **One behaviour:** a test of a shared rule (002–006) passes in both styles; only copy and drawing tests are per style.
- **Language:** Spanish (Chile), the plain copy of the original artboards.
- **Accessibility:** as in 001 §5; painted charts carry a screen-reader label.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Switch while on Compuerta in MANUAL | Compuerta stays selected, still Manual, now as "Manual" with the "Abrir compuerta" button (FR-1.d, FR-2.d). |
| Switch while editing broker or topic fields | The selected tab stays; unsaved field text may reset to the saved values (D3). |
| Switch while disconnected | Status reads "Desconectado" in the original look; nothing reconnects. |
| Settings file from before this spec (no style) | Tech (FR-1.b). |
| Original style, a topic renamed | The original Conexión topic list shows the new full names (002 FR-3.a, 006 FR-1.b). |

## 7. Out of scope

- More than two styles, or a system light/dark switch — unowned.
- A style per screen — unowned.
- Changing any shared behaviour between styles — never; a difference in behaviour belongs in its own spec.

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test;
- `flutter analyze` is clean and `flutter test` passes in both styles;
- on the Android emulator or Windows, switching styles on a live connection keeps the tab and the data, and each of the five original screens matches its artboard side by side at 390×844.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects FR-1.a, T04) Where does the style choice live? The mockup shows no switch. Proposal: on Conexión, a "estilo" row with "TECH" / "ORIGINAL" in the Tech [CONFIG] box, and an "Estilo" row with "Tech" / "Original" at the end of the original "SERVIDOR" list. Alternatives: a long press on the top bar, or a separate settings screen.~~ → D6

## 10. Decisions taken

- **D1 — The original copy comes back as the struck bullets, not as new ones.** The Tech revision struck the original rules instead of deleting them (001 D6), so their wording, tests and plan cases (in the git tag `original-style`) are reused as written. A new copy of each rule would let the two looks drift apart.
- **D2 — Behaviour is shared; only screens and copy differ.** Store, link, history, topic set, validation and every derived value already live outside the widgets (001 D6); each style is a set of screens over the same store.
- **D3 — Unsaved field text may reset on a switch.** The two looks are different widget trees; carrying half-typed text across them is code for a moment nobody needs. Saved settings and topics are untouched.
- **D4 — The original editor uses 006's stricter validation.** The mockup's message allows "#" and "+" in received topics; 006 D2 refuses them everywhere, so the original copy says "sin # ni +" too, and gains a message for repeated names (006 D4).
- **D5 — The original "no changes" line says "Sin cambios respecto a lo guardado".** The mockup's "los tópicos coinciden con el firmware" is only true while the saved set is the default one.
- **D6 — The style choice lives on the Panel.** Owner, 2026-11-19 (Q1). It goes at the end of the Panel, after the last box, in both styles: in Tech a "[06] ESTILO" box with "TECH" / "ORIGINAL", in Original a card "Estilo" with "Tech" / "Original". The end keeps it out of the way of the readings while staying on the first screen the operator opens.
- **D7 — The original editor's fields are 44 px high, not the artboard's 34 / 40.** Owner, 2026-11-20 (proposed in round 1, OK'd with the T09 visual pass). 001 FR-3.c asks for a 44×44 touch area on every tappable element, and a text field's touch area is its box; the rows grow from 46 to 52 px to fit.
- **D8 — The original Historial draws from one known slot, the same as Tech (005 D8).** Owner, 2026-11-20 (proposed in round 1). FR-2.e applies 005 FR-2.g with this exception: one known slot draws its chart, as a line from its position to the right edge, and "Sin datos suficientes" shows only for a range with no points. 1H and 7D often have a single slot; keeping FR-2.g as written would hide the original charts in exactly that case.

### Taken while building

- **FR-1.c, FR-1.d, FR-1.e** — on-device check (T09), 2026-11-20, by the build agent: debug build on the `flutter_emulator` AVD at 390×844 dp, connected to the saved broker with a random topic prefix, while a second client published temperature, humidity and distance every 5 s and toggled the gate every 30 s. Tech Panel live → "ORIGINAL" in `[06] ESTILO` → every tab redrew in the Original look, still connected, same readings, Panel still selected; app reinstalled and relaunched → opened in Original (style saved); "Tech" in the "Estilo" card → Tech Panel, connected. Device restored after (settings and history byte-identical to the backup, test topics removed, display size and density reset). Visual pass: the five original screens at 390×844 next to their artboards, OK'd by the owner on 2026-11-20 (via the coordinator), with D7 and with the raised `GateArm` clipped by its 116 px box accepted as is.
- **001 FR-1.d's test narrowed** — owner, 2026-11-20: FR-2.a bundles Inter and Space Grotesk again, so `test/shell_test.dart` "001 FR-1.d" now checks that JetBrains Mono is bundled in 3 weights and is the Tech default family; only the "no Inter", "no Space Grotesk" and "exactly 3 font files" asserts were dropped.

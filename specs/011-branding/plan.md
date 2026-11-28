# 011 — Branding and wording from the updated mockup · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

Read 2026-11-27 from the code at `024ba21` (010 built). Original (`lib/original/panel.dart`):
`TwoColumns.top` is a `Row` (thermometer `IconTile`, "ClimaNet" over "Estación · Sede Arica",
`StatusPill`) and a baseline `Row` ("Panel en vivo" in `grotesk(26)`, then a `Flexible` "Actualizado …");
`_distLabel` holds "Sin objetos cerca" and `_GateCard` the automatic-mode sentence.
`lib/original/compuerta.dart` has the other automatic-mode sentence and the event detail in `_EventRow`.
Tech (`lib/screens/panel.dart`): `TwoColumns.top` is a `Column` of `TitleBlock` and the "rx … · msg #…"
text; `TitleBlock(comment:, title:)` (`lib/widgets.dart`) is shared with the other tabs. `sizeClass(context)`
is in `lib/layout.dart`. `pubspec.yaml` lists fonts and no `assets:`.

## 1. Module structure

### A. App (`lib/`, `test/`, `assets/`)

| File | Holds | FR |
|---|---|---|
| `assets/images/` (new), `pubspec.yaml` | `santo_tomas.png` (480×200), `santo_tomas_tech.png` (480×200, transparent), `climanet.png` (700×120, stray pixels painted white), listed under `flutter: assets:` | FR-1.b |
| `lib/original/widgets.dart` | new `BrandHeader(pill:)`: the phone card below expanded, the wide card with the pill outside at expanded; reuses `AppCard` and the `O` colours | FR-1.b–d, FR-2, FR-3.a–b, FR-4.a–c, FR-4.f |
| `lib/original/panel.dart` | the header `Row` → `BrandHeader`, the same `StatusPill` passed in; the title `Row` → full-width `Wrap`, 22 px title; new distance label and gate sentence | FR-1.a, FR-3.c, FR-4.a, FR-7.a–f |
| `lib/original/compuerta.dart` | new automatic-mode sentence and event detail | FR-7.e, FR-7.g |
| `lib/widgets.dart` | `TitleBlock` gains an optional second comment line and a title that scales down; new `TechPanelHeader(rx:)` | FR-1.b, FR-1.d, FR-4.a, FR-4.c–e, FR-5, FR-6 |
| `lib/screens/panel.dart` | the `Column` in `TwoColumns.top` → `TechPanelHeader` | FR-1.f, FR-5, FR-6 |
| `test/original_widgets_test.dart` | `BrandHeader` rows | FR-1.b–d, FR-2, FR-3.a–b, FR-4 |
| `test/original_panel_test.dart`, `original_compuerta_test.dart`, `original_responsive_screens_test.dart`, `original_pointer_keys_test.dart` | wiring and wording rows; old phrases replaced | FR-1.a, FR-3.c, FR-7 |
| `test/panel_test.dart`, `responsive_screens_test.dart` | Tech header rows; one existing test edited in each | FR-1.f, FR-4, FR-5, FR-6 |

### Pseudocode

```
BrandHeader(pill)                                   // image(h) = box of h × ratio by h, BoxFit.contain
  below expanded
    AppCard(padding 14 × 12, Column(spacing 10,
      Row(spaceBetween, spacing 12, [Flexible(logo 40), pill]),
      line O.divider,
      Row(spacing 10, [wordmark 26,
        Expanded(right-aligned "Ingeniería en Informática" over "Sede Arica")])))
  expanded
    Row(spaceBetween, spacing 16, [
      Flexible(AppCard(padding 22 × 14, Row(min, spacing 24, [
        logo 64, 1 px line O.border,
        Flexible(Column(spacing 6, [wordmark 38, "Ingeniería en Informática · Sede Arica"]))]))),
      pill])

Original title line
  SizedBox(full width, Wrap(spaceBetween, cross end, spacing 12, [title 22 px, if arrived: "Actualizado …"]))

TechPanelHeader(rx)
  below expanded
    Row(centred, spacing 12, [
      Expanded(Column([TitleBlock(the two career lines, "PANEL_EN_VIVO"), rx])),
      logo 46])
  expanded
    Row(centred, spacing 18, [logo 66, text box, Flexible(Column([TitleBlock(today's comment), rx]))])
```

The text box, five lines in `mono(12, color: C.green, height: 1.2)`:

```
┌───────────────────────────┐
│      C L I M A N E T      │
│ Ingeniería en Informática │
│ Sede Arica                │
└───────────────────────────┘
```

## 2. Data model

None. Three image files ship with the app; nothing is stored.

## 3. Surface

Only the Panel header and the Original texts change. No new screen or route.

| Style | compact, medium | expanded |
|---|---|---|
| Original header | card: logo 40 + pill; line; wordmark 26 + career over campus (FR-2) | card: logo 64, line, wordmark 38 over career · campus; pill outside right; across both columns (FR-3) |
| Original title line | title, "Actualizado" at the right end or below (FR-7.a–d) | the same, under the header |
| Tech header | comment lines, title, rx, with logo 46 at the right (FR-5) | logo 66, text box, title block, across both columns (FR-6) |

| Image | Ratio | Sizes drawn (w × h) |
|---|---|---|
| School logo | 12:5 | 96 × 40, 153.6 × 64, 110.4 × 46, 158.4 × 66 |
| Wordmark | 35:6 | 151.7 × 26, 221.7 × 38 |

## 4. Technical decisions

- **D1 — The mockup's PNGs as app assets, no new package.** `Image.asset` draws them offline. *Discarded:* SVG (there is no vector source, and it needs a package); loading from the design's addresses (fails FR-1.b). (FR-1.b)
- **D2 — One header widget per style, each choosing its layout with `sizeClass(context)`.** The two looks share no tokens (007 D2) and no layout. *Discarded:* one shared header with a style flag (every line of it would branch). (FR-2, FR-3, FR-5, FR-6)
- **D3 — Fit comes from flex, not from width thresholds.** `Flexible` on the Original logo, `Expanded` on text that may wrap, `Wrap` for the title line, scale-down on the Tech title. Real text widths and the platform's text size then decide. *Discarded:* extra breakpoints (wrong at the next text size). (FR-4, FR-7.b–d)
- **D4 — Every image gets a width and a height, with `BoxFit.contain`.** Decoding is asynchronous, so the layout must not wait for it, and contain keeps the proportions when the box narrows. (FR-1.d, FR-4.b)
- **D5 — The Tech box is text, with one screen-reader name and its characters excluded,** as the gate art in `lib/gate.dart`. Its sides must join with the bundled font. *Discarded:* a painted border (FR-6.a asks for text characters). (FR-6.a–c)
- **D6 — Extend `TitleBlock`, don't copy it.** The other tabs keep calling `TitleBlock(comment:, title:)`. (FR-4.e, FR-5.b, FR-6.d)

## 5. Test strategy

Layout rows load the bundled fonts (`loadOriginalFonts()`, which also loads JetBrains Mono), set
`tester.view.physicalSize` and `devicePixelRatio = 1`, and expect `tester.takeException()` to be null.
A header pumped alone gets the width the app gives it: Original window − 40 (compact) or
window − 81 − 40; Tech window − 32 (compact) or window − 88 − 32; capped at 720 or 1200. Names cite
`011 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | Original Panel at 390 / Then both marks present; no thermometer tile, "ClimaNet" text or "Estación · Sede Arica" | state |
| FR-1.b | Each style's header / Then every image is an asset image with one of the three file names | positive |
| FR-1.c | Original header / Then screen-reader names "Santo Tomás Instituto Profesional" and "ClimaNet" | state |
| FR-1.d | Every size and class, and a shrunk logo / Then box ratios 12:5 and 35:6 at full size, `BoxFit.contain` always | positive |
| FR-1.f | Both styles, Historial, Compuerta, Conexión, topic editor / Then neither mark | positive |
| FR-2.a | Original at 390 and 768 / Then a white card, logo 40 high at the left, pill at the right of the same row; at 900 / Then not this layout | both sides |
| FR-2.b | Same / Then below a line, wordmark 26 high left, career over campus right-aligned | both sides |
| FR-3.a | 900 and 1280 / Then logo 64, line, wordmark 38 over the one-line career · campus; at 899 / Then not | both sides |
| FR-3.b | 1280 / Then the pill outside the card, right edge = header's right edge; at 899 / Then inside the card | both sides |
| FR-3.c | Original Panel at 1280 / Then the header spans both columns, above the title | both sides |
| FR-4.a | Both headers and the title line at 320, 360, 390, 599, 600, 899, 900, 1280, 1920 at 100 % and 130 % / Then no exception | state |
| FR-4.b | 320 at 130 %, "Sin conexión" / Then logo narrower than 96, pill at its own width | negative |
| FR-4.c | 320 at 130 % / Then career text, comment and rx lines inside their column on more lines | negative |
| FR-4.d | Tech at every width and size of FR-4.a / Then logo 46 or 66 high at full width | state |
| FR-4.e | Tech at 320 at 130 % / Then "PANEL_EN_VIVO" narrower than its natural width, one line | negative |
| FR-4.f | Original at 320 at 130 % / Then wordmark 26 high; at 900 at 130 % / Then 38 | state |
| FR-5.a | Tech at 390 and 768 / Then logo 46 high right of the title block, centres level; at 900 / Then not | both sides |
| FR-5.b | Same / Then the two comment lines above the title, no "// estación meteorológica iot" | both sides |
| FR-5.c | Tech at 390 and 1280 / Then the logo's screen-reader name; the Original has its own (FR-1.c) | state |
| FR-6.a | Tech at 900 and 1280 / Then logo 66, box, title block left to right across both columns; at 899 / Then no box | both sides |
| FR-6.b | 1280 / Then the box's three text lines | both sides |
| FR-6.c | 1280 / Then one screen-reader name for the box, no box characters read | both sides |
| FR-6.d | 1280 / Then "// estación meteorológica iot" above the title | both sides |
| FR-7.a | Original Panel / Then "Monitoreo en Tiempo Real", no "Panel en vivo"; Tech keeps "PANEL_EN_VIVO" | state |
| FR-7.b | 900, a message arrived / Then "Actualizado …" on the title's line, at the right end | state |
| FR-7.c | 390, a message arrived / Then "Actualizado …" below the title | negative |
| FR-7.d | 320 at 130 % / Then the title on two lines or more, no exception | negative |
| FR-7.e | Automatic, 25 cm / Then the new sentence on Panel and Compuerta; manual / Then it is absent | state |
| FR-7.f | A distance of 25 or more at threshold 25 / Then "Sin obstáculos cerca"; 24 / Then "Objeto detectado" | both sides |
| FR-7.g | A "Cerrada automáticamente" event / Then detail "Sin obstáculos cerca" | state |

Kept passing: every earlier test, edited only where `tasks.md` names it.

## 6. Build order

1. Images and `pubspec.yaml` (T01).
2. Original: header widget, wiring, title line, wording (T02–T06).
3. Tech: header below expanded, then expanded (T07, T08).
4. Screenshot pass for the owner (T09).

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 assets, original/widgets, panel, widgets; §3 Image; §4 D1, D4; §5 |
| FR-2 | §1 original/widgets; §1 pseudocode BrandHeader; §3; §4 D2; §5 |
| FR-3 | §1 original/widgets, original/panel; §1 pseudocode BrandHeader; §3; §4 D2; §5 |
| FR-4 | §1 original/widgets, widgets; §4 D3, D4, D6; §5 |
| FR-5 | §1 widgets, screens/panel; §1 pseudocode TechPanelHeader; §3; §4 D2, D6; §5 |
| FR-6 | §1 widgets, screens/panel; §1 pseudocode and box; §3; §4 D5, D6; §5 |
| FR-7 | §1 original/panel, compuerta; §1 pseudocode title line; §3; §4 D3; §5 |

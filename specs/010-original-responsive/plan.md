# 010 — Responsive Original style · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

Read 2026-11-20 from the code at `ed29c73` (009 and 008 built). `Shell` (`lib/main.dart`) takes
`screens`, `top`, `nav` and `sized`; `sized: true` (Tech) puts the 88 px `TermNav(axis: vertical)` on the
left from medium up, `sized: false` (Original) wraps the whole `Scaffold` in a 480 px `ConstrainedBox`.
The `IndexedStack` carries one `GlobalKey` (009 plan D5), so the screens' state moves when the tree
changes shape. `lib/layout.dart` holds `SizeClass`, `sizeClassOf`, `sizeClass`, `maxContentWidth`,
`ScreenBody` (fixed padding 16/14/12, optional `maxWidth`), `TwoColumns` (fixed gap 16) and `FitChart`.
`ClickDetector` (`lib/widgets.dart`) is a `MouseRegion` around an opaque `GestureDetector`. Each Original
screen (`lib/original/`) is a `SingleChildScrollView` with padding 20/22/20/12 (Panel 20/16/20/12) over
a `Column(spacing: 12)`; its painted charts are full-width: `AxisChart` 106 high, `Sparkline` 64 high,
`GateArm` 116 high with fixed geometry. Bare `GestureDetector`s in the Original: `PillSegmented`'s
segments, `StatusPill`, the Panel "Detalle" link, Conexión's `_EditLink`, the editor's "‹ Conexión".
Its `_FieldRow` has no `onSubmitted`.

**Built on 008 D12** (spec D2): `387e9cb` removed "Transporte" and "Ruta" from `lib/original/conexion.dart`
and `lib/screens/conexion.dart`, with the `transport` and `path` controllers; SERVIDOR is
`_FieldRow('Broker')`, `_FieldRow('Puerto')`, `_FieldRow('Client ID')`, and `connect()` calls
`store.connectWith(broker, port, clientId)`. Rebased onto it 2026-11-20.

Rows below that name a decision follow the owner's answer (spec D7–D11, each the recommended option).

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/layout.dart` | `ScreenBody` gains `padding` (default today's 16/14/12, so Tech is untouched); `TwoColumns` gains `spacing` (default 16); new pure `double growFactor(double width, double reference)` = `clamp(width / reference, 1, 1.5)`, with `FitChart.maxScale` as its cap | FR-2.a, FR-2.d–f, FR-3, FR-4.b |
| `lib/main.dart` | `Shell(sized:)` becomes `Shell(rail:)`: an optional `Widget Function(int, ValueChanged<int>)`; from medium up the rail replaces `nav`, else `nav` at the bottom. The 480 px branch and `sized` go (spec D1). `ClimaApp` passes `_techRail` (today's `TermNav(axis: vertical)`) or `_originalRail` (spec D7). No `rail` → the bottom bar at every width (001's direct `Shell` tests) | FR-1.a–c, FR-1.e, FR-2.a–c |
| `lib/original/theme.dart` | `navigationRailTheme` in `originalTheme()`: white background, `indicatorColor: O.okSoft`, the bar's label styles (11/700 `O.primary` selected, 11/500 `O.muted`) and icon theme (20, `O.primary` / `O.muted`), `labelType: all` | FR-2.c |
| `lib/original/panel.dart`, `historial.dart`, `compuerta.dart`, `conexion.dart` | `SingleChildScrollView` → `ScreenBody(padding: _oPad)`; the cards in `TwoColumns(spacing: 12)` per §3 | FR-2.a, FR-2.d–f, FR-3.a–e |
| `lib/original/topicos.dart` | Scroll view → `ScreenBody(maxWidth: 720, padding: 20/8/20/16)`; the bottom bar's `Column` inside `Center(SizedBox(width: min(720, w − 40)))` from medium up | FR-3.f, FR-3.g |
| `lib/original/widgets.dart` | `AxisChart` and `Sparkline`: from medium up a `LayoutBuilder` sets the height to base × `growFactor(width, ref)` (refs 288 for the plot, 314 for the sparkline; spec D9); `GateArm`: from medium up `Center(SizedBox(width: min(w, 360)))` (spec D5); `PillSegmented` segments and `StatusPill` → `ClickDetector` | FR-4.a–c, FR-5.a |
| `lib/original/panel.dart`, `conexion.dart`, `topicos.dart` | "Detalle", `_EditLink`, "‹ Conexión" → `ClickDetector` (semantics wrappers stay); `_FieldRow` takes `onSubmit`, Broker / Puerto / Client ID call `connect` only while disconnected | FR-5.a–c |
| `test/shell_test.dart`, `test/responsive_shell_test.dart` | The two 480 px tests deleted (spec D3), in T03 | — |
| `test/original_responsive_shell_test.dart` (new) | Original shell at 390, 599, 600, 768, 899, 900, 1280, 1920; every target platform; resize sweep; style switch at 1280 | FR-1, FR-2 |
| `test/original_responsive_screens_test.dart` (new) | The four Original screens and the editor at 390, 768, 1280, 1920; chart heights; barrier width; text size; 130 % sweep | FR-3, FR-4 |
| `test/original_pointer_keys_test.dart` (new) | Cursor and Enter in the Original style | FR-5 |

### Pseudocode

```
Shell(screens, top?, nav, rail?)
  stack = IndexedStack(key: _stack, ...)                   // 009 plan D5 key, unchanged
  side  = rail != null && sizeClass(context) != compact
  Scaffold(
    body: SafeArea(side
      ? Row(stretch, [rail(index, goTo), Expanded(Column([top?, Expanded(stack)]))])   // see D2
      : Column([top?, Expanded(stack)])),
    bottomNavigationBar: side ? null : nav(index, goTo))

_originalRail(index, goTo)                                  // spec D7
  DecoratedBox(border right 1 px O.border,
    NavigationRail(selectedIndex: index, onDestinationSelected: goTo, labelType: all,
      destinations: the bar's four icons and labels))       // theme from originalTheme()

growFactor(width, ref) = clamp(width / ref, 1, FitChart.maxScale)

AxisChart.build                                             // Sparkline the same with 64 / 314
  compact → SizedBox(height: 106, ...)                      // today
  else    → LayoutBuilder(c → plot = c.maxWidth − 30; SizedBox(height: 106 × growFactor(plot, 288), ...))
```

Tech's layout keeps its exact tree: `_techRail` returns the same `TermNav(axis: vertical)`, and with a
`top` slot the Tech rail sits under the top bar as today (D2).

## 2. Data model

None. Nothing is stored; the layout follows the window width at every frame (009 plan §2).

## 3. Surface

### Shell (Original)

| Class | Tabs | Content |
|---|---|---|
| compact (< 600) | `NavigationBar` at the bottom (007) | fluid, 20 px gutters |
| medium (600–899) | 80 px rail on the left, full height (spec D7) | one column, max 720, centred right of the rail |
| expanded (≥ 900) | same rail | two columns (gap 12), max 1200, centred right of the rail |

### Screens at expanded (compact and medium: one column, today's order)

| Screen | `top` | `left` | `right` | `bottom` |
|---|---|---|---|---|
| Panel | header row (tile, "ClimaNet", status pill); "Panel en vivo" + "Actualizado …" | Temperatura hero; Humedad / Distancia pair | Compuerta card; "Estilo" card | — |
| Historial | title + subtitle; range `PillSegmented`; the two count tiles | Temperatura chart card | Humedad chart card | — |
| Compuerta | title + subtitle | "Estado actual" card (barrier); mode card | "Distancia de apertura" card; "Actividad reciente" + list | — |
| Conexión | title + subtitle | connection card; SERVIDOR (Broker, Puerto, Client ID) | TÓPICOS (spec D8) | — |
| Topic editor | one column, max 720 (spec D10); bottom bar full width, content 720 | | | |

### Sizes per class

| Element | compact | medium | expanded |
|---|---|---|---|
| History chart height | 106 | 106 × growFactor(plot, 288), ≤ 159 | same |
| Sparkline height | 64 | 64 × growFactor(w, 314), ≤ 96 | same |
| Barrier scene | card width (318 at 390) | ≤ 360, centred | ≤ 360, centred |
| All other text and drawings | 007 sizes | same | same |

Worked widths: at 768 the medium column is 648, a history plot 648 − 32 − 30 = 586 → 1.5× (159 px);
at 900 a column is 384, the plot 322 → 1.12× (119 px); at 1280 a column is 572, the plot 510 → 1.5×.

## 4. Technical decisions

- **D1 — Reuse 009's machinery; add parameters, not copies.** `ScreenBody.padding`, `TwoColumns.spacing` and `growFactor` are the only additions to `layout.dart`; the Original screens use the same `sizeClass`, caps and column split as Tech, so a change to a breakpoint moves both looks. *Discarded:* an `original/layout.dart` with its own body and columns (two copies of one rule, 007 D1 keeps only the look per style). (FR-1, FR-2, FR-3)
- **D2 — `Shell(rail:)` replaces `Shell(sized:)`.** The Shell stays ignorant of styles (009 plan D8); the only per-style difference left is which rail it draws. The Original has no top bar, so its rail runs the full height; Tech keeps its rail under the top bar (009 FR-2.b) by keeping today's `Column([top, Row(rail, stack)])` when `top` is set. Same `GlobalKey` on the stack, so FR-1.d needs no new code. *Discarded:* keeping `sized` and adding `originalRail` beside it (a flag whose only remaining value is true). (FR-1.c–e, FR-2.b)
- **D3 — Material `NavigationRail` for the Original rail (spec D7).** The Original already uses Material's `NavigationBar` with a theme; the rail is its side-mounted counterpart, themed from the same tokens, with Material's semantics and 44 px+ targets for free. *Discarded:* a hand-drawn rail (Tech draws its own because its look is not Material; the Original's is). (FR-2.b–c)
- **D4 — Chart height from the chart's own width, not the class.** `LayoutBuilder` inside `AxisChart` / `Sparkline` reads the width they actually get, so a medium column and an expanded column both land on the right height; the class only switches growth on (compact stays 106 / 64, FR-4.a). Same cap constant as Tech's `FitChart` (009 D6). (FR-4.a–b)
- **D5 — The editor's bottom bar keeps a full-width white band.** It is a sticky footer; capping the band would leave background showing under the column's sides. Only its contents take the 720 px width, so buttons line up with the cards. (FR-3.g)
- **D6 — Cursor through `ClickDetector`.** The Original's five bare detectors become the widget Tech already uses (009 T10); ~~Material buttons, the slider and `NavigationBar` / `NavigationRail` already set the click cursor.~~ Found in T10: in Flutter 3.44 Material buttons and the bar/rail ink default to `adaptiveClickable` (the hand on the web only), so `originalTheme()` sets `WidgetStateMouseCursor.clickable` on its text, filled and outlined button themes, each rail tab's icon and label sit in a click `MouseRegion`, and a see-through click region lies over the compact `NavigationBar` (an outer region loses to the ink's inner one). The Original importing `ClickDetector` from `lib/widgets.dart` mixes no tokens (007 D2). (FR-5.a)

## 5. Test strategy

As 009 plan §5: tests set `tester.view.physicalSize` and `devicePixelRatio = 1` (reset in `tearDown`),
pump the full `ClimaApp` with a prepared store in `AppStyle.original` (reusing `pumpApp(…, style:)` from
`test/responsive_shell_test.dart`), compare rects of card titles (`find.text('Temperatura')`, …), and
expect `tester.takeException()` to be null after each pump. Sizes: 390×844, 768×1024, 1280×800,
1920×1080, plus 599/600 and 899/900. Text-size rows load the bundled fonts with `FontLoader` (009 T09:
the test font overstates widths). Names cite `010 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | Original at 599 / Then `NavigationBar`; 600 / Then `NavigationRail`; 899 / Then one column; 900 / Then two | state |
| FR-1.b | For each `TargetPlatform`: Original at 390, 768, 1280 / Then the same nav type and card rects | state |
| FR-1.c | Original at 390 / When resized to 768, 1280, 1920 / Then each pump shows that class's shell and placement | event |
| FR-1.d | Original, Conexión Broker `b.example.com`, Historial on "7 días", editor open with an edit / When 390 → 768 → 1280 → 1920 → 390 / Then tab, field, range and edit kept | event |
| FR-1.e | Tech at 1280 on Compuerta / When Original picked / Then `NavigationRail`, two columns, Compuerta selected; back to Tech / Then `TermNav` vertical, Compuerta | event |
| FR-2.a | Original at 390 / Then `NavigationBar` at the bottom, connection card width 390 − 40; at 600 / Then no `NavigationBar` | both sides |
| FR-2.b | Original at 768 and 1920 / Then `NavigationRail` at x = 0, top = 0, height = window; no `NavigationBar`; at 599 / Then no rail | both sides |
| FR-2.c | Original at 768, tab 2 / Then the rail shows the bar's four labels, icon above label, `selectedIndex` 2 with the `O.okSoft` indicator | both sides |
| FR-2.d | Original at 899 / Then content width = min(720, 899 − 80 − 40), centred right of the rail; at 390 / Then fluid | both sides |
| FR-2.e | Original at 1920 / Then content width 1200, centred right of the rail; at 1280 / Then 1280 − 80 − 40 | both sides |
| FR-2.f | Original at 1920, Conexión / When a mouse scroll at x = 1880 / Then the screen scrolled | state |
| FR-3.a | Original at 390 and 768, each screen / Then card titles top to bottom in today's order, all the same x | both sides |
| FR-3.b | 1280 Panel / Then the hero and the Compuerta card share a top, Compuerta right; Humedad under the hero; "Estilo" under Compuerta; header across; at 768 / Then one column | both sides |
| FR-3.c | 1280 Historial / Then the two chart cards side by side; range and tiles above both, as wide as both | both sides |
| FR-3.d | 1280 Compuerta / Then "Estado actual" and "Distancia de apertura" share a top; mode card under the first, "Actividad reciente" under the second | both sides |
| FR-3.e | 1280 Conexión / Then the connection card and "TÓPICOS" share a top; "SERVIDOR" under the card; no "Transporte", no "Ruta" | both sides |
| FR-3.f | 1920 editor / Then content ≤ 720, centred; 390 / Then 390 − 40 | both sides |
| FR-3.g | 1920 editor / Then the bottom bar spans 1920; "Guardar y resuscribir"'s right edge = the column's right edge; 390 / Then the bar's content spans 390 − 40 | both sides |
| FR-4.a | 390 Historial and Panel / Then chart 106 high, sparkline 64 high | both sides |
| FR-4.b | 768 / Then chart height 159, sparkline 96; 900 / Then chart height = 106 × plot / 288 (between 106 and 159) | both sides |
| FR-4.c | 1280 Compuerta / Then the barrier scene ≤ 360 wide, centred in its card; 390 / Then the card's width | both sides |
| FR-4.d | Original: "Panel en vivo", a card title and the temperature value have the same font size at 390 and 1920 | state |
| FR-4.e | `textScaler: 1.3`, real fonts, every Original screen and the editor at 390, 768, 1280, 1920 with readings, history and events / Then no exception | state |
| FR-5.a | Original, mouse over a range pill, the status pill, "Detalle", "Editar", "‹ Conexión", a rail tab / Then cursor `click`; over a title / Then `basic` | event |
| FR-5.b | Original, disconnected, Broker `b.example.com` / When Enter in Puerto / Then connect called with it; Puerto `abc` + Enter / Then "Puerto inválido", no connect | event |
| FR-5.c | Original, connected / When Enter in Broker / Then no connect or disconnect call | event |

Kept passing: every 009 test except the two D3 retires, every `original_*_test.dart` (they pump at
390, compact, unchanged), `style_test.dart`.

## 6. Build order

1. `layout.dart` parameters and `growFactor`; `Shell(rail:)` with the Original rail; retire the two 480 tests (T01–T03).
2. The four screens and the editor (T04–T08).
3. Resize sweep, text sizes, mouse and keyboard (T09, T10).
4. Screenshot pass for the owner (T11).

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 layout, main; §1 pseudocode Shell; §4 D1, D2; §5 |
| FR-2 | §1 layout, main, original/theme, screens; §3 Shell; §4 D2, D3; §5 |
| FR-3 | §1 screens, topicos; §3 Screens; §4 D1, D5; §5 |
| FR-4 | §1 layout, original/widgets; §3 Sizes; §4 D4; §5 |
| FR-5 | §1 original/widgets, panel, conexion, topicos; §4 D6; §5 |

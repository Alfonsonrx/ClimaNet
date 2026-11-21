# 009 — Responsive layout · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

Read 2026-11-20 from the code at `5f757e2` (007 built): `ClimaApp` (`lib/main.dart`) picks theme, screen
set, top slot and bottom bar from `store.settings.style` and hands them to `Shell(screens, top, nav)`;
`Shell` wraps a `Scaffold` in a 480 px `ConstrainedBox`, the top slot and an `IndexedStack` in a `Column`,
and `nav` (`TermNav` for Tech, a Material `NavigationBar` for Original) as `bottomNavigationBar`; a style
switch rebuilds the screen list in `didUpdateWidget` and keeps the tab. `TermNav` (`lib/widgets.dart`) is
a `Row` of four `_Hit`s, 64 high. Each Tech screen (`lib/screens/`) is a `SingleChildScrollView` with
padding 16 over a `Column(spacing: 16)` of a title block and `TermBox`es; charts and big numbers sit in a
`_fit` (`FittedBox(scaleDown)`), so they already shrink to fit and never grow. Conexión's terminal shows
`log.length - 10` onward. Tappable things go through `_Hit` except four bare `GestureDetector`s (the top
bar's indicator, the Panel's gate box link, a topic editor control, a Conexión control). Nothing in
`lib/` branches on the platform for layout.

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/layout.dart` (new) | `enum SizeClass { compact, medium, expanded }`; `SizeClass sizeClassOf(double width)` (pure: < 600, < 900, else); `SizeClass sizeClass(BuildContext c) => sizeClassOf(MediaQuery.sizeOf(c).width)`; `double? maxContentWidth(SizeClass)` (null / 720 / 1200); `ScreenBody(child)` (§1 pseudocode); `TwoColumns(top, left, right, bottom)`; `FitChart(child)` (§1 pseudocode) | FR-1.a–c, FR-2.a, FR-2.d–e, FR-2.g, FR-3, FR-4.a–b |
| `lib/widgets.dart` | `TermNav(axis:)`: `Axis.horizontal` today's bar; `Axis.vertical` the 88 px rail (items 64 high, glyph over label as in the bar, `C.navActive` fill and a 2 px `C.green` left bar on the current tab, 1 px `C.border` right line); `_Hit` wraps its detector in `MouseRegion(cursor: SystemMouseCursors.click)` | FR-2.b–c, FR-5.a |
| `lib/main.dart` | `Shell(…, sized: bool)`: Tech passes `sized: true`, Original `false`. `sized: false` → today's tree (480 px, `nav` at the bottom). `sized: true` → no 480 cap; compact: top slot, stack, `TermNav` at the bottom; medium/expanded: top slot full width over `Row(TermNav(axis: vertical), Expanded(stack))`. The `IndexedStack` gets one `GlobalKey`, so the screens' `State` moves with it when the tree changes shape | FR-1.c–d, FR-2.a–c, FR-2.f, FR-2.h |
| `lib/screens/panel.dart`, `historial.dart`, `compuerta.dart`, `conexion.dart` | `SingleChildScrollView` → `ScreenBody`; the boxes in `TwoColumns` per §3; Panel sparkline and Historial charts `_fit` → `FitChart`; Conexión terminal shows the newest `sizeClass == expanded ? 20 : 10` lines | FR-3.a–e, FR-4.a–b, FR-4.d |
| `lib/screens/topicos.dart` | Its scroll view → `ScreenBody` (max 720 at medium/expanded, fluid at compact) | FR-3.f |
| `lib/screens/conexion.dart` | `onSubmitted` on the broker, puerto, ~~ruta~~ (008 D12) and client_id fields → the button's handler while disconnected, nothing while connected or connecting | FR-5.b–c |
| `lib/top_bar.dart`, `lib/screens/panel.dart`, `topicos.dart`, `conexion.dart` | The four bare `GestureDetector`s get the same `MouseRegion` (or become `_Hit`, whichever keeps the widget's semantics) | FR-5.a |
| `lib/original/` | Untouched: Original keeps the 480 px column (spec D5) | FR-2.h |
| `test/layout_test.dart` | `sizeClassOf` at 0, 599, 600, 899, 900, 1920; `maxContentWidth`; `FitChart` scale at three widths | FR-1.a, FR-4.a–b |
| `test/responsive_shell_test.dart` | Shell at 390, 599, 600, 768, 899, 900, 1280, 1920; every target platform; resize sweep; Original | FR-1.b–d, FR-2 |
| `test/responsive_screens_test.dart` | The four screens and the topic editor at 390, 768, 1280, 1920; terminal lines; text scale 130 % | FR-3, FR-4.c–e |
| `test/pointer_keys_test.dart` | Cursor and Enter | FR-5 |

### Pseudocode

```
ScreenBody(child)                                  // every Tech screen's scroll view
  cls = sizeClass(context); max = maxContentWidth(cls)
  SingleChildScrollView(padding: 16 sides, 14 top, 12 bottom,         // spans the whole area: wheel works anywhere (FR-2.g)
    child: Center(child: ConstrainedBox(maxWidth: max ?? ∞, child)))  // FR-2.a, d, e

TwoColumns({top, left, right, bottom = []})
  sizeClass(context) != expanded → Column(spacing 16, [...top, ...left, ...right, ...bottom])   // today's order (FR-3.a)
  else → Column(spacing 16, [...top,
           Row(crossAxisAlignment: start, spacing 16,
               [Expanded(Column(spacing 16, left)), Expanded(Column(spacing 16, right))]),
           ...bottom])

FitChart(child)                                    // replaces _fit for the drawings of FR-4.a–b
  compact            → FittedBox(scaleDown)        // today's behaviour
  medium | expanded  → LayoutBuilder: natural = the child's width at scale 1 (TextPainter on its text)
                       scale = min(maxWidth / natural, 1.5); Transform.scale via SizedBox(natural·scale) + FittedBox(contain)
```

Screen-level `State` (field controllers 002 plan D8, Historial's range, topic editor edits) lives above
`ScreenBody` and `TwoColumns`, so a class change only reparents boxes. Box-level `State` (a `Blink`) may
restart, which only resets an animation phase; a focused field may lose focus but keeps its text.

## 2. Data model

None. Nothing is stored; the layout follows the window width at every frame.

## 3. Surface

### Shell (Tech)

| Class | Top bar | Tabs | Content |
|---|---|---|---|
| compact (< 600) | full width, 44 high | `TermNav` horizontal at the bottom (001) | fluid, 16 px gutters |
| medium (600–899) | full width | 88 px rail on the left, under the top bar | one column, max 720, centred right of the rail |
| expanded (≥ 900) | full width | same rail | two columns (gap 16), max 1200, centred right of the rail |

Original (007): today's 480 px column and `NavigationBar` at every width.

### Screens at expanded (compact and medium: one column, today's order)

| Screen | `top` | `left` | `right` | `bottom` |
|---|---|---|---|---|
| Panel | title block + "rx … · msg #…" | [01] TEMPERATURA; [02]/[03] row | [04] COMPUERTA; [05] RX_LOG; [06] ESTILO | — |
| Historial | title block + counts; range `Segmented` | [TEMP] | [HUM] | [RESUMEN] |
| Compuerta | title block | [SERVO] estado; [MODO] | [UMBRAL]; [EVENTOS] | — |
| Conexión | title block | [ESTADO]; [CONFIG] | [TERMINAL] (20 lines) | — |
| Topic editor | one column (FR-3.f) | | | |

### Sizes per class

| Element | compact | medium | expanded |
|---|---|---|---|
| History charts, Panel sparkline | 005/003 size, shrink to fit | fit box width, ≤ 1.5× | fit box width, ≤ 1.5× |
| All other text (hero numbers included) | 001–007 sizes | same | same |
| [TERMINAL] lines | 10 | 10 | 20 |
| [05] RX_LOG lines | 3 (003) | 3 | 3 |
| Gate box [04] | in the column after [03] | same | top of the right column |

## 4. Technical decisions

- **D1 — The window width from `MediaQuery.sizeOf`, one pure function.** The Shell and every screen read
  the same `sizeClass`, so the rail and the columns always switch together, and `sizeClassOf` is unit-tested
  without widgets. *Discarded:* a `LayoutBuilder` per screen (the screen area is the window less the rail,
  so the two could disagree near a boundary; `LayoutBuilder` stays inside `FitChart`, where the box's own
  width is what matters); `NavigationRail` (Material look; the terminal style draws its own bar). (FR-1, FR-2)
- **D2 — No platform checks in layout code.** `kIsWeb`, `Platform.*` and `defaultTargetPlatform` never
  appear in `layout.dart`, `main.dart`'s shell or the screens; the target-platform test (FR-1.b) pumps the
  same widths with `debugDefaultTargetPlatformOverride` set to each platform and compares. (FR-1.b)
- **D3 — `ScreenBody` puts the cap inside the scroll view.** Capping the `IndexedStack` instead would
  leave the empty sides unscrollable with a mouse wheel and put the scrollbar mid-window. (FR-2.d–g)
- **D4 — One `TwoColumns` widget for four screens.** The same split four times; its narrow branch is
  today's `Column`, so a phone runs the same layout code as before. (FR-3)
- **D5 — A `GlobalKey` on the `IndexedStack`.** The Shell's tree changes shape across a boundary (the
  bottom bar leaves, a `Row` appears); the key moves the stack and its screens instead of rebuilding them,
  which keeps the tab and the screens' state (FR-1.d, 001 FR-2.d). 007's `didUpdateWidget` swap stays. (FR-1.d)
- **D6 — `FitChart` measures the text once per layout.** The charts are monospaced text of known rows,
  so a `TextPainter` gives their natural width cheaply; scaling by `FittedBox(contain)` inside a box of
  `natural × scale` caps the growth at 1.5× without a second font-size code path. (FR-4.a–b)
- **D7 — The cursor lives in `_Hit`.** Almost every tappable goes through it; the four that don't get the
  same one-line wrapper. *Discarded:* a theme-level cursor (Flutter has none for `GestureDetector`). (FR-5.a)
- **D8 — `Shell(sized:)` instead of a style check inside the Shell.** `ClimaApp` already decides
  everything per style; one flag keeps the Shell ignorant of styles, as 007 left it. (FR-2.h)

## 5. Test strategy

Widget tests set `tester.view.physicalSize` and `devicePixelRatio = 1` (reset in `tearDown`), pump the
full `ClimaApp` with a prepared store (as `test/shell_test.dart` and `test/style_test.dart` do), and
compare box positions with `tester.getRect(find.text('[01] TEMPERATURA'))` and friends. Sizes: 390×844,
768×1024, 1280×800, 1920×1080, plus 599/600 and 899/900 for the boundaries. Overflow is caught by
`tester.takeException()` being null after each pump. The cursor test hovers with a mouse `TestGesture`
and reads `RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)`. Names cite `009 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | `sizeClassOf(599)` compact, `600` medium, `899` medium, `900` expanded, `1920` expanded | positive |
| FR-1.b | For each `TargetPlatform` and the default: 390, 768, 1280 / Then the same class, rail/bar and box rects | both sides |
| FR-1.c | Pumped at 390 / When resized to 768, 1280, 1920 / Then each pump shows that class's shell and placement | event |
| FR-1.d | Conexión, broker field `b.example.com`, Historial on 7D, topic editor open with an edit / When resized 390 → 768 → 1280 → 1920 → 390 / Then tab, field, range and editor edit kept | event |
| FR-2.a | 390 / Then horizontal `TermNav` at the bottom; [CONFIG] box width = 390 − 32 | both sides |
| FR-2.b | 768 and 1280 / Then vertical `TermNav` left, under the top bar; no horizontal one; 599 / Then horizontal | both sides |
| FR-2.c | 768, tab 2 / Then the COMPUERTA rail item has `C.navActive`, a green 2 px left bar, glyph above label | both sides |
| FR-2.d | 899 / Then content width = min(720, 899 − 88 − 32), centred right of the rail | both sides |
| FR-2.e | 1920 / Then content width 1200, centred right of the rail; 1280 / Then 1280 − 88 − 32 | both sides |
| FR-2.f | 390, 768, 1920 / Then the top bar's width = window width | positive |
| FR-2.g | 1920, Conexión / When a mouse scroll at x = 1880 / Then the screen scrolled | event |
| FR-2.h | Style Original at 1920 / Then 480 px column and `NavigationBar`; style Tech / Then the rail | both sides |
| FR-3.a | 390 and 768, each screen / Then legends top to bottom in today's order, all the same x | both sides |
| FR-3.b | 1280 Panel / Then [01] and [04] share a top, [04] right of [01]; [02] under [01]; [05], [06] under [04] | both sides |
| FR-3.c | 1280 Historial / Then [TEMP] and [HUM] side by side, [RESUMEN] under both and as wide as both | both sides |
| FR-3.d | 1280 Compuerta / Then [SERVO] and [UMBRAL] side by side, [MODO] under [SERVO], [EVENTOS] under [UMBRAL] | both sides |
| FR-3.e | 1280 Conexión / Then [ESTADO] and [TERMINAL] side by side, [CONFIG] under [ESTADO] | both sides |
| FR-3.f | 1920, topic editor / Then content ≤ 720 wide, centred; 390 / Then 390 − 32 | both sides |
| FR-4.a | 390 Historial / Then the chart's scale ≤ 1 and fits the box | state |
| FR-4.b | 768 / Then chart scale > 1, ≤ 1.5, chart width ≤ box width; 1920 / Then scale = 1.5 | state |
| FR-4.c | A Conexión label's and a hero value's font size at 390 = at 1920 | positive |
| FR-4.d | 60 log lines; 1280 / Then 20 shown, newest last; 768 / Then 10 | both sides |
| FR-4.e | `textScaler: 1.3`, every Tech screen at 390, 768, 1280, 1920 / Then no exception (no overflow) | state |
| FR-5.a | Mouse over "[ CONECTAR ]", a tab, a `Segmented` option, the top bar indicator, the Panel gate link / Then cursor `click`; over a title / Then `basic` | event |
| FR-5.b | Disconnected, broker `b.example.com` / When Enter in puerto / Then connect called with b.example.com; port `abc` + Enter / Then "Puerto inválido", no connect | event |
| FR-5.c | Connected / When Enter in broker / Then no connect or disconnect call | state |

## 6. Build order

1. `layout.dart` basics; vertical `TermNav`; the Shell per class (T01–T03).
2. The four screens and the topic editor (T04–T07).
3. Resize sweep, text scale, mouse and keyboard (T08–T10).
4. Visual pass and screenshots (T11). Then 008 T11 (local-network release; superseded by 008 D12).

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 layout, main; §4 D1, D2, D5; §5 |
| FR-2 | §1 layout, widgets, main; §3 Shell; §4 D1, D3, D8; §5 |
| FR-3 | §1 layout, screens, topicos; §3 Screens; §4 D4; §5 |
| FR-4 | §1 layout, screens; §3 Sizes; §4 D6; §5 |
| FR-5 | §1 widgets, the four detectors, conexion; §4 D7; §5 |

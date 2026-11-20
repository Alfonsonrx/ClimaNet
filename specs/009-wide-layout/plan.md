# 009 — Wide layout · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

Read 2026-11-20 from the code at `d7294fe`: `Shell` (`lib/main.dart`) wraps a `Scaffold` in a 480 px
`ConstrainedBox`, the top bar and an `IndexedStack` in a `Column`, and `TermNav` (`lib/widgets.dart`,
a `Row` of four `_Hit`s, 64 high) as `bottomNavigationBar`. Each screen is a `SingleChildScrollView` over a
`Column(spacing: 16)` of a title block and `TermBox`es. Tappable things go through `_Hit`
(`lib/widgets.dart`) except four bare `GestureDetector`s: the top bar's indicator, the Panel's gate box
link, a topic editor control and a Conexión control.

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/widgets.dart` | `const wideFrom = 900.0`; `bool isWide(BuildContext c) => MediaQuery.sizeOf(c).width >= wideFrom`; `TermNav(axis:)` — `Axis.horizontal` today's bar, `Axis.vertical` the 180 px column (glyph + label on one row, 44 high, `C.navActive` fill and a 2 px `C.green` left bar on the current tab, 1 px `C.border` right line); `TwoColumns(top, left, right, bottom)` (§3); `_Hit` wraps its detector in `MouseRegion(cursor: SystemMouseCursors.click)` | FR-1.a, FR-1.f, FR-2, FR-3.a |
| `lib/main.dart` | `Shell.build`: narrow → today's tree; wide → top bar full width, then `Row(TermNav(vertical), Expanded(Center(ConstrainedBox(maxWidth: 960, IndexedStack))))`; the `IndexedStack` has one `GlobalKey` so its children's `State` survives the switch; `WHERE style is Original` (007) → narrow tree at any width | FR-1 |
| `lib/screens/panel.dart`, `historial.dart`, `compuerta.dart`, `conexion.dart` | The body becomes `TwoColumns(top: …, left: […], right: […], bottom: …)` with the boxes of spec FR-2; nothing else changes | FR-2.a–d, FR-2.f |
| `lib/screens/topicos.dart` | Body inside `Center(ConstrainedBox(maxWidth: 480))` | FR-2.e |
| `lib/top_bar.dart`, `lib/screens/panel.dart`, `topicos.dart`, `conexion.dart` | The four bare `GestureDetector`s get the same `MouseRegion` (or become `_Hit`, whichever keeps the widget's semantics) | FR-3.a |
| `lib/screens/conexion.dart` | `onSubmitted` on the broker, puerto, ruta and client_id fields → the button's handler while disconnected, nothing while connected or connecting | FR-3.b–c |
| `test/wide_shell_test.dart`, `test/wide_screens_test.dart`, `test/pointer_keys_test.dart` | §5 | all |

### `TwoColumns` (pseudocode)

```
TwoColumns({top: List<Widget>, left: List<Widget>, right: List<Widget>, bottom: List<Widget> = []})
  wide = isWide(context)
  narrow → Column(spacing 16, [...top, ...left, ...right, ...bottom])          // today's order (spec D2)
  wide   → Column(spacing 16, [...top,
              Row(crossAxisAlignment: start, spacing 16,
                  [Expanded(Column(spacing 16, left)), Expanded(Column(spacing 16, right))]),
              ...bottom])
```

Children are the same widget objects in both branches; screen-level `State` (controllers, selected
range) lives above `TwoColumns` and is untouched (002 plan D8). Box-level `State` (a `Blink`) may restart
when the tree changes shape, which only resets an animation phase.

## 2. Data model

None. Nothing is stored; the layout follows the window width at every frame.

## 3. Surface

| Screen | `top` | `left` | `right` | `bottom` |
|---|---|---|---|---|
| Panel | title block + "rx … · msg #…" | [01] TEMPERATURA; [02]/[03] row | [04] COMPUERTA; [05] RX_LOG (+ 007's [06] ESTILO if built) | — |
| Historial | title block + counts; range `Segmented` | [TEMP] | [HUM] | [RESUMEN] |
| Compuerta | title block | [SERVO] estado; [MODO] | [UMBRAL]; [EVENTOS] | — |
| Conexión | title block | [ESTADO]; [CONFIG] | [TERMINAL] | — |

Wide shell: top bar (44 high, full width, 1 px `C.border` bottom line) over a row of the 180 px tab
column (full remaining height, `C.bg`) and the screen area (`C.bg`; content up to 960 px, centred, the
screens' own 16 px padding). Narrow shell: unchanged (001 plan §3).

## 4. Technical decisions

- **D1 — Window width from `MediaQuery`, one constant.** The Shell and the screens read the same `isWide`,
  so the tab column and the two columns always switch together. *Discarded:* a `LayoutBuilder` per screen
  (the screen area's width differs from the window's by the column, so the two could disagree near the
  breakpoint); `NavigationRail` (Material look; the terminal style draws its own bar). (FR-1, FR-2)
- **D2 — One `TwoColumns` widget for four screens.** The same split four times; the narrow branch is
  today's `Column`, so a phone runs the same layout code as before. (FR-2)
- **D3 — A `GlobalKey` on the `IndexedStack`.** The Shell's tree changes shape across the breakpoint
  (the bottom bar leaves, a `Row` appears); the key moves the stack and its screens instead of rebuilding
  them, which keeps the tab and field contents (spec FR-1.e, 001 FR-2.d). (FR-1.e)
- **D4 — The cursor lives in `_Hit`.** Almost every tappable goes through it; the four that don't get the
  same one-line wrapper. *Discarded:* a theme-level cursor (Flutter has none for `GestureDetector`). (FR-3.a)

## 5. Test strategy

Widget tests set `tester.view.physicalSize` and `devicePixelRatio = 1` (reset in `tearDown`), pump the
full `ClimaApp` with a prepared store (as `test/shell_test.dart` does), and compare box positions with
`tester.getTopLeft(find.text('[01] TEMPERATURA'))` and friends. The cursor test hovers with a mouse
`TestGesture` and reads `RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)`. Names cite
`009 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | 1280×800 / Then `TermNav` vertical left of the screen area; no horizontal `TermNav` | both sides |
| FR-1.b | 1280×800 / Then the top bar's width = 1280 | both sides |
| FR-1.c | 1920×1080 / Then the screen content ≤ 960 wide, its centre at the centre of the area right of the column | both sides |
| FR-1.d | 899×800 / Then content 480 wide, centred, horizontal `TermNav` at the bottom; 390×844 / same | both sides |
| FR-1.e | Conexión, broker field typed `b.example.com`, Historial on 7D / When resized 1280 → 800 → 1280 / Then tab Conexión, field `b.example.com`, Historial on 7D | event |
| FR-1.f | 1280×800, tab 2 / Then COMPUERTA row has `C.navActive` and a green left bar, glyph and label on one row | both sides |
| FR-1.g | Style Original (007), 1280×800 / Then 480 column and its bottom bar (only if 007 is built and Q3 = keep) | both sides |
| FR-2.a | 1280×800 Panel / Then [01] and [04] at the same top, [04] right of [01]; [05] under [04]; [02] under [01] | both sides |
| FR-2.b | Historial / Then [TEMP] and [HUM] side by side, [RESUMEN] under both and as wide as both | both sides |
| FR-2.c | Compuerta / Then [SERVO] and [UMBRAL] side by side, [MODO] under [SERVO], [EVENTOS] under [UMBRAL] | both sides |
| FR-2.d | Conexión / Then [ESTADO] and [TERMINAL] side by side, [CONFIG] under [ESTADO] | both sides |
| FR-2.e | 1280×800, topic editor open / Then its content ≤ 480 wide, centred | both sides |
| FR-2.f | 390×844, each screen / Then legends top to bottom in today's order | both sides |
| FR-3.a | Mouse over "[ CONECTAR ]", a tab, a `Segmented` option, the top bar indicator, the Panel gate link / Then cursor `click`; over a title / Then `basic` | event |
| FR-3.b | Disconnected, broker `b.example.com` / When Enter in puerto / Then connect called with b.example.com; port `abc` + Enter / Then "Puerto inválido", no connect | event |
| FR-3.c | Connected / When Enter in broker / Then no connect or disconnect call | state |

## 6. Build order

1. `isWide`, vertical `TermNav`, Shell (T01).
2. `TwoColumns` and the four screens, the topic editor (T02–T05).
3. Resize keeps state (T06); mouse and keyboard (T07).
4. Visual pass (T08).

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 widgets, main; §3 wide shell; §4 D1, D3; §5 |
| FR-2 | §1 widgets, screens, topicos; §3 table; §4 D2; §5 |
| FR-3 | §1 widgets, the four detectors, conexion; §4 D4; §5 |

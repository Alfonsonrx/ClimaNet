# 001 — Foundation · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

Revised 2026-11-19 to the *Tech / ASCII* style (spec D5). Round 1 built the original style; its code
is at the git tag `original-style`. Later specs add to these files; they don't redefine anything here.

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/main.dart` | `main()`, `ClimaApp(screens:)` (MaterialApp `title: 'ClimaNet'`, `appTheme()`), `Shell` | FR-1.a, FR-2, FR-3.a–b |
| `lib/theme.dart` | `abstract final class C` (§2 colours), text-style helper `mono()`, `ThemeData appTheme()` | FR-1.d, NFR Look |
| `lib/format.dart` | `thousands(int)`, `hhmm(DateTime)`, `hhmmss(DateTime)`, `dec1(double?)`, `dash` (`--`), `clockDash` (`--:--:--`), `weekdayEs(DateTime)` | FR-4 |
| `lib/widgets.dart` | `TermBox`, `Segmented<T>`, `TermButton`, `Blink`, `TitleBlock`, `TermNav` | FR-2.e, FR-3.c, FR-5, FR-6 |
| `assets/fonts/` | Static TTFs: JetBrainsMono Regular 400, Medium 500, Bold 700 + `OFL-JetBrainsMono.txt` | FR-1.d |
| `pubspec.yaml` | `fonts:` block, one family | FR-1.d |
| `android/app/src/main/AndroidManifest.xml` | `android:label="ClimaNet"`, `INTERNET` permission | FR-1.b |
| `test/format_test.dart`, `test/widgets_test.dart`, `test/shell_test.dart` | §5 | all |

### Shell (pseudocode)

```
Shell(screens: (goTo) → [Panel, Historial, Compuerta, Conexión],   // placeholders until 002–005
      top: (index, goTo) → Widget?)                                 // 002's top bar (needs goTo for its link); null in 001's tests
  state: index = 0
  body: Center(ConstrainedBox(maxWidth 480,
          Column[ top?(index, goTo), Expanded(IndexedStack(index, screens(goTo))) ]))
  bottom: TermNav(index, onTap: goTo)
  goTo(i) → setState(index = i)
```

Screens receive `goTo` in their constructor; each screen wraps its body in a `SingleChildScrollView`
(FR-3.b) and listens to the store itself (002 plan D1). `IndexedStack` keeps every screen's state
alive (FR-2.d).

### Shared widgets

| Widget | Look (from the artboards) |
|---|---|
| `TermBox({legend, legendColor = C.green, fill, padding, child})` | 1 px `C.border`, radius 2, optional fill (`C.panel` for logs and stats); legend 11/700, letter-spacing 0.88, drawn over the top border at left 10 with 6 px side padding on `C.bg`; content padding 16 top / 12–14 sides / 10–12 bottom |
| `Segmented<T>({options, selected, onChanged, labelOf})` | 1 px `C.border2` outline, radius 2, segments split by 1 px `C.border2`, 42 high inside a 44 hit area; selected `C.green` fill with `C.bg` text, others transparent with `C.muted`; 12/700, letter-spacing 0.72; `labelOf(option, selected)` lets 005 bracket the selected label; `onChanged == null` → disabled at 50 % opacity; each segment a focusable button in `Semantics(button, selected)` that Enter/Space activates |
| `TermButton({label, onPressed, filled = false, color = C.green})` | 44 high, radius 2, 1 px border in `color`; outline: transparent fill, `color` text; filled: `color` fill, `C.bg` text; 12/700, letter-spacing 0.72; disabled at 50 % opacity |
| `Blink({child, period})` | toggles its child's visibility every `period`; steady when `MediaQuery.disableAnimations` is true |
| `TitleBlock({comment, title})` | `// comment` 11 `C.muted`; title 22/700, letter-spacing −0.22, followed by a `C.green` "_" in `Blink(0.5 s)`; 2 px gap |
| `TermNav({index, onTap})` | 64 high, 1 px `C.border` top line, 4 equal cells: text glyph 13 over label 10 (letter-spacing 0.8); current cell: 2 px `C.green` top line, `C.navActive` fill, `C.green` 700; others `C.muted` 500; each cell a button in `Semantics(button, selected, label)` |

## 2. Data model

None. The colour and type tokens every spec uses:

| Token | Value | Used for |
|---|---|---|
| bg | `#07100A` | screen ground, legend backing |
| panel | `#0B1610` | log, terminal, stats and input fills |
| navActive | `#0C1810` | current bottom-bar cell |
| border | `#1E3A25` | box outlines, top/bottom bar lines, dashed separators |
| border2 | `#2E5A39` | segmented outline, neutral buttons |
| text | `#D6F5D2` | primary text |
| muted | `#7FA68A` | comments, labels, axis text, inactive tabs |
| green | `#4ADE5A` | accent, online, selected segment, gate open, title cursor |
| amber | `#F5B841` | temperature, values in logs, "CIERRA" events |
| amberDim | `#5C4718` | temperature label chip border |
| cyan | `#5CC8F2` | humidity, "→" published lines |
| purple | `#B79CFF` | distance, opening distance |
| red | `#FF8A7A` | offline, failures, "! OBJETO CERCA" |

Type: JetBrains Mono only. Screen title 22/700 (−0.01 em); box legends 11/700 (+0.08 em); body 12;
small 11; nav 10; big temperature 54/700 (−0.04 em, unit 18/500 `C.muted`); box values 28/700
(−0.03 em); status 20/700; text charts 12–13 with line height 1.05–1.15. Radius 2 everywhere.
Screen padding 14 top / 16 sides / 12 bottom, 16 between blocks. Top bar 44 high (002), bottom bar 64.
The glyphs the charts use (`─│┌┐└┘├┤┬┴╞╡╥╧╩╫╬═║ ▁▂▃▄▅▆▇█ ░ ■ ● ◌ ¦ ← → Δ ·`) are all in JetBrains
Mono; `○` is not, so offline states use a red `●` (D9).

## 3. Surface

| Tab | Label | Glyph | Filled by |
|---|---|---|---|
| 0 | "PANEL" | `[■■]` | 003, 004 |
| 1 | "HISTORIAL" | `▂▄▆█` | 005 |
| 2 | "COMPUERTA" | `═╬═` | 004 |
| 3 | "CONEXIÓN" | `((•))` | 002 |

Placeholders show a `TitleBlock` with the tab's title (`PANEL_EN_VIVO`, `HISTORIAL`, `COMPUERTA`,
`CONEXIÓN_MQTT`) until its spec fills it.

## 4. Technical decisions

- **D1 — Material 3 with a themed `NavigationBar`.** Reversed by D8 (2026-11-19). It drew the original style's pill indicator; its 64×32 indicator vs the design's 56×30 was accepted. (FR-2.a)
- **D2 — Custom `PillSegmented`, not M3 `SegmentedButton`.** Still holds for the Tech look, now named `Segmented`: M3 draws rounded outlined segments with a check icon, not the design's filled block. (FR-5)
- **D3 — Fonts bundled as static TTFs.** *Discarded:* `google_fonts` (fetches at runtime, breaks offline and makes widget tests hit the network); variable TTFs (`fontWeight` does not drive the `wght` axis without `fontVariations` everywhere). Since D5 only JetBrains Mono ships; Inter and Space Grotesk are removed (they stay at the `original-style` tag). (FR-1.d)
- **D4 — Formatting by hand.** *Discarded:* `intl` — five tiny formats, one locale. (FR-4)
- **D5 — `goTo` passed to screens by constructor.** *Discarded:* go_router / named routes — four fixed tabs, no deep links. (FR-2.c)
- **D6 — `IndexedStack` keeps all four screens alive.** Four light screens; it gives FR-2.d for free. (FR-2.d)
- **D7 — Barrier icon drawn with `CustomPainter`.** Reversed by D5 of the spec: the Tech bar uses text glyphs, so `GateIcon` is removed. (FR-2.a)
- **D8 — Bottom bar is a custom `TermNav`, not `NavigationBar`.** The design marks the current tab with a 2 px top line and a filled cell; `NavigationBar` only draws a centred indicator. A `Row` of four buttons is shorter than theming around that. (FR-2.e)
- **D9 — Offline states use a red `●`, not `○`.** `○` is missing from JetBrains Mono and would fall back to another font; colour plus the label already says offline. (FR-1.d)
- **D10 — Text charts are `Text` widgets of block and box characters, not painters.** Monospaced glyphs are the design; building the strings in pure functions makes every chart testable as a string, and the later original style (spec D6) reuses the same series. (FR-1.d; used by 003–005)
- **D11 — `Blink` reads `MediaQuery.disableAnimations`.** Flutter maps Android's "remove animations" and Windows' "show animations" settings to it. (FR-6.b)

## 5. Test strategy

`format_test.dart` is pure; `widgets_test.dart` and `shell_test.dart` pump at 390×844. Test names
cite `001 FR-n.x`. Round 1 tests citing struck bullets (FR-1.c, FR-2.a, FR-4.d, FR-4.e) are retargeted
by T09–T12.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | Pump `ClimaApp` / Then `MaterialApp.title == 'ClimaNet'` | positive |
| FR-1.b | `AndroidManifest.xml` contains `android:label="ClimaNet"` — read in `shell_test` | positive |
| FR-1.d | `pubspec.yaml` declares only `JetBrainsMono` with 3 weights and the 3 files exist; theme `fontFamily == 'JetBrainsMono'`; the glyph list of §2 is in the font's cmap (checked by T09's *Made when*) | positive |
| FR-2.b | Pump Shell / Then placeholder `PANEL_EN_VIVO` visible | event |
| FR-2.c | Given a screen calls `goTo(3)` / Then the Conexión placeholder visible and cell 3 selected | event |
| FR-2.d | Given a stateful placeholder with a counter at 2 on tab 1 / When tab 0 then tab 1 / Then counter still 2 | event |
| FR-2.e | Pump Shell / Then 4 cells "PANEL", "HISTORIAL", "COMPUERTA", "CONEXIÓN", cell 0 selected (semantics) | positive |
| FR-3.a | Given window 1200 wide / Then body width 480, centred | both sides |
| FR-3.b | Given a screen 2000 px tall in 390×844 / When dragged / Then it scrolls | negative |
| FR-3.c | Pump Shell, `Segmented` and `TermButton` / Then `meetsGuideline(iOSTapTargetGuideline)` (44×44) | positive |
| FR-4.a | `thousands(999)=="999"`, `1204→"1.204"`, `120960→"120.960"` | positive |
| FR-4.b | `hhmm(9:05)=="09:05"`, `hhmmss(21:33:05)=="21:33:05"` | positive |
| FR-4.c | `dec1(24.64)=="24.6"`, `dec1(18)=="18.0"` | positive |
| FR-4.f | `weekdayEs` for Mon…Sun → lu…do | positive |
| FR-4.g | `dec1(null)=="--"`, `clockDash=="--:--:--"` | positive |
| FR-5.a | Tap "B" in A/B control / Then onChanged("B") | event |
| FR-5.b | `onChanged: null` / When tap "B" / Then nothing called, "A" still selected | state |
| FR-5.c | Semantics of "A" has `isButton` and `isSelected`; Tab then Space on "B" → onChanged("B") | positive |
| FR-6.a | Pump `TitleBlock` / Then "_" visible; after 0.5 s hidden; after 1 s visible | event |
| FR-6.b | Given `MediaQuery(disableAnimations: true)` / When 2 s pass / Then "_" always visible | state |

## 6. Build order

1. Fonts (T09), tokens and formats (T10).
2. Shared widgets (T11).
3. Shell with `TermNav` and the top slot (T12).

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 main, theme, assets, manifest; §2 type; §4 D3, D9, D10; §5 |
| FR-2 | §1 Shell, widgets; §3; §4 D1, D5, D6, D7, D8; §5 |
| FR-3 | §1 Shell, widgets; §5 |
| FR-4 | §1 format; §4 D4; §5 |
| FR-5 | §1 widgets; §4 D2; §5 |
| FR-6 | §1 widgets; §4 D11; §5 |

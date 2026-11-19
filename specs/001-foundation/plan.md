# 001 — Foundation · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

The repo is the untouched `flutter create` counter demo, so "this codebase's components" means
Material 3 plus the shared widgets this plan adds. `lib/main.dart` and `test/widget_test.dart` are
replaced. Later specs add to these files; they don't redefine anything here.

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/main.dart` | `main()`, `ClimaApp` (MaterialApp `title: 'ClimaNet'`, `appTheme()`), `Shell` | FR-1.a, FR-2, FR-3.a–b |
| `lib/theme.dart` | `abstract final class C` (§2 colours), text-style helpers `grotesk()`, `inter()`, `mono()`, `ThemeData appTheme()` | FR-1.c, NFR Look |
| `lib/format.dart` | `thousands(int)`, `hhmm(DateTime)`, `hhmmss(DateTime)`, `dec1(double?)`, `dash`, `weekdayEs(DateTime)` | FR-4 |
| `lib/widgets.dart` | `AppCard`, `PillSegmented<T>`, `StatusPill`, `IconTile`, `GateIcon` | FR-3.c, FR-5 |
| `assets/fonts/` | Static TTFs: Inter 400/500/600/700, SpaceGrotesk 500/600/700, JetBrainsMono 500 + `OFL.txt` | FR-1.c |
| `pubspec.yaml` | `fonts:` block | FR-1.c |
| `android/app/src/main/AndroidManifest.xml` | `android:label="ClimaNet"`, `INTERNET` permission (release builds lack it; 002 needs it) | FR-1.b |
| `test/format_test.dart`, `test/widgets_test.dart`, `test/shell_test.dart` | §5 | all |

### Shell (pseudocode)

```
Shell(screens: (goTo) → [Panel, Historial, Compuerta, Conexión])   // placeholders until 002–005
  state: index = 0
  body: Center(ConstrainedBox(maxWidth 480, IndexedStack(index, screens(goTo))))
  bottom: NavigationBar(destinations ×4, selectedIndex: index, onDestinationSelected: goTo)
  goTo(i) → setState(index = i)
```

Screens receive `goTo` in their constructor; each screen wraps its body in a `SingleChildScrollView`
(FR-3.b). `IndexedStack` keeps every screen's state alive (FR-2.d).

### Shared widgets

| Widget | Look (from the artboards) |
|---|---|
| `AppCard({radius = 20, padding = 16, color = white, child})` | 1 px `C.border`, no shadow |
| `PillSegmented<T>({options, selected, onChanged, trackColor = C.track})` | track radius 12, padding 4; segment 36 high, radius 9; selected: white, `C.primary` 13/600, shadow; others transparent, `C.muted2` 13/500; `onChanged == null` → disabled; each segment a real button in `Semantics(button, selected)`; outer height ≥ 44 |
| `StatusPill({dotColor, ringColor, label, onTap})` | 40 high, white, 1 px `C.border2`, full radius, 8 px dot with 3 px ring, 13/600 `C.primary` |
| `IconTile({icon, bg, fg, size = 40, radius = 12})` | square tile with a centred 22 px icon |
| `GateIcon({color, size})` | CustomPainter of the design's barrier icon (post, pivot, arm, 3 drops), 2 px round strokes |

## 2. Data model

None. The colour and type tokens every spec uses:

| Token | Value | Used for |
|---|---|---|
| bg | `#F2F6F1` | screen ground, inner stat strips |
| ink | `#12261A` | primary text, servo post |
| muted | `#55665B` | secondary text, axis labels |
| muted2 | `#47574D` | section headers, unselected segments |
| chipInk | `#3B4A40` | neutral chips, topic values |
| primary | `#0E5B2E` | hero card, links, selected segment text |
| action | `#1F7A33` | filled buttons, arm, slider |
| lime | `#8BE07F` | sparkline, logo glyph |
| onHero1 / onHero2 / onHero3 | `#D4F0CF` / `#B9E6B2` / `#C9EDC3` | hero card label / unit + axis / min-max labels |
| okDot / okSoft | `#2FB344` / `#DDF3D8` | online dot (+3 px ring), nav indicator, open pill |
| iconSoft | `#E6F4E3` | gate icon tile |
| neutralSoft | `#EDF0EC` | closed pill, angle chip, offline icon tile |
| offDot | `#9AA79F` | closed event dot, offline dot |
| border / border2 / divider | `#E1E8E0` / `#DCE5DA` / `#EDF1EC` | card borders / pill + axis baseline / row dividers |
| track / trackAlt | `#EDF2EC` / `#E4EBE3` | segmented track (gate) / (Historial) |
| outlineBtn | `#CBD6C9` | "Desconectar" border |
| blue / blueSoft / blueChip | `#1D63C9` / `#E3EEFC` / `#1D55AD` | humidity, ring track, SUB chip text |
| purple / purpleSoft / purpleChip / purpleBlock | `#6D3FD1` / `#EFE9FC` / `#5B32B8` / `#C9B8F2` | distance, bar track, distance chip, illustration object |
| orange | `#C2410C` (fill 8 %) | Historial temperature line |
| pubSoft / pubInk | `#FDEBDD` / `#A3370A` | PUB chip |
| shadow | `0 1 3 rgba(18,38,26,0.16)` | selected segment |

Type: Space Grotesk for brand (21/700), titles (26/600, −0.02 em), hero value (64/600, −0.04 em; unit
26/500), card values (30/600), stats (16–22/600); Inter for body (14/500, 13/600, 12/400, 11 nav +
axis); JetBrains Mono 12.5/500 for topic names.
Radii: hero 24, cards 20, status cards 22, grouped lists 18, stat tiles 16, segmented track 12
(Historial 14) with segments 9 (10), icon tiles 12–14, logo 13, pills full. Screen padding 22 top /
20 sides / 12 bottom, 12 between blocks. Bottom bar 78 high, padding 8/8/16, indicator 56×30.

## 3. Surface

| Tab | Icon | Filled by |
|---|---|---|
| 0 "Panel" | `Icons.dashboard_outlined` | 003, 004 |
| 1 "Historial" | `Icons.show_chart` | 005 |
| 2 "Compuerta" | `GateIcon` | 004 |
| 3 "Conexión" | `Icons.wifi` | 002 |

Other Material icons standing in for the design's stroke icons (used by later specs):
`device_thermostat`, `water_drop_outlined`, `sensors`.

## 4. Technical decisions

- **D1 — Material 3 with a themed `NavigationBar`.** It already draws a pill indicator; its fixed 64×32 indicator vs the design's 56×30 is accepted. (FR-2.a)
- **D2 — Custom `PillSegmented`, not M3 `SegmentedButton`.** M3 draws outlined segments, not the design's raised-white-on-track look, and the control appears three times. (FR-5)
- **D3 — Fonts bundled as static TTFs.** *Discarded:* `google_fonts` (fetches at runtime, breaks offline and makes widget tests hit the network); variable TTFs (`fontWeight` does not drive the `wght` axis without `fontVariations` everywhere). (FR-1.c)
- **D4 — Formatting by hand.** *Discarded:* `intl` — five tiny formats, one locale. (FR-4)
- **D5 — `goTo` passed to screens by constructor.** *Discarded:* go_router / named routes — four fixed tabs, no deep links. (FR-2.c)
- **D6 — `IndexedStack` keeps all four screens alive.** Four light screens; it gives FR-2.d for free. (FR-2.d)
- **D7 — Barrier icon drawn with `CustomPainter`.** Material has no boom-barrier icon; `flutter_svg` for one icon is a dependency too many. (FR-2.a)

## 5. Test strategy

`format_test.dart` is pure; `widgets_test.dart` and `shell_test.dart` pump at 390×844. Test names
cite `001 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | Pump `ClimaApp` / Then `MaterialApp.title == 'ClimaNet'` | positive |
| FR-1.b | `grep 'android:label="ClimaNet"' AndroidManifest.xml` — asserted in `shell_test` by reading the file | positive |
| FR-1.c | `pubspec.yaml` declares the 3 families and 8 files exist; theme `fontFamily == 'Inter'` | positive |
| FR-2.a | Pump Shell / Then 4 destinations with the 4 labels, index 0 selected | positive |
| FR-2.b | Pump Shell / Then placeholder "Panel" screen visible | event |
| FR-2.c | Given a screen calls `goTo(3)` / Then Conexión visible and destination 3 selected | event |
| FR-2.d | Given a stateful placeholder with a counter at 2 on tab 1 / When tab 0 then tab 1 / Then counter still 2 | event |
| FR-3.a | Given window 1200 wide / Then body width 480, centred | both sides |
| FR-3.b | Given a screen 2000 px tall in 390×844 / When dragged / Then it scrolls | negative |
| FR-3.c | Pump Shell and `PillSegmented` / Then `meetsGuideline(iOSTapTargetGuideline)` (44×44, the spec's size; the Android guideline is 48×48) | positive |
| FR-4.a | `thousands(999)=="999"`, `1204→"1.204"`, `120960→"120.960"` | positive |
| FR-4.b | `hhmm(9:05)=="09:05"`, `hhmmss(21:33:05)=="21:33:05"` | positive |
| FR-4.c | `dec1(24.64)=="24.6"`, `dec1(18)=="18.0"` | positive |
| FR-4.d | `dec1(null)=="—"` | positive |
| FR-4.e | `weekdayEs` for Mon…Sun → Lun…Dom | positive |
| FR-5.a | Tap "B" in A/B control / Then onChanged("B") | event |
| FR-5.b | `onChanged: null` / When tap "B" / Then nothing called, "A" still selected | state |
| FR-5.c | Semantics of "A" has `isButton` and `isSelected` | positive |

## 6. Build order

1. Project setup (title, manifest), fonts.
2. Theme tokens, format helpers.
3. Shared widgets.
4. Shell with placeholder screens.

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 main, theme, assets, manifest; §4 D3; §5 |
| FR-2 | §1 Shell; §3; §4 D1, D5, D6, D7; §5 |
| FR-3 | §1 Shell, widgets; §5 |
| FR-4 | §1 format; §4 D4; §5 |
| FR-5 | §1 widgets; §4 D2; §5 |

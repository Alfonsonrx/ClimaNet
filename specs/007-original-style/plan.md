# 007 — Original style · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

The original look was specified and partly built before the Tech revision. Its sources are kept at
the git tag `original-style`:
- code: `lib/theme.dart` (original `C` tokens), `lib/widgets.dart` (`AppCard`, `PillSegmented`, `StatusPill`, `IconTile`, `GateIcon`), `lib/screens/conexion.dart`, the Inter and Space Grotesk TTFs;
- plans: `git show original-style:specs/00N-*/plan.md`. Their §3 (layout) and §5 (cases for the struck bullets) are the build reference for each original screen.

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/persist.dart` | `Settings` + `style` (`tech` \| `original`, default `tech`, missing → `tech`) | FR-1.b, FR-1.e |
| `lib/store.dart` | `setStyle(s)` → `saveSettings`; `connectWith` keeps the current style; `topicValue` (002 FR-3, removed by 002 T11) restored | FR-1.c–e, FR-2.b |
| `lib/original/theme.dart` | `abstract final class O` (the original tokens), `grotesk()`, `inter()`, `originalTheme()` — from the tag's `lib/theme.dart` | FR-2.a |
| `lib/original/widgets.dart` | The tag's original widgets plus `Sparkline` (003), `GateArm` (004), `AxisChart` (005) per their plans at the tag | FR-2.a,c–e |
| `lib/original/panel.dart`, `historial.dart`, `compuerta.dart`, `conexion.dart`, `topicos.dart` | The five original screens over the same `ClimaStore` | FR-2.b–f, FR-3 |
| `lib/main.dart` | `ClimaApp` picks theme, screens, bottom bar (`NavigationBar` for Original, `TermNav` for Tech) and the top slot (none for Original) from `store.settings.style` | FR-1.c–d, FR-2.a–b |
| `lib/screens/panel.dart`, `lib/original/panel.dart` | the style choice at the end of the Panel (spec D6): Tech `TermBox("[06] ESTILO")` with `Segmented` TECH / ORIGINAL; Original `AppCard` "Estilo" (14/600) with `PillSegmented` Tech / Original | FR-1.a |
| `assets/fonts/` | + Inter 400/500/600/700, Space Grotesk 500/600/700 and their OFL notices, from the tag | FR-2.a |
| `test/style_test.dart`, `test/original_*_test.dart` | §5 | all |

### Shell (pseudocode)

```
ClimaApp(store)
  ListenableBuilder(store) → style = store.settings.style
  MaterialApp(theme: style == tech ? appTheme() : originalTheme(),
    home: Shell(key: shellKey,                         // one GlobalKey: the Shell's State survives a switch
                screens: style == tech ? techScreens : originalScreens,
                top: style == tech ? topBar : null,
                nav: style == tech ? TermNav : OriginalNav))
Shell.didUpdateWidget: if screens builder changed → rebuild the screen list, keep index   // FR-1.d
```

## 2. Data model

`settings.json` gains one field:

| Field | Type | Null | Constraint |
|---|---|---|---|
| style | string | yes (missing → `tech`) | `tech` \| `original` |

```json
{"broker":"broker.hivemq.com","port":1883,"clientId":"climanet-app-7f3a","style":"original"}
```

## 3. Surface

| Screen | Original artboard | Layout reference |
|---|---|---|
| Tab 0 Panel (+ gate card) | `Main.dc.html` | 003 plan §3 and 004 plan §3 "Panel gate card" at the tag |
| Tab 1 Historial | `Historial.dc.html` | 005 plan §3 at the tag |
| Tab 2 Compuerta | `Compuerta.dc.html` | 004 plan §3 at the tag |
| Tab 3 Conexión | `Conexion.dc.html` | the tag's `lib/screens/conexion.dart` + an "Editar" link (13/600 `O.primary`, pencil icon, 44 high) right of the "TÓPICOS" header |
| Editar tópicos (pushed route) | `Topicos.dc.html` | below |
| Bottom bar | all four | 001 plan §1–§3 at the tag (`NavigationBar`, D1 there) |

Editar tópicos: "‹ Conexión" link 14/600 `O.primary` (44 high); "Tópicos MQTT" grotesk 26/600 and the
subtitle 13 `O.muted`; a white card radius 18 with "Prefijo base" 13/600, a 40 high mono field (`O.bg`
fill, radius 10, border by state) and the hint 12 `O.muted`; "SUB" chip + "LA ESTACIÓN PUBLICA" over a
card radius 18 of 46 px rows (label 13/500 in 92 px, field 34 high, radius 8, `O.bg` fill, prefix 12 mono
`O.muted` + suffix input); "PUB" chip + "LA APP PUBLICA" over the same card with 2 rows; a white bottom
bar (1 px `O.border` top): status 12/500 (red `#B03123` invalid, amber `#8A5A00` changes, `O.muted`
none, `O.primary` saved), "Restaurar" (flex 1, 48 high, radius 12, white, 1 px `O.outlineBtn`) and
"Guardar y resuscribir" (flex 2, `O.action`, disabled `#7E9C86`). Borders: invalid `#C0392B`, changed
`#2E9E3A`, otherwise `O.border`.

## 4. Technical decisions

- **D1 — Two screen sets over one store, chosen at the top.** Each screen file stays a plain widget for one look; no screen branches on the style. *Discarded:* one widget per screen with `if (style …)` in every build — both looks in every file, harder to read and to delete. (FR-1.c, FR-2)
- **D2 — Original tokens in their own class `O`.** The two token sets never mix in one widget; a stray `C.green` in an original screen is a compile-visible mistake in review. (FR-2.a)
- **D3 — The Shell keeps its `State` across a switch through a `GlobalKey`.** The selected tab survives; the screen list is rebuilt, so field text resets (spec D3). (FR-1.d)
- **D4 — Style saved in `settings.json`; `connectWith` copies it.** One more field in an existing file instead of a third file; `connectWith` builds the new `Settings` from the current one so a reconnect never drops the style. (FR-1.e)
- **D5 — Restore from the tag, then adapt.** `git show original-style:<path>` gives the original theme, widgets, fonts and Conexión screen, already tested in 001/002 round 1; their round 1 tests come back retargeted to `007 FR-2.x`. (FR-2.a–b)
- **D6 — The original editor reuses 006's `problems`, `diff` and `statusLine` inputs** and maps them to its own copy. (FR-3.d–e)

## 5. Test strategy

Shared-rule tests (002–006) stay as they are. `style_test.dart` covers FR-1 with a store and the
Shell. Each original screen test pumps its screen at 390×844 with the original theme and replays the
plan §5 cases of the struck bullets from the tag, named `007 FR-2.x <old id> …` (e.g. `007 FR-2.c 003
FR-3.b Fresco/Agradable/Caluroso`). Test names cite `007 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | Pump the Panel in each style / Then "[06] ESTILO" with TECH/ORIGINAL (Tech) or "Estilo" with Tech/Original (Original), last on the screen; tap the other option / Then `setStyle` called | positive |
| FR-1.b | Fresh settings / Then style tech | positive |
| FR-1.c | Tech app / When Original picked / Then `NavigationBar` with "Panel"… and no top bar; back to Tech / Then `TermNav` and the top bar | event |
| FR-1.d | Tab 2, connected, temp 24.6 / When switched / Then tab 2 selected, still connected, temp 24.6 | event |
| FR-1.e | Style original saved / When `loadSettings` / Then original; file without `style` → tech | event |
| FR-2.a | Original / Then the 001 tag cases for FR-1.c, FR-2.a, FR-4.d, FR-4.e pass | state |
| FR-2.b | Original / Then the 002 tag cases for FR-2.a–d, FR-3.a–d pass on the original Conexión | state |
| FR-2.c | Original / Then the 003 tag cases for FR-1.e, FR-1.g, FR-2.a–c, FR-3.b–d, FR-4.b–c, FR-5.b–d pass | state |
| FR-2.d | Original / Then the 004 tag cases for FR-1.c, FR-1.g, FR-2.a, d, f–h, FR-4.e, FR-5.a–e, FR-6.a–d, FR-7.a–b pass | state |
| FR-2.e | Original / Then the 005 tag cases for FR-2.a, FR-2.d–h pass | state |
| FR-2.f | Original Conexión / When "Editar" / Then "Tópicos MQTT", no "TOPICS.CONF" | state |
| FR-3.a | Original Conexión / Then "Editar" beside "TÓPICOS" | positive |
| FR-3.b | When "Editar" tapped / Then "Tópicos MQTT", subtitle, "‹ Conexión" | event |
| FR-3.c | Editor / Then "Prefijo base", hint, 6 labelled rows under SUB, 2 under PUB | positive |
| FR-3.d | invalid → border `#C0392B`; changed → `#2E9E3A` | state |
| FR-3.e | invalid / duplicate / 2 changes / none → the four messages | state |
| FR-3.f | no change or invalid / Then save disabled | state |
| FR-3.g | valid change / When saved / Then `saveTopics` called, "Guardado · suscrito a 7 tópicos" | event |
| FR-3.h | edited / When "Restaurar" / Then defaults shown, not saved, its message | event |
| FR-3.i | edited / When "‹ Conexión" / Then Conexión shown, saved set unchanged | event |

## 6. Build order

1. Style in settings and store; original tokens, fonts and widgets restored from the tag.
2. Shell switch (screens, nav, top slot, theme), then the style choice on the Panel.
3. Original Conexión and editor; Panel; Compuerta; Historial (independent of each other).
4. Visual pass of both styles.

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 persist, store, main, panel; §1 pseudocode; §2; §4 D3, D4; §5 |
| FR-2 | §1 original/*, main, assets; §3; §4 D1, D2, D5; §5 |
| FR-3 | §1 original/topicos, original/conexion; §3 Editar tópicos; §4 D6; §5 |

# 004 — Gate control · Implementation plan

Status: built · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

Rewritten 2026-11-19 for the *Tech / ASCII* gate (spec D9) before anything was built.

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/store.dart` | + `gateOpen` (`bool?`), `angle` (`int?`), `mode` (auto \| manual), `threshold` made live (field from 003), `events` (newest first, capped at 20); `registerGate()` registering §3 topics; `selectMode`, `toggleGate`, `setThreshold(n)`, `nudgeThreshold(±1)` via 002's `publishFor`; event recording in the state handler; `onGateOpened` hook list for 005; `noResponse` with a 5 s timer per command (D13) | FR-1.a–b,e–f, FR-2.b–c,i, FR-3, FR-4.b–d,f, FR-5.f–h |
| `lib/gate.dart` | Pure functions, no Flutter: `gateText(open)`, `actionLabel(open, {long})`, `autoHint(thr, {long})`, `gateArt(open, {small})` → the §3 strings, `umbralScale(thr)` | FR-1.h–i, FR-2.j–l, FR-4.h, FR-6.g, FR-7.c |
| `lib/screens/compuerta.dart` | `CompuertaScreen(store)`: title, [SERVO] estado, [MODO], [UMBRAL], [EVENTOS] | FR-1.h–i, FR-2.e,i–k,m, FR-3.c, FR-4.a,g–h, FR-5.i–j, FR-6.e–g |
| `lib/screens/panel.dart` | + `GateBox(store, goTo)` passed as 003's `gateBox` | FR-2.e,j–m, FR-3.c, FR-7.c–d |
| `lib/main.dart` | call `store.registerGate()`; Shell tab 2 → `CompuertaScreen`; Panel gets `gateBox: GateBox(store, goTo)` | FR-1 |
| `test/store_gate_test.dart`, `test/gate_test.dart`, `test/compuerta_test.dart`, `test/gate_box_test.dart` | §5 | all |

### Event recording (pseudocode)

```
on climanet/estado payload p, now:
  s = p.trim().toLowerCase();  if s not in {abierta, cerrada}: return      // FR-1.b
  open = s == 'abierta'
  if gateOpen != null and gateOpen != open:                                // FR-5.f
    events.insert(0, {time: hhmmss(now), open,
                      src: mode == auto ? 'auto' : 'manual',
                      detail: mode == auto ? 'dist=${dist ?? '--'}cm' : 'pub compuerta/set'})   // FR-5.g–h
    if events.length > 20: events.removeLast()
    if open: for h in onGateOpened: h(now)        // 005 counts openings
  gateOpen = open

setThreshold(n):  n = clamp(n, 5, 60); if n == threshold: return
                  threshold = n; publishFor('climanet/compuerta/umbral', '$n')   // FR-4.b, FR-4.f
nudgeThreshold(d): setThreshold(threshold + d)
```

## 2. Data model

In memory only; mode and opening distance live on the broker as retained messages (spec D5).

| Field | Type | Default |
|---|---|---|
| gateOpen | bool? | null (unknown) |
| angle | int? | null (unknown) |
| mode | enum auto \| manual | auto |
| threshold | int 5–60 | 20 |
| events | list of {open: bool, time "HH:MM:SS", src "auto" \| "manual", detail} | empty, max 20 |

## 3. Surface

### Topics declared (002 FR-4 order, after 003's; registered by key and published with `publishKey`, names are 006's defaults)

| Listed as | Topic | Payload | Retain | Subscribed | Published | FR |
|---|---|---|---|---|---|---|
| SUB | `climanet/estado` | `abierta` \| `cerrada` | — | yes | no | FR-1.a |
| SUB | `climanet/angulo` | decimal text, degrees | — | yes | no | FR-1.e |
| SUB | `climanet/compuerta/modo` | `auto` \| `manual` | yes | yes | yes | FR-2.b–c |
| PUB | `climanet/compuerta/set` | `abrir` \| `cerrar` | no | no | yes | FR-3.a |
| PUB | `climanet/compuerta/umbral` | integer 5–60 | yes | yes | yes | FR-4.b–c |

`modo` and `umbral` are subscribed so retained values sync the app on connect.

### Barrier drawings (`gateArt`, from the artboards; each line padded to the width shown)

Panel (`small`, 20 wide):
```
closed                    open
                            ║
 ┌─┐                       ┌╫┐
 │o╞══╬═══╬═══╬═══╡        │o│
─┴─┴────────────────      ─┴─┴────────────────
```
Compuerta (39 wide, 8 lines): closed = 3 empty lines, `   ┌───┐`, `   │ o ╞═══╬═════╬═════╬═════╬═══╗`,
2 × (`   │   │` + 25 spaces + `║`), `═══╧═══╧` + 25 `═` + `╩═════`; open = `     ║`, `     ╬`, `     ║`,
`   ┌─╫─┐`, `   │ o │` + 25 spaces + `╥`, the same 2 post lines and ground line.

`umbralScale(thr)`: `5├` + 18 cells (`█` at round((thr − 5) / 55 × 17), `─` elsewhere) + `┤60`.

### Screen — tab 2 "COMPUERTA", artboard `Tech-Compuerta.dc.html`

Under 002's top bar; padding 14/16/12, 16 px gaps:
- `TitleBlock("servomotor controlado por distancia", "COMPUERTA")`.
- `TermBox("[SERVO] estado")`: row of state 26/700 (−0.02 em; `C.green` open / `C.text` otherwise) and "ang=90° dist=32cm" 11 `C.muted` (angle `C.text`, distance `C.purple`), baseline-aligned; the big `gateArt` 12 px `C.green`, line height 1.15, in a `C.panel` box with a 1 px dashed `C.border`, padding 10/8, `ExcludeSemantics`.
- `TermBox("[MODO]")`, 10 px gaps: `Segmented` AUTO/MANUAL; MANUAL → full-width `TermButton("> ABRIR COMPUERTA" | "> CERRAR COMPUERTA")` 13 px; AUTO → a 44 high box, 1 px dashed `C.border`, padding 0 10, the long `autoHint` 11 `C.muted`.
- `TermBox("[UMBRAL]", legendColor: C.purple)`, 8 px gaps: row "distancia de apertura" 12 `C.muted` and "20cm" 20/700 `C.purple`; row `TermButton("[-]")` 44×44 (`C.border2`, `C.text`), the scale 12 `C.purple` centred with a transparent `Slider(5–60, divisions 55)` stacked over it (44 high; publishes on `onChangeEnd`), `TermButton("[+]")`; footer "→ pub climanet/compuerta/umbral (retenido)" 10 `C.muted`.
- `TermBox("[EVENTOS]", legendColor: C.muted, fill: C.panel)`, 4 px gaps: up to 4 rows 11 px, no wrap: time `C.muted`, action 5 ch 700 (`C.green` ABRE / `C.amber` CIERRA), source 6 ch `C.text`, detail `C.muted` with ellipsis; or "-- sin eventos" `C.muted`.

### Panel gate box (003's `gateBox` slot), artboard `Tech-Panel.dc.html`

`TermBox("[04] COMPUERTA")`, 10 px gaps: row of the small `gateArt` (12 px `C.green`, line height 1.15, `ExcludeSemantics`) and, right-aligned, state 18/700 (`C.green` open / `C.text`) over "90° · auto" 11 `C.muted`; row of `Segmented` AUTO/MANUAL (flex) + in MANUAL a `TermButton("> ABRIR" | "> CERRAR")` (padding 0 14); row of the short hint 11 `C.muted` (AUTO `autoHint`, MANUAL "// control manual") and "detalle →" 11/700 `C.green` → `goTo(2)`.

## 4. Technical decisions

- **D1 — Arm animation.** Dropped 2026-11-19 (spec D9): the text drawing swaps; FR-6.d is struck.
- **D2 — Slider publishes on `onChangeEnd`, shows the dragged value locally while dragging.** Publishing every tick would flood a retained topic. (FR-4.b)
- **D3 — `onGateOpened` hook instead of 005 reading `events`.** Events are capped and in memory; history needs every opening. (FR-5.f)
- **D4 — Commands use 002's `publishFor`; no command queue.** Controls are disabled offline (spec D2), so there is nothing to queue. (FR-3.a)
- **D5 — The scale's slider is a transparent Flutter `Slider` over the text scale.** It keeps drag, keyboard and screen-reader support for free; the artboard does the same with a transparent range input. (FR-4.a, FR-4.h)
- **D6 — Texts and drawings in pure functions (001 plan D10).** Tested as strings; the later original style reuses the labels and draws the arm its own way. (FR-1.h–i, FR-2.j–l, FR-4.h, FR-6.g)
- **D7 — `setThreshold` ignores a value equal to the current one.** "[-]" at 5 or "[+]" at 60 would otherwise republish the same retained value. (FR-4.f)

## 5. Test strategy

`gate_test.dart` is pure. Store tests use a fixed clock, a recording `publish` closure, and call
`onMessage` directly. Widget tests pump at 390×844. Test names cite `004 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | When `ABIERTA` / Then gateOpen true | event |
| FR-1.b | Given closed / When `half` / Then closed | negative |
| FR-1.j | When `Abierto` / Then gateOpen true; `Cerrado` → false; `Cerrado`→`Abierto` records ABRE | event |
| FR-1.e | When `87.6` on angulo / Then angle 88 | event |
| FR-1.f | Given angle 90 / When `x` / Then 90 | negative |
| FR-1.h | Fresh → "--"; open → "ABIERTA"; closed → "CERRADA" | positive |
| FR-1.i | angle 90 → "90°"; fresh → "--" | positive |
| FR-2.b | When MANUAL tapped / Then publish(`modo`, `manual`, retain true) | event |
| FR-2.c | When `manual` on modo / Then MANUAL selected | event |
| FR-2.e | AUTO / Then no action button on either screen | state |
| FR-2.i | Fresh store / Then AUTO selected | positive |
| FR-2.j | MANUAL, closed → "> ABRIR" (Panel), "> ABRIR COMPUERTA" (tab); open → "> CERRAR…" | state |
| FR-2.k | AUTO, threshold 25 / Then "// abre si dist < 25cm" (Panel), "si (dist < 25cm) abrir() si no cerrar()" (tab) | state |
| FR-2.l | MANUAL / Then "// control manual" on the Panel | state |
| FR-2.m | Disconnected / Then segments, action button, slider, "[-]" and "[+]" all disabled | state |
| FR-3.a | Closed or unknown / When action / Then publish(`set`, `abrir`, retain false); open → `cerrar` | event |
| FR-3.b | Closed / When action / Then still "CERRADA"; When `abierta` arrives / Then "ABIERTA" | event |
| FR-3.c | Closed / When `abrir` sent and 5 s pass without `abierto` / Then noResponse, "! sin respuesta" on Panel and Compuerta; at 4.9 s not yet; a `cerrado` does not count | unwanted |
| FR-3.d | No response shown / When `Abierto` arrives / Then cleared; shown / When another command / Then cleared until its own 5 s pass | event |
| FR-4.a | Fresh / Then slider min 5, max 60, divisions 55, value 20 | positive |
| FR-4.b | When released at 33 / Then one publish(`umbral`, `33`, retain true) | event |
| FR-4.c | When `33` on umbral / Then threshold 33 | event |
| FR-4.d | When `4`, `61`, `3.5`, `x` / Then threshold unchanged | negative |
| FR-4.f | threshold 20 / When "[+]" / Then 21 and publish `21`; at 5 "[-]" → 5, no publish | event |
| FR-4.g | threshold 33 / Then "33cm" | positive |
| FR-4.h | 5 → "█" at cell 0; 20 → cell 5; 60 → cell 17; string starts "5├", ends "┤60" | positive |
| FR-5.f | Closed / When `abierta` at 21:32:47 / Then event "21:32:47" ABRE; very first state → no event | event |
| FR-5.g | AUTO, dist 14, opens / Then src "auto", detail "dist=14cm"; no distance yet → "dist=--cm" | state |
| FR-5.h | MANUAL, opens / Then src "manual", detail "pub compuerta/set" | state |
| FR-5.i | 5 events / Then 4 newest, newest first, ABRE green, CIERRA amber | positive |
| FR-5.j | None / Then "-- sin eventos" | negative |
| FR-6.e | open → status colour `C.green`; closed → `C.text` | positive |
| FR-6.f | angle 45, dist 32 → "ang=45°", "dist=32cm"; none → "ang=--", "dist=--cm" | positive |
| FR-6.g | `gateArt(false)` line 5 contains "╞═══╬"; `gateArt(true)` line 1 contains "║" and no line contains "╬═" after the post | positive |
| FR-7.c | angle 90, open, AUTO → small drawing, "ABIERTA", "90° · auto" | positive |
| FR-7.d | When "detalle →" tapped / Then `goTo(2)` called | event |

## 6. Build order

1. Store gate logic and events (pure); `gate.dart` (pure) — independent.
2. Compuerta tab and Panel gate box (independent of each other).
3. Live check.

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 store, gate; §2; §3 topics; §5 |
| FR-2 | §1 store, gate, compuerta, panel; §3; §5 |
| FR-3 | §1 store, compuerta, panel; §3 topics; §4 D4; §5 |
| FR-4 | §1 store, gate, compuerta; §1 pseudocode; §3; §4 D2, D5, D7; §5 |
| FR-5 | §1 store + pseudocode, compuerta; §4 D3; §5 |
| FR-6 | §1 gate, compuerta; §3 drawings, screen; §4 D1, D6; §5 |
| FR-7 | §1 panel; §3 gate box; §5 |

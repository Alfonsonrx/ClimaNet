# 004 — Gate control · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/store.dart` | + `gateOpen` (`bool?`), `angle` (`int?`), `mode` (auto \| manual), `threshold` made live (field from 003), `events` (newest first, capped at 20); `registerGate()` registering §3 topics; `selectMode`, `toggleGate`, `setThreshold` via 002's `publishFor`; event recording in the state handler; `onGateOpened` hook list for 005 | FR-1.a–b,e–f, FR-2.a–c, FR-3, FR-4.b–d, FR-5.a–c |
| `lib/widgets.dart` | + `GateArm(open)`: the illustration (ground strip, post, pivot, arm with 3 stripes, object block) with `AnimatedRotation` | FR-6.c–d |
| `lib/screens/compuerta.dart` | `CompuertaScreen(store)`: status card, mode card, opening-distance card, recent activity | FR-1.c,g, FR-2.d–f,h, FR-4.a,e, FR-5.d–e, FR-6 |
| `lib/screens/panel.dart` | + `GateCard(store, goTo)` in 003's trailing slot | FR-2.d–h, FR-7 |
| `lib/main.dart` | call `store.registerGate()`; Shell tab 2 → `CompuertaScreen` | FR-1 |
| `test/store_gate_test.dart`, `test/gate_arm_test.dart`, `test/compuerta_test.dart`, `test/gate_card_test.dart` | §5 | all |

### Event recording (pseudocode)

```
on climanet/estado payload p, now:
  s = p.trim().toLowerCase();  if s not in {abierta, cerrada}: return      // FR-1.b
  open = s == 'abierta'
  if gateOpen != null and gateOpen != open:                                // FR-5.a
    events.insert(0, mode == auto
      ? (open ? ('Abierta automáticamente', 'Objeto a ${dist ?? '—'} cm')
              : ('Cerrada automáticamente', 'Sin objetos cerca'))
      : (open ? 'Abierta manualmente' : 'Cerrada manualmente', 'Comando enviado a climanet/compuerta/set'),
      time: hhmm(now), open)
    if open: onGateOpened(now)        // 005 counts openings
  gateOpen = open
```

## 2. Data model

In memory only; mode and opening distance live on the broker as retained messages (spec D5).

| Field | Type | Default |
|---|---|---|
| gateOpen | bool? | null (unknown) |
| angle | int? | null (unknown) |
| mode | enum auto \| manual | auto |
| threshold | int 5–60 | 20 |
| events | list of {open: bool, title, detail, time "HH:MM"} | empty, max 20 |

## 3. Surface

### Topics declared (002 FR-3.a order, after 003's)

| Listed as | Topic | Payload | Retain | Subscribed | Published | FR |
|---|---|---|---|---|---|---|
| SUB | `climanet/estado` | `abierta` \| `cerrada` | — | yes | no | FR-1.a |
| SUB | `climanet/angulo` | decimal text, degrees | — | yes | no | FR-1.e |
| SUB | `climanet/compuerta/modo` | `auto` \| `manual` | yes | yes | yes | FR-2.b–c |
| PUB | `climanet/compuerta/set` | `abrir` \| `cerrar` | no | no | yes | FR-3.a |
| PUB | `climanet/compuerta/umbral` | integer 5–60 | yes | yes | yes | FR-4.b–c |

`modo` and `umbral` are subscribed so retained values sync the app on connect. The topic list shows
the last payload either way (002 FR-3.b).

### Screen — tab 2 "Compuerta", artboard `Compuerta.dc.html`

- Header: "Compuerta" grotesk 26/600, "Servomotor controlado por distancia" 13 muted.
- Status card (radius 22): "Estado actual" 12 muted, state grotesk 28/600 (`C.primary` open / `C.ink` otherwise); chips angle (`C.neutralSoft`/`C.chipInk`) and "Objeto a N cm" (`C.purpleSoft`/`C.purpleChip`); `GateArm` box 116 high, `C.bg`, radius 16: ground 20 px `C.border`, post 20×60 `C.ink`, arm 232×14 `C.action` with 3 `C.okSoft` stripes pivoting at its left end, pivot 18 px `C.lime` ring 4 px `C.ink`, object 34×34 `C.purpleBlock`.
- Mode card (radius 20, padding 14): `PillSegmented` Automático/Manual; Manual → full-width 46 px `C.action` button; Automático → 46 px `C.bg` hint box.
- Opening-distance card: label "Distancia de apertura" 14/600, value grotesk 20/600 `C.primary`; `Slider(min 5, max 60, divisions 55)`, publishes on `onChangeEnd`; footer 11 muted "5 cm · Se publica en climanet/compuerta/umbral · 60 cm".
- "Actividad reciente" 14/600; card (radius 20) with 52 px rows: 10 px dot (`C.okDot` / `C.offDot`), title 14/600, detail 12 muted, time 12 muted.

### Panel gate card (in 003's slot), artboard `Main.dc.html`

`AppCard`: `IconTile` (`GateIcon`, `C.iconSoft`/`C.primary`), "Compuerta" 15/600, "Servomotor · N°" 12 muted, state pill (`C.okSoft`/`C.primary` open, `C.neutralSoft`/`C.chipInk` otherwise); row of `PillSegmented` + (Manual) 44 px `C.action` button "Abrir"/"Cerrar"; row of hint 12 muted + "Detalle" link 13/600 `C.primary` → `goTo(2)`.

## 4. Technical decisions

- **D1 — Arm animation = `AnimatedRotation(turns: open ? -0.2 : 0)`, `Cubic(0.3, 1.3, 0.5, 1)`, 700 ms**, the design's CSS curve, pivot at the arm's left end via `alignment`. (FR-6.c–d)
- **D2 — Slider publishes on `onChangeEnd`, shows the dragged value locally while dragging.** Publishing every tick would flood a retained topic. (FR-4.b)
- **D3 — `onGateOpened` hook instead of 005 reading `events`.** Events are capped and in memory; history needs every opening. (FR-5.a)
- **D4 — Commands use 002's `publishFor`; no command queue.** Controls are disabled offline (spec D2), so there is nothing to queue. (FR-3.a)

## 5. Test strategy

Store tests use a fixed clock, a recording `publish` closure, and call `onMessage` directly. Widget
tests pump at 390×844. Test names cite `004 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | When `ABIERTA` / Then gateOpen true | event |
| FR-1.b | Given closed / When `half` / Then closed | negative |
| FR-1.c | Fresh → "—"; open → "Abierta"; closed → "Cerrada" | positive |
| FR-1.e | When `87.6` on angulo / Then angle 88 | event |
| FR-1.f | Given angle 90 / When `x` / Then 90 | negative |
| FR-1.g | angle 90 → "90°"; fresh → "—" | positive |
| FR-2.a | Fresh store / Then Automático selected | positive |
| FR-2.b | When Manual tapped / Then publish(`modo`, `manual`, retain true) | event |
| FR-2.c | When `manual` on modo / Then Manual selected | event |
| FR-2.d | Manual, closed → "Abrir" (Panel), "Abrir compuerta" (tab); open → "Cerrar…" | state |
| FR-2.e | Automático / Then no action button on either | state |
| FR-2.f | Automático, threshold 25 / Then both hints contain "25" | state |
| FR-2.g | Manual / Then "Control manual desde la app." on the Panel | state |
| FR-2.h | Disconnected / Then segments, button, slider all disabled | state |
| FR-3.a | Closed or unknown / When action / Then publish(`set`, `abrir`, retain false); open → `cerrar` | event |
| FR-3.b | Closed / When action / Then still "Cerrada"; When `abierta` arrives / Then "Abierta" | event |
| FR-4.a | Fresh / Then slider min 5, max 60, divisions 55, value 20 | positive |
| FR-4.b | When released at 33 / Then one publish(`umbral`, `33`, retain true) | event |
| FR-4.c | When `33` on umbral / Then threshold 33 | event |
| FR-4.d | When `4`, `61`, `3.5`, `x` / Then threshold unchanged | negative |
| FR-4.e | threshold 33 / Then "33 cm" | positive |
| FR-5.a | Closed / When `abierta` at 21:32 / Then event time "21:32"; very first state → no event | event |
| FR-5.b | Automático, dist 14, opens / Then "Abierta automáticamente", "Objeto a 14 cm"; closes → "Cerrada automáticamente", "Sin objetos cerca" | state |
| FR-5.c | Manual, opens / Then "Abierta manualmente", "Comando enviado a climanet/compuerta/set" | state |
| FR-5.d | 4 events / Then 3 newest, newest first, dot colours by open/close | positive |
| FR-5.e | None / Then "Sin actividad reciente" | negative |
| FR-6.a | open → status text colour `C.primary`; closed → `C.ink` | positive |
| FR-6.b | dist 32 → "Objeto a 32 cm"; none → "Objeto a — cm"; angle 45 → chip "45°" | positive |
| FR-6.c | open → `AnimatedRotation.turns == -0.2`; closed → 0 | positive |
| FR-6.d | `AnimatedRotation.duration == 700 ms`, curve `Cubic(0.3, 1.3, 0.5, 1)` | event |
| FR-7.a | angle 90, open → "Compuerta", "Servomotor · 90°", pill "Abierta"; fresh → "Servomotor · —", pill "—" | positive |
| FR-7.b | When "Detalle" tapped / Then `goTo(2)` called | event |

## 6. Build order

1. Store gate logic and events (pure).
2. `GateArm` widget.
3. Compuerta tab and Panel gate card (independent of each other).
4. Live check.

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 store; §2; §3 topics; §5 |
| FR-2 | §1 store, compuerta, panel; §3; §5 |
| FR-3 | §1 store; §3 topics; §4 D4; §5 |
| FR-4 | §1 store, compuerta; §3; §4 D2; §5 |
| FR-5 | §1 store + pseudocode, compuerta; §4 D3; §5 |
| FR-6 | §1 widgets, compuerta; §3 screen; §4 D1; §5 |
| FR-7 | §1 panel; §3 gate card; §5 |

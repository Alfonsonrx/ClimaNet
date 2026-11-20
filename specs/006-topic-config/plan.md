# 006 — Topic configuration · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

## 1. Module structure

### A. App (`lib/`, `test/`)

| File | Holds | FR |
|---|---|---|
| `lib/topics.dart` | Pure, no Flutter: `enum TopicKey {temp, hum, dist, estado, angulo, modo, set, umbral}` with `dir` (sub \| pub) and `defaultSuffix`; `TopicSet {prefix, suffixes}` with `full(key)`, `toJson`/`fromJson`, `defaults`; `problems(set)` → per-field `invalid` \| `duplicate`; `diff(saved, edited)` → list of `(before, after)`; `statusLine(saved, edited)` | FR-1.a–b, FR-2.d–f,h–j |
| `lib/persist.dart` | + `loadTopics(dir)` (defaults on missing/corrupt), `saveTopics(dir, set)` on `topics.json` | FR-1.d |
| `lib/store.dart` | + `topicSet`; `TopicDef` gains `key` (003/004 register by key; 002's test topics keep a fixed `name`); `nameOf(def)`; `onMessage` and `publishFor` resolve names through `nameOf`; `publishKey(key, payload)`; `applyTopics(set)` → `saveTopics` closure, then the `resubscribe(drop, add)` closure while connected; `onUnsubscribed(topic)` logs "$ mqtt unsub …" | FR-1.c, FR-2.l, FR-3 |
| `lib/mqtt_link.dart` | + `resubscribe(drop, add)`: `unsubscribe` each dropped name (then `store.onUnsubscribed`), `subscribe` each added one (then `store.onSubscribed`); connect subscribes to the names from `nameOf` | FR-1.c, FR-3.a–b |
| `lib/screens/topicos.dart` | `TopicosScreen(store)`: pushed route over the Shell; keeps an edited copy of `topicSet` in its `State` | FR-2.b–n |
| `lib/screens/conexion.dart` | + "topics" row in [CONFIG] → `Navigator.push(TopicosScreen)` | FR-2.a |
| `lib/main.dart` | load topics at start, pass `saveTopics` and `link.resubscribe` closures to the store | FR-1.d |
| `test/topics_test.dart`, `test/persist_topics_test.dart`, `test/store_topics_test.dart`, `test/topicos_test.dart` | §5 | all |

Changes to the other plans: 003 and 004 register their topics with `key:` and publish with
`publishKey` (003 plan §3, 004 plan §3 keep the default names as documentation).

## 2. Data model

`topics.json` in the app-support directory, next to `settings.json`.

| Field | Type | Null | Constraint |
|---|---|---|---|
| prefix | string | no | non-empty; no space, `#`, `+` |
| suffixes | object key → string | no | the 8 keys of `TopicKey`; each non-empty; no space, `#`, `+`; full names unique |

```json
{"prefix":"climanet/",
 "suffixes":{"temp":"temperatura","hum":"humedad","dist":"distancia","estado":"estado",
             "angulo":"angulo","modo":"compuerta/modo","set":"compuerta/set","umbral":"compuerta/umbral"}}
```

A file that fails these constraints loads as the defaults (FR-1.d).

## 3. Surface

### Conexión "topics" row (in 002's [CONFIG] box), artboard `Tech-Conexion.dc.html`

Same row layout as broker/puerto/client_id: label "topics" 12 `C.muted` in the 76 px column; a 44 high
cell, 1 px dashed `C.border2`, radius 2, padding 0 10: "climanet/* · 8" 13 `C.text` and "[EDIT]" 700
`C.green` at the right. Semantics: button "Editar tópicos".

### Screen — TOPICS.CONF (pushed route), artboard `Tech-Topicos.dc.html`

- Top bar (002 `TopBar` layout) with "~/mqtt$" and, in the right cell, "← MQTT" 12/700 `C.green` → `Navigator.pop`.
- Padding 14/16/12, 16 px gaps, scrollable: `TitleBlock("edita si tu firmware usa otros tópicos", "TOPICS.CONF")`.
- `TermBox("[PREFIX]")`: one 40 high row: mark (1 ch, 700: "!" `C.red` / "~" `C.amber` / blank), label "prefix" 12 `C.muted` (7 ch), field 34 high (44 hit), `C.panel`, 1 px border (`C.red` invalid / `C.amber` changed / `C.border`), 12 px.
- `TermBox("[SUB] ← estación", legendColor: C.cyan)`: 6 rows like the prefix row, label = key, field = prefix text 12 `C.muted` + suffix input.
- `TermBox("[PUB] → app", legendColor: C.amber)`: 2 rows, same.
- `TermBox("[DIFF]", legendColor: C.muted, fill: C.panel)`: lines 11.5 px, line height 1.45, sign (1 ch, 700) + text with ellipsis; "-" `C.red`, "+" `C.green`, "…" and "#" `C.muted`.
- Bottom bar (not scrolling): 1 px `C.border` top line, padding 8/16/14, 8 px gaps: status line 11/700 (`C.red` / `C.amber` / `C.muted`, `C.green` after a save; `Semantics(liveRegion)`); row `TermButton("[ RESET ]", color: C.border2)` (flex 1) and `TermButton("[ :w GUARDAR ]", filled: true)` (flex 2, disabled per FR-2.k).

## 4. Technical decisions

- **D1 — Features name topics by key; the store resolves the full name at each use.** A rename then needs no re-registration, and 003/004 never hold a stale name. *Discarded:* re-registering all `TopicDef`s on every save — more code and a window where a message finds no handler. (FR-1.c)
- **D2 — Topic set in its own `topics.json`, not inside `settings.json`.** `connectWith` (002) rewrites `settings.json` from the three connection fields; keeping topics apart means neither save can drop the other's data. (FR-1.d)
- **D3 — Resubscribe only the changed names.** Unchanged subscriptions keep flowing during a save; the terminal shows exactly what moved. (FR-3.a)
- **D4 — The editor is a pushed `MaterialPageRoute`, not a fifth tab.** The artboard has no bottom bar and a back link; system back pops it for free. (FR-2.b, FR-2.n)
- **D5 — Validation in pure functions (`problems`, `statusLine`).** Testable without widgets, and `007-original-style`'s editor reuses them with its own copy. (FR-2.d–f, FR-2.j)
- **D6 — `retain` stays with the feature's `TopicDef`, not with the topic set.** Retention is part of what the feature means (004 D5), not something an installer should flip. (FR-1.c)

## 5. Test strategy

`topics_test.dart` is pure. Store tests use recording `resubscribe`/`saveTopics` closures and call
`onMessage` directly. Persistence uses `Directory.systemTemp.createTempSync()`. Widget tests pump at
390×844. Test names cite `006 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | `TopicSet.defaults` / Then prefix `climanet/`, 8 keys with the spec's suffixes, 6 sub and 2 pub | positive |
| FR-1.b | prefix `a/`, temp `t` / Then `full(temp) == 'a/t'` | positive |
| FR-1.c | Given temp renamed to `t2` / When `onMessage('climanet/t2','24.6')` / Then the temp handler got it; `onMessage('climanet/temperatura', …)` / Then no handler; `publishKey(set,'abrir')` / Then publish on `climanet/compuerta/set` | event |
| FR-1.d | Saved set reloads equal; missing file → defaults; `{"prefix":""}` → defaults | event |
| FR-2.a | Pump Conexión / Then "topics" row "climanet/* · 8" and "[EDIT]" | positive |
| FR-2.b | When the row is tapped / Then "TOPICS.CONF" and "// edita si tu firmware usa otros tópicos" | event |
| FR-2.c | Editor / Then [PREFIX], 6 rows under [SUB] (temp…modo), 2 under [PUB] (set, umbral), each showing the prefix before its field | positive |
| FR-2.d | prefix ``, `a b`, `a#`, `a+` → invalid; `x/` → valid | negative |
| FR-2.e | suffix ``, `a b`, `#`, `a/+` → invalid | negative |
| FR-2.f | temp and hum both `datos` → both `duplicate` | negative |
| FR-2.g | invalid field → "!" and `C.red` border; changed valid field → "~" and `C.amber` | state |
| FR-2.h | prefix changed / Then 3 "-"/"+" pairs and "… +5 cambios más"; one suffix changed / Then 1 pair | positive |
| FR-2.i | No change / Then "# sin cambios respecto al guardado" | state |
| FR-2.j | invalid → "! tópico inválido: sin espacios, sin # ni +"; duplicate → "! tópico repetido"; 2 changes → "~ 2 cambios sin guardar"; none → "# sin cambios" | state |
| FR-2.k | No change, or an invalid field / Then save disabled | state |
| FR-2.l | One valid change / When save / Then `saveTopics` got it, status "OK guardado · resub 7 tópicos" | event |
| FR-2.m | Edited fields / When reset / Then default values shown, `saveTopics` not called | event |
| FR-2.n | Edited field / When "← MQTT" / Then Conexión visible, store's `topicSet` unchanged | event |
| FR-3.a | Connected, temp renamed / When saved / Then `resubscribe(['climanet/temperatura'], ['climanet/t2'])` | event |
| FR-3.b | When `onUnsubscribed('x')` / Then last log line "$ mqtt unsub x" | event |
| FR-3.c | Disconnected / When saved / Then no `resubscribe`; next connect subscribes to `climanet/t2` (link live check) | state |
| FR-3.d | temp 24.6, gate open / When saved / Then temp 24.6, gate open | positive |

## 6. Build order

1. `topics.dart` (pure) and persistence.
2. Store and link changes.
3. Editor screen, then the Conexión row, then the live check.

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 topics, persist, store, link, main; §2; §4 D1, D2, D6; §5 |
| FR-2 | §1 topics, topicos, conexion; §3; §4 D4, D5; §5 |
| FR-3 | §1 store, link; §4 D3; §5 |

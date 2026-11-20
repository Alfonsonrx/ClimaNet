# 006 — Topic configuration: editable MQTT topic names

Status: draft · Depends on: `001-foundation`, `002-mqtt-connection`; changes how `003-live-panel` and `004-gate-control` name their topics
Design source: artboard *TOPICS.CONF* (page *Tech / ASCII*) and the "topics" row of *MQTT_CONN* in the
"ClimaNet App – Mockup" canvas, read 2026-11-19. The page *Original* has the same editor as *Editar
tópicos*; that look belongs to `007-original-style`.

## 1. Context and objective

The station's firmware publishes and listens on eight topics. Until now their names were fixed in the
app (003 D2): `climanet/` followed by `temperatura`, `humedad`, `distancia`, `estado`, `angulo`,
`compuerta/modo`, `compuerta/set` and `compuerta/umbral`. A station flashed with other names, or two
stations sharing the public broker, would need a new app build. This spec lets the installer change
the shared prefix and each topic's name from the Conexión screen, check the change before saving it,
and have the app move its subscriptions to the new names at once.

**Objective:** an installer can point the app at a station that uses other topic names without a new
build, and cannot save a set of names the app could not use.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Installer | Edits the prefix and topic names to match the firmware; saves or resets them. |
| Station operator | Unaffected, except that every screen keeps working after a rename. |

## 3. User stories

- As an installer, I want to change the topic prefix once, so that a second station on the same broker gets its own topics.
- As an installer, I want to see which names I changed and which are invalid before saving, so that I don't break the link by a typo.
- As an installer, I want a reset to the firmware defaults, so that I can undo an experiment.

## 4. Functional requirements

### FR-1 — Topic set

The app uses eight topics, each known by a key; the features (003, 004) refer to the key, never to a
fixed name, so a rename reaches every screen. A full name is the prefix followed by the topic's
suffix.

- (a) The app shall use eight topics with keys and default suffixes "temp" `temperatura`, "hum" `humedad`, "dist" `distancia`, "estado" `estado`, "angulo" `angulo` and "modo" `compuerta/modo` grouped as received, and "set" `compuerta/set` and "umbral" `compuerta/umbral` grouped as published, under the default prefix `climanet/`.
- (b) The app shall form each topic's full name as the prefix followed by the topic's suffix.
- (c) The app shall subscribe, publish and hand over messages (002 FR-4) using the full names of the saved topic set.
- (d) WHEN the app starts, the app shall restore the topic set saved before it was closed, or the defaults if none was saved.

### FR-2 — Editor

The editor is reached from the Conexión screen and covers it (no bottom bar), because a rename is a
setup task, not something an operator does in passing.

- (a) The app shall show in the Conexión "[CONFIG]" box a "topics" row reading "`<prefix>`* · 8" and "[EDIT]".
- (b) WHEN the user taps the "topics" row, the app shall open the topic editor titled "TOPICS.CONF" with the comment "// edita si tu firmware usa otros tópicos".
- (c) The app shall show in the editor the prefix field under "[PREFIX]", the six received topics under "[SUB] ← estación" and the two published topics under "[PUB] → app", each row with its key and its suffix field preceded by the current prefix.
- (d) IF the prefix is empty or contains a space, a "#" or a "+", THEN the app shall mark the prefix field invalid.
- (e) IF a suffix is empty or contains a space, a "#" or a "+", THEN the app shall mark that topic's field invalid.
- (f) IF two topics have the same full name, THEN the app shall mark both fields invalid.
- (g) The app shall mark an invalid field with a red "!" and a red border, and a valid field that differs from the saved set with an amber "~" and an amber border.
- (h) The app shall list under "[DIFF]", for each topic whose full name differs from the saved set, a red "- `<saved name>`" line followed by a green "+ `<new name>`" line, at most 3 pairs followed by "… +`<n>` cambios más".
- (i) WHILE no full name differs from the saved set, the app shall show "# sin cambios respecto al guardado" under "[DIFF]".
- (j) The app shall show a status line reading "! tópico inválido: sin espacios, sin # ni +" or "! tópico repetido" while a field is invalid, otherwise "~ `<n>` cambio(s) sin guardar" while names differ from the saved set, otherwise "# sin cambios".
- (k) WHILE a field is invalid or no name differs from the saved set, the app shall disable "[ :w GUARDAR ]".
- (l) WHEN the user taps "[ :w GUARDAR ]", the app shall save the edited topic set and show "OK guardado · resub `<n>` tópicos" with the number of topics it subscribes to.
- (m) WHEN the user taps "[ RESET ]", the app shall fill the fields with the default prefix and suffixes without saving them.
- (n) WHEN the user taps "← MQTT" or goes back, the app shall return to the Conexión screen and drop unsaved edits.

### FR-3 — Applying a saved set

A saved rename takes effect at once, so the installer can test it against the station in the same
minute.

- (a) WHILE connected, WHEN a topic set is saved, the app shall unsubscribe from every subscribed topic whose full name changed and subscribe to its new full name.
- (b) WHEN the app unsubscribes from a topic, the app shall add the line "$ mqtt unsub `<topic>`" to the terminal log (002 FR-5).
- (c) WHILE disconnected, WHEN a topic set is saved, the app shall use the new names at the next connection.
- (d) WHEN a topic set is saved, the app shall keep the readings, gate state and history already received.

## 5. Non-functional requirements

- **Look:** matches the *TOPICS.CONF* artboard and the "topics" row of *MQTT_CONN*, using 001 plan §2 tokens.
- **Durability:** a saved topic set survives a restart (FR-1.d); a corrupt file falls back to the defaults.
- **Accessibility:** each field is labelled with its key for screen readers, and invalid fields are announced as invalid.

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Prefix changed to `estacion2/` | All 8 full names change; [DIFF] shows 3 pairs and "… +5 cambios más"; save resubscribes 7 topics. |
| Prefix without trailing "/" (`climanet`) | Valid; names become `climanettemperatura` (the prefix is used as typed, D3). |
| Suffix `#` | Invalid (FR-2.e); save disabled. |
| `temp` and `hum` both `datos` | Both invalid, "! tópico repetido" (FR-2.f). |
| Edit then back without saving | Edits dropped; saved names unchanged (FR-2.n). |
| Save while disconnected | Saved; next connection subscribes to the new names (FR-3.c). |
| Firmware still publishes on the old name after a save | The app no longer receives it; the terminal shows no "←" for it. |

## 7. Out of scope

- The *Editar tópicos* look of page *Original* — `007-original-style`.
- Adding or removing topics (the set is fixed at eight keys) — unowned.
- Wildcard subscriptions — unowned (D2).
- Changing the firmware's topics — done on the station by the owner.

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean and `flutter test` passes;
- on the Android emulator or Windows, renaming `temperatura` to another suffix and publishing a value on the new full name from a second MQTT client changes the Panel, a value on the old name does not, and the editor matches the *TOPICS.CONF* artboard side by side at 390×844.

## 9. Open questions

None.

## 10. Decisions taken

- **D1 — Topic names become settings (reverses 003 D2).** Owner, 2026-11-19, by adding *TOPICS.CONF* to the mockup. A firmware with other names, or a second station on the shared public broker, no longer needs a new build.
- **D2 — "#" and "+" are refused in every name, received ones too.** The mockup allows them in received topics, but each topic is matched to exactly one feature by its exact name; a wildcard would match several and the app could not tell which reading arrived. The status line says so (FR-2.j).
- **D3 — The prefix is used exactly as typed.** Adding a "/" automatically would surprise an installer whose firmware has none; the full name is visible in each row, so a missing "/" shows before saving.
- **D4 — Duplicate full names are refused (FR-2.f).** Not in the mockup; two topics on one name would send the same message to two features.
- **D5 — Leaving the editor drops unsaved edits without asking.** The mockup has no confirmation; the saved set is untouched, so nothing is lost but the typing.
- **D6 — The editor covers the whole screen, without the top bar's online indicator or the bottom bar.** As in the artboard: the top bar keeps the "~/mqtt$" prompt and shows "← MQTT" where the indicator was.

# 008 — Web version: the app in a browser, over MQTT on WebSocket

Status: built · Depends on: `001-foundation` … `007-original-style` (built)
Followed by: `009-responsive-layout` (the layout for every window size; required before the web version
is released, FR-1.d). No design artboard: every screen keeps its artboards; the new settings rows follow
the existing rows' look in each style.
Revised 2026-11-20 by D12 (owner): fully MQTT, the transport fixed per platform (WSS on `/mqtt` in a
browser, plain TCP installed), no transport or ruta rows, no local-network release. Struck bullets and
decisions below keep their original text.

## 1. Context and objective

The app runs on Android and Windows. The owner wants the same app in a browser, so the station can be
watched and the gate driven from any computer without installing anything. Four things stop the
current app from doing that; this spec owns the first three and requires the fourth from 009:

- **The connection.** The app and the station talk plain MQTT over TCP (002 D4). A browser cannot open
  a raw TCP connection; it reaches a broker only through MQTT over WebSocket ("ws"), and a page served
  over https may only use the encrypted form ("wss"): browsers block an unencrypted connection from a
  secure page. So the browser version needs a different transport, a WebSocket path, and other ports.
  Both public brokers this project has used (`broker.hivemq.com`, the installed app's default, and
  `broker.emqx.io`, the station's) serve the same topics on TCP, ws and wss at once (D3, checked
  2026-11-20), so **the station keeps its firmware**: it publishes over TCP, the browser receives over
  wss, and the other way round (FR-5). The browser starts on the station's broker (D7).
- **Storage.** The installed app keeps its settings, topic set and history as files in its own folder.
  A browser page has no such folder; it gets a small per-site store that the user can clear. FR-4 says
  what survives and what happens when the browser refuses.
- **Building and serving.** A browser version is a set of static files served from a web address. The
  first release is served on the local network only (D9). *Superseded by D12: no release or hosting
  step in this spec.*
- **Layout.** The owner tried a Linux desktop build earlier and it looked like the Android layout
  stretched or pinned in the middle of the window: the phone column of 001 FR-3.a. A browser window is
  any size, so the web version is not done until it lays out by window size (FR-1.d, owned by 009).

Everything else (screens, copy, rules, both styles) is the same as in 001–007.

**Objective:** a person opens the app's web address in a desktop or phone browser on the local network,
the app connects to the station's broker over WebSocket (WSS, D12), and every screen works as on the phone and
fits the window, with readings and gate commands flowing between the browser and the unchanged station.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Opens the web address to watch readings and drive the gate from a computer. |
| Installer | Sets the broker and port (~~picks the transport and path; serves the built files on the local network~~, D12). |

## 3. User stories

- As an operator, I want to open a web address and see the live panel, so that I can watch the station from any computer.
- As an operator, I want the page to use my whole window, so that a laptop doesn't show a phone screen in the middle.
- As an operator, I want my settings and history to be there when I reopen the page, so that the browser works like the phone.
- ~~As an installer, I want to choose TCP, WS or WSS and the WebSocket path, so that I can reach any broker from any network.~~ (D12)
- As an owner, I want the station's firmware left alone, so that the web version costs no trip to the hardware.

## 4. Functional requirements

### FR-1 — Running in a browser

The browser version is the same app, not a second one: each rule of 001–007 holds unless this spec
or 009 names it.

- (a) WHEN a browser opens the app's web address, the app shall show the Panel with the top bar and the tab bar (001 FR-2.b, 002 FR-6).
- (b) WHERE the app runs in a browser, the app shall show "ClimaNet" as the title of the browser tab.
- (c) WHERE the app runs in a browser, the app shall apply every rule of 001–007 except 001 FR-1.b (there is no launcher), 001 FR-3.a (replaced by 009) and 002 FR-1.a (replaced by FR-3.a).
- (d) WHERE the app runs in a browser, the app shall lay out every screen by the window's width as 009 FR-1 to FR-4 define, never as a fixed phone column in the Tech style.

### FR-2 — Transport

Three ways to reach a broker: "TCP" (plain MQTT, what the station uses), "WS" (MQTT over WebSocket)
and "WSS" (MQTT over encrypted WebSocket). WS and WSS need a path on the broker ("ruta"; `/mqtt` on
both public brokers). The ports differ per broker and transport, so picking a transport fills in the
port for the two brokers this project knows: `broker.hivemq.com` TCP 1883, WS 8000, WSS 8884;
`broker.emqx.io` TCP 1883, WS 8083, WSS 8084 (D4). The choice is offered on the installed app too: WS
and WSS get a phone through networks that block port 1883 (D6).

*D12 replaces the choice:* a browser always uses WSS on `/mqtt`, the installed app plain MQTT over TCP,
and the installer types the port as before 008. FR-2.a–g and FR-2.k are struck; FR-2.l–n say what holds.

- ~~(a) The app shall show in [CONFIG] a "transporte" row with the choice "TCP", "WS" and "WSS", between the "broker" and "puerto" rows.~~ Replaced by FR-2.n (D12).
- ~~(b) WHERE the app runs in a browser, the app shall leave "TCP" out of the "transporte" choice.~~ Replaced by FR-2.l (D12).
- ~~(c) WHILE the transport shown is "WS" or "WSS", the app shall show a "ruta" field under "puerto".~~ Replaced by FR-2.n (D12).
- ~~(d) WHILE the transport shown is "TCP", the app shall hide the "ruta" field.~~ Replaced by FR-2.n (D12).
- ~~(e) WHILE the broker field reads `broker.hivemq.com` or `broker.emqx.io`, WHEN the user picks a transport, the app shall put that broker's port for the picked transport in the port field.~~ Superseded by D12: no transport to pick; the port is typed (002 FR-1).
- ~~(f) IF the transport is "WS" or "WSS" and the "ruta" field does not start with "/" or contains a space when "[ CONECTAR ]" is tapped, THEN the app shall show "Ruta inválida" under the field instead of connecting.~~ Superseded by D12: the path is fixed.
- ~~(g) IF the page was loaded over https and the transport is "WS" when "[ CONECTAR ]" is tapped, THEN the app shall show "Página https: usa WSS" under the "transporte" row instead of connecting.~~ Superseded by D12: a browser always uses WSS.
- (h) WHEN a connection attempt over WS or WSS starts, the app shall add the line "$ mqtt connect `ws|wss`://`<broker>`:`<port>``<ruta>`" to the terminal log instead of 002 FR-5.a's line.
- (i) IF a connection attempt over WS or WSS fails, THEN the app shall show "No se pudo conectar a `ws|wss`://`<broker>`:`<port>``<ruta>`" instead of 002 FR-2.g's text.
- (j) WHILE connected over WS or WSS, the app shall show the latency, message count and since of 002 FR-2.e–f and FR-2.l as it does over TCP.
- ~~(k) WHERE the style is Original, the app shall show "Transporte" and "Ruta" rows in the Original Conexión settings card, with the choices, port filling and checks of FR-2.b–g.~~ Replaced by FR-2.n (D12).
- (l) WHERE the app runs in a browser, the app shall connect over WSS at the path `/mqtt` on the port in the port field.
- (m) WHERE the app is installed, the app shall connect over plain MQTT on TCP on the port in the port field.
- (n) The app shall show in the Conexión settings of both styles the broker, port and client ID fields, the port editable as in 002 FR-1, and no transport or ruta row.

### FR-3 — Settings

The transport and path are saved with the other broker settings. An installed app that saved its
settings before this spec has no transport in them; it keeps connecting the way it did. In a browser
the client ID is never saved: two tabs sharing one saved ID would push each other off the broker
forever (D8).

*Since D12* the transport and path are no longer settings: nothing saves them, and a file that still holds
them (written by the 008 build) loads with them ignored (FR-3.i). The transport and ruta named in FR-3.a–c
are the fixed ones of FR-2.l–m.

- (a) WHEN the app starts in a browser with no saved settings, the app shall use broker `broker.emqx.io`, transport "WSS", port `8084` and ruta `/mqtt`.
- (b) WHEN the installed app starts with saved settings that hold no transport, the app shall use transport "TCP" and ruta `/mqtt` with the saved broker, port and client ID.
- (c) WHEN the installed app starts with no saved settings, the app shall use transport "TCP" and ruta `/mqtt` with 002 FR-1.a's broker, port and client ID.
- ~~(d) WHEN the user taps "[ CONECTAR ]", the app shall save the transport and ruta shown with the other settings (002 FR-1.b).~~ Superseded by D12.
- ~~(e) WHILE connected, the app shall apply a changed transport or ruta only at the next "[ CONECTAR ]" (002 FR-1.g).~~ Superseded by D12.
- (f) WHEN a page load starts in a browser, the app shall use a new client ID `climanet-web-` followed by 4 random lowercase hex characters.
- (g) WHERE the app runs in a browser, the app shall leave the client ID out of the saved settings.
- ~~(h) WHEN the user picks a style (007 FR-1.c), the app shall keep the saved transport and ruta.~~ Superseded by D12: there is no transport or ruta to keep.
- (i) WHEN the app starts with saved settings that hold a transport or a ruta, the app shall ignore them and use the saved broker, port and style.

### FR-4 — Storage in a browser

A browser keeps data per site and per browser profile, and the user or a private window can refuse
or wipe it. The app must never stop working because of that; it only forgets.

- (a) WHERE the app runs in a browser, WHEN the page is opened again in the same browser profile, the app shall restore the settings, topic set and history saved before (002 FR-1.b, 006 FR-1.d, 005 FR-1.e).
- (b) WHERE the app runs in a browser, WHEN the page is hidden (another tab, a minimised window, the tab closed), the app shall save the history.
- (c) IF the browser refuses to store data, THEN the app shall add the line "-- no se pudo guardar" to the terminal log, once per page load.
- (d) IF the browser refuses to store data, THEN the app shall keep the settings, topic set and history of the current page load in memory and keep working with them.
- (e) WHERE the app is installed, the app shall restore the settings (with 007's style), topic set and history saved by the version before this spec.

### FR-5 — Station across transports

The station is not touched: it stays on plain TCP (002 D4). These bullets are what makes that safe.

- (a) WHILE connected over WS or WSS, the app shall receive the messages a client connected over TCP publishes on the same broker and topics.
- (b) WHILE connected over WS or WSS, the app shall publish its gate commands so that a client connected over TCP on the same broker and topics receives them.

## 5. Non-functional requirements

- **Security:** WSS encrypts the browser's link to the broker and the browser refuses a broker whose certificate it does not trust; the station's link stays plain TCP (D2). ~~The site is served on the local network only (D9);~~ D12 drops the hosting step; a public address would put gate control one click away from anyone holding the link and needs the owner's explicit yes first.
- **Privacy:** the built site loads nothing from third-party servers at run time; the only outside connection is the broker (plan D7).
- **Durability:** a browser keeps up to the last minute of history when the tab is killed without being hidden, the same bound as the installed app (005 plan D4).
- **Size:** the first load's transfer is measured and recorded at the live check (T10); there is no target until the owner sets one.
- **Language:** new copy in Spanish (Chile); terminal voice in Tech (001 D7), plain words in Original (007).

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| ~~Page served over http (the local network)~~ | ~~WS and WSS both allowed; FR-2.g does not apply.~~ (D12) |
| ~~Page served over https (a later public address)~~ | ~~WS refused with "Página https: usa WSS" (FR-2.g).~~ (D12) |
| Browser on a broker with no WSS listener at `/mqtt` | Connection fails with the URL line (FR-2.i); the log shows the attempt (FR-2.h). |
| ~~Picks a transport on a private broker (not in the port table)~~ | ~~Port field left as it is (FR-2.e); the installer types it.~~ (D12) |
| ~~Ruta `mqtt` (no slash)~~ | ~~"Ruta inválida" (FR-2.f).~~ (D12) |
| ~~Ruta `/`~~ | ~~Valid; some brokers serve WebSocket at the root.~~ (D12) |
| Two tabs of the app open in one browser | Each has its own client ID (FR-3.f), both stay connected. Both write history; the last save wins and each only recorded while it was open. |
| User edits the client ID in a browser | Used for this page load; the next load gets a new one (FR-3.f–g). |
| Private window, or site data blocked | Works for the session, "-- no se pudo guardar" once (FR-4.c–d); nothing is restored next time. |
| User clears the site's data | Next load starts from the FR-3.a defaults and empty history. |
| Browser storage full | Same as refused (FR-4.c–d); the week of history stays under 1 MB (005 NFR), far below a browser's per-site store. |
| Tab killed without being hidden (crash) | Up to one minute of history lost (005's one-minute save). |
| Settings saved by the 008 build (with `transport` and `path`) | Loaded with those keys ignored (FR-3.i); a browser that had WS saved now uses WSS on the saved port, which the user corrects if that broker's WSS port differs. |
| Installed app after updating to this version | Saved settings have no transport → TCP, the same connection and style as before (FR-3.b, FR-4.e). |
| ~~Style switched after picking WSS~~ | ~~Transport and ruta kept (FR-3.h).~~ (D12) |
| Browser back button | Leaves the page (the app has one address); unsaved topic edits are dropped as when leaving the editor (006 D5). |

## 7. Out of scope

- The layout for each window size — `009-responsive-layout` (required by FR-1.d).
- Changing the station's firmware — not needed (FR-5, D3).
- The installed app's default broker (`broker.hivemq.com`, not the station's) — `specs/backlog.md`.
- A public https address — `specs/backlog.md`; only after the owner's explicit yes (D9, D12).
- Broker login (username/password) — unowned (002 D4); a browser would have to hold the password in the page.
- Installing the web version as an offline app (PWA) and working offline — unowned; with no broker there is nothing to show.
- One address per tab (deep links, browser back between tabs) — unowned.

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean, `flutter test` passes, the browser-only tests pass in a browser, and the web build succeeds;
- the built site, served over http ~~on the local network~~ (D12), connects to `broker.emqx.io` over ~~WS and~~ WSS (D12), shows readings published by a TCP client, and a gate command from the browser reaches that TCP client;
- with 009 built, the served site fits a phone, a tablet-sized and a full-screen desktop browser window (FR-1.d);
- the installed app on Android or Windows still connects over TCP with the settings it saved before this spec.

## 9. Open questions

- ~~[NEED CLARIFICATION] Q1 (affects FR-1, FR-2, FR-3, FR-4, FR-5, T01–T10) Stack: Flutter web from the same codebase, a separate web app, or a generic MQTT web client.~~ → D5
- ~~[NEED CLARIFICATION] Q2 (affects FR-3.a, T02) Default broker in the browser: `broker.hivemq.com` or `broker.emqx.io`.~~ → D7
- ~~[NEED CLARIFICATION] Q3 (affects FR-3.a, FR-3.d, T02, T05) Client ID in a browser: saved, or new at every page load.~~ → D8
- ~~[NEED CLARIFICATION] Q4 (affects FR-2.a, FR-2.b, T06) Transport choice on the installed app too, or browser only.~~ → D6
- ~~[NEED CLARIFICATION] Q5 (affects T10) Hosting: local network only, or a public https address.~~ → D9

## 10. Decisions taken

- **D1 — The spec is stack-neutral; the stack is D5 and plan D1.** Every bullet above holds for any browser app.
- **D2 — WSS reverses 002 D4 for the browser only.** A secure page cannot use unencrypted WebSocket, so TLS to the broker is required whenever the site is served over https. The station keeps plain TCP; 002 D4's accepted risk (anyone can publish on the public broker) is unchanged.
- **D3 — The station needs no change.** A broker serves one topic space to all its listeners: a message published over TCP reaches subscribers on WS and WSS, and the other way round. Checked 2026-11-20 for the WebSocket upgrade (HTTP 101 with subprotocol `mqtt`) on `broker.hivemq.com` ws 8000 and wss 8884 and `broker.emqx.io` ws 8083 and wss 8084, all at path `/mqtt`; the message-level proof is FR-5's live check (T10).
- ~~**D4 — A port table for the two known brokers, nothing for others.** Picking WSS with port 1883 still in the field would be the first failure every installer hits; the two brokers this project has used cover the real cases, and a private broker's ports are only known to its installer.~~ Superseded by D12: no transport to pick, the port is typed.
- **D5 — Flutter web from the same codebase.** Owner, 2026-11-20 (Q1, the recommendation of plan D1), with one condition: real responsiveness. A Linux build the owner tried showed the Android layout stretched or pinned in the window; the web version must lay out by window size on every non-phone target (FR-1.d, 009).
- ~~**D6 — The transport choice is on every platform.** Owner, 2026-11-20 (Q4, recommended). WS/WSS reaches the broker from networks that block 1883, and the same MQTT library does it on Android and Windows.~~ Superseded by D12.
- **D7 — The browser starts on `broker.emqx.io`, WSS 8084, `/mqtt`.** Owner, 2026-11-20 (Q2). It is the broker the station's sketch publishes to, so a first-time browser user sees live data without typing. The installed app's default (`broker.hivemq.com`, 002 FR-1.a) is left alone here and listed in the backlog.
- **D8 — A new client ID at every page load, never saved in a browser.** Owner, 2026-11-20 (Q3, recommended). Two tabs can't collide (1 in 65 536 per pair), and nothing stale is left in storage. It can still be edited for the page load.
- ~~**D9 — Local network only for the first release.** Owner, 2026-11-20 (Q5). The site is served over http from a computer on the station's network; a public https address waits for the owner's explicit yes later (backlog).~~ Superseded by D12: no release step here.
- ~~**D10 — The "transporte" row sits between "broker" and "puerto"** because the port depends on it (FR-2.e). In Original the same order: "Broker", "Transporte", "Puerto", "Ruta", "Client ID".~~ Superseded by D12: no transporte or ruta row.
- **D11 — Saving on hide replaces saving on pause in a browser.** A browser reports a hidden page reliably, also when the tab is closed; it does not report "pause" or "detach" the way a phone does. The one-minute save (005) stays on every platform.
- **D12 — Fully MQTT: the transport is fixed per platform; no local-network release.** Owner, 2026-11-20
  (via the coordinator): "We will use fully MQTT", so the user-facing transport settings and the LAN
  hosting are not needed. A browser connects over WSS at `/mqtt` (the only way a page reaches a broker),
  the installed app over plain MQTT on TCP as before 008 (FR-2.l–m). Conexión shows no transport or ruta
  row in either style; the port stays editable as before 008, 1883 installed and 8084 in a browser by
  default (FR-2.n). Transport and path leave the saved settings and `Settings.copyWith`; a file that still
  holds them loads with them ignored (FR-3.i). The README's serve section and the release step (T11) are
  dropped. Supersedes D4, D6, D9 and D10, FR-2.a–g, FR-2.k, FR-3.d, FR-3.e and FR-3.h; FR-2.h–j and
  FR-5 hold for the browser's WSS link.

### Taken while building

- **FR-1.a, FR-1.b, FR-1.c, FR-3.a, FR-3.f, FR-3.g, FR-4.a, FR-4.b, FR-4.c, FR-4.d** — browser check (T09), 2026-11-20, by the build agent: the release build (`--no-web-resources-cdn`) served on `127.0.0.1:8080`, driven in headless Brave 157 (Chromium) over the DevTools protocol at 390×844, a fresh profile each run with a random topic prefix (`cn-live-…/`) saved before the first load, readings published by a plain-TCP client on `broker.emqx.io:1883`. Tab title "ClimaNet" (FR-1.b); the Panel first with the top bar and the tab bar, connected over WSS (FR-1.a). Conexión showed `broker.emqx.io`, WS/WSS only, `8084`, `/mqtt` and `climanet-web-ef99` (FR-3.a); the CONNACK id changed across a reload (`220a` → `bd3a`, FR-3.f) and the stored settings held no client ID (FR-3.g). WS picked + "[ CONECTAR ]" → `ws://broker.emqx.io:8083/mqtt`, reload → the same line (FR-4.a). Three readings → Historial "rx_msgs 3"; switching to another tab made the page hidden and wrote `climanet/history.json`; closing the tab and opening the address in a new one → "rx_msgs 3" (FR-4.a–b). The four Tech tabs, the topic editor and back, "ORIGINAL", the four Original tabs (the Transporte row showing WSS), the Original topic editor and back, then "Tech" again: everything worked (FR-1.c); the rest of this sentence was evidence for a bullet D12 struck and is under "Superseded by D12" below. With site data blocked (`localStorage` throws `SecurityError`): the app loaded, connected, and "[ CONECTAR ]" logged "-- no se pudo guardar" and connected anyway (FR-4.c–d). Firefox was not used: no driver installed here; the task named it only as the browser to open.
- **FR-5.a, FR-5.b; NFR Size; FR-3.b and FR-4.e live** — live check (T10), 2026-11-20, by the build agent: `flutter build web --release --no-web-resources-cdn` served with `python3 -m http.server 8080 --bind 0.0.0.0 -d build/web` (stopped after), driven in headless Brave 157 over the DevTools protocol at 390×844; a TCP 1883 client written for the check (raw MQTT 3.1.1, deleted after), a fresh random prefix `cn-t10-<6 hex>/` per run saved in the page's storage. On `broker.emqx.io` WS 8083 and WSS 8084, and on `broker.hivemq.com` WS 8000 and WSS 8884, all at `/mqtt`: the TCP client published `compuerta/modo` manual (retained, cleared after), temperatura, humedad and `estado` Cerrado → the Panel showed the temperature and humidity and CERRADA (FR-5.a); "> ABRIR" tapped in the browser → the TCP client received `<prefix>compuerta/set` = `abrir` (FR-5.b). 4 of 4 both ways; hivemq WS dropped once on the first pass (connected, then "SIN CONEXIÓN" before the readings) and passed on the next two runs, so a public-broker blip, not the app. The https check (a bullet D12 struck) is under "Superseded by D12" below. First load (empty profile, cache off): 22 requests, 10.36 MB transferred, uncompressed because `http.server` doesn't compress; the bulk is `canvaskit/chromium/canvaskit.wasm` 5.8 MB and `main.dart.js` 2.6 MB (2.2 MB and 0.76 MB gzipped). Installed app: the Android emulator held a pre-008 build whose `settings.json` was `{"broker":"broker.emqx.io","port":1883,"clientId":"climanet-app-b1b5"}` (no transport, no style); this branch's debug build installed over it → Conexión showed TCP, `broker.emqx.io`, 1883, `climanet-app-b1b5`, Tech, CONECTADO, and the file was unchanged (FR-3.b, FR-4.e). The emulator's APK and files were put back afterwards (same APK checksum) and the emulator shut down.
- **FR-1.d, FR-1.a on the local network** — LAN check (T11), 2026-11-20, by the build agent: the release build with 009 in, served with `python3 -m http.server 8080 --bind 0.0.0.0 -d build/web` at `http://192.168.1.169:8080` (stopped after; only this PC made requests), opened in headless Brave at 390×844, 768×1024 and 1920×1080: bottom bar and one column, rail and one column, rail and two columns, as 009 lays them out (FR-1.d); each opened on the Panel connected over WSS (FR-1.a), showed a TCP client's readings under a random prefix and sent `compuerta/set` = `abrir` to it. Release OK'd by the owner on 2026-11-20 (via the coordinator) on the three screenshots. The local-network release itself was then dropped by D12 (same day); the check stands as the evidence for FR-1.d and FR-1.a.

### Superseded by D12

Live-check results recorded on 2026-11-20 for bullets D12 struck, moved here word for word from the
entries above so the history stays and the struck bullets are not counted as checked:

- From T09, by the build agent: "everything worked, and transport and ruta stayed WSS `/mqtt` across both style switches (FR-1.c, FR-3.h)."
- From T10, by the build agent: "FR-2.g: the same build over https on `localhost:8443` (a throwaway `openssl` self-signed cert, accepted by the browser) → connected over the WSS default; WS picked, "[ DESCONECTAR ]", "[ CONECTAR ]" → "Página https: usa WSS" under "transporte", and no `ws://` connect line."

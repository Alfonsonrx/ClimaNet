# 008 — Web version: the app in a browser, over MQTT on WebSocket

Status: draft · Depends on: `001-foundation` … `006-topic-config` (built); `007-original-style` if built first (plan D9)
Followed by: `009-wide-layout` (the layout for wide windows). No design artboard: every screen keeps its
*Tech / ASCII* artboard; the two new [CONFIG] rows follow the existing rows' look.

## 1. Context and objective

The app runs on Android and Windows. The owner wants the same app in a browser, so the station can be
watched and the gate driven from any computer without installing anything. Three things stop the
current app from doing that, and this spec owns all three:

- **The connection.** The app and the station talk plain MQTT over TCP (002 D4). A browser cannot open
  a raw TCP connection; it reaches a broker only through MQTT over WebSocket ("ws"), and a page served
  over https may only use the encrypted form ("wss"): browsers block an unencrypted connection from a
  secure page. So the browser version needs a different transport, a WebSocket path, and other ports.
  Both public brokers this project has used (`broker.hivemq.com`, the app's default, and
  `broker.emqx.io`, the station's) serve the same topics on TCP, ws and wss at once (D3, checked
  2026-11-20), so **the station keeps its firmware**: it publishes over TCP, the browser receives over
  wss, and the other way round (FR-5).
- **Storage.** The installed app keeps its settings, topic set and history as files in its own folder.
  A browser page has no such folder; it gets a small per-site store that the user can clear. FR-4 says
  what survives and what happens when the browser refuses.
- **Building and serving.** A browser version is a set of static files served from a web address
  (plan §3, D7).

Everything else (screens, copy, rules, the terminal look) is the same as in 001–006. The layout stays
the phone column 480 px wide (001 FR-3.a) until `009-wide-layout`.

**Objective:** a person opens the app's web address in a desktop or phone browser, the app connects
to the station's broker over WebSocket, and every screen works as on the phone, with readings and
gate commands flowing between the browser and the unchanged station.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Opens the web address to watch readings and drive the gate from a computer. |
| Installer | Picks the transport, port and path for the broker; serves the built files. |
| Owner | Decides the stack, the hosting and the defaults (§9) before the build. |

## 3. User stories

- As an operator, I want to open a web address and see the live panel, so that I can watch the station from any computer.
- As an operator, I want my settings and history to be there when I reopen the page, so that the browser works like the phone.
- As an installer, I want to choose TCP, WS or WSS and the WebSocket path, so that I can reach any broker from any network.
- As an owner, I want the station's firmware left alone, so that the web version costs no trip to the hardware.

## 4. Functional requirements

### FR-1 — Running in a browser

The browser version is the same app, not a second one: each rule of 001–006 holds unless this spec
names it.

- (a) WHEN a browser opens the app's web address, the app shall show the Panel with the top bar and the bottom bar (001 FR-2.b, 002 FR-6).
- (b) WHERE the app runs in a browser, the app shall show "ClimaNet" as the title of the browser tab.
- (c) WHERE the app runs in a browser, the app shall apply every rule of 001–006 except 001 FR-1.b (there is no launcher) and 002 FR-1.a (replaced by FR-3.a).

### FR-2 — Transport

Three ways to reach a broker: "TCP" (plain MQTT, what the station uses), "WS" (MQTT over WebSocket)
and "WSS" (MQTT over encrypted WebSocket). WS and WSS need a path on the broker ("ruta"; `/mqtt` on
both public brokers). The ports differ per broker and transport, so picking a transport fills in the
port for the two brokers this project knows: `broker.hivemq.com` TCP 1883, WS 8000, WSS 8884;
`broker.emqx.io` TCP 1883, WS 8083, WSS 8084 (D4).

- (a) The app shall show in [CONFIG] a "transporte" row with the choice "TCP", "WS" and "WSS", between the "broker" and "puerto" rows. (Q4)
- (b) WHERE the app runs in a browser, the app shall leave "TCP" out of the "transporte" choice.
- (c) WHILE the transport shown is "WS" or "WSS", the app shall show a "ruta" field under "puerto".
- (d) WHILE the transport shown is "TCP", the app shall hide the "ruta" field.
- (e) WHILE the broker field reads `broker.hivemq.com` or `broker.emqx.io`, WHEN the user picks a transport, the app shall put that broker's port for the picked transport in the port field.
- (f) IF the transport is "WS" or "WSS" and the "ruta" field does not start with "/" or contains a space when "[ CONECTAR ]" is tapped, THEN the app shall show "Ruta inválida" under the field instead of connecting.
- (g) IF the page was loaded over https and the transport is "WS" when "[ CONECTAR ]" is tapped, THEN the app shall show "Página https: usa WSS" under the "transporte" row instead of connecting.
- (h) WHEN a connection attempt over WS or WSS starts, the app shall add the line "$ mqtt connect `ws|wss`://`<broker>`:`<port>``<ruta>`" to the terminal log instead of 002 FR-5.a's line.
- (i) IF a connection attempt over WS or WSS fails, THEN the app shall show "No se pudo conectar a `ws|wss`://`<broker>`:`<port>``<ruta>`" instead of 002 FR-2.g's text.
- (j) WHILE connected over WS or WSS, the app shall show the latency, message count and since of 002 FR-2.e–f and FR-2.l as it does over TCP.

### FR-3 — Settings

The transport and path are saved with the other broker settings. An installed app that saved its
settings before this spec has no transport in them; it keeps connecting the way it did.

- (a) WHEN the app starts in a browser with no saved settings, the app shall use broker `broker.hivemq.com`, transport "WSS", port `8884`, ruta `/mqtt` and client ID `climanet-web-` followed by 4 random lowercase hex characters. (Q2, Q3)
- (b) WHEN the installed app starts with saved settings that hold no transport, the app shall use transport "TCP" and ruta `/mqtt` with the saved broker, port and client ID.
- (c) WHEN the installed app starts with no saved settings, the app shall use transport "TCP" and ruta `/mqtt` with 002 FR-1.a's broker, port and client ID.
- (d) WHEN the user taps "[ CONECTAR ]", the app shall save the transport and ruta shown with the broker, port and client ID (002 FR-1.b).
- (e) WHILE connected, the app shall apply a changed transport or ruta only at the next "[ CONECTAR ]" (002 FR-1.g).

### FR-4 — Storage in a browser

A browser keeps data per site and per browser profile, and the user or a private window can refuse
or wipe it. The app must never stop working because of that; it only forgets.

- (a) WHERE the app runs in a browser, WHEN the page is opened again in the same browser profile, the app shall restore the settings, topic set and history saved before (002 FR-1.b, 006 FR-1.d, 005 FR-1.e).
- (b) WHERE the app runs in a browser, WHEN the page is hidden (another tab, a minimised window, the tab closed), the app shall save the history.
- (c) IF the browser refuses to store data, THEN the app shall add the line "-- no se pudo guardar" to the terminal log, once per page load.
- (d) IF the browser refuses to store data, THEN the app shall keep the settings, topic set and history of the current page load in memory and keep working with them.
- (e) WHERE the app is installed, the app shall restore the settings, topic set and history saved by the version before this spec.

### FR-5 — Station across transports

The station is not touched: it stays on plain TCP (002 D4). These bullets are what makes that safe.

- (a) WHILE connected over WS or WSS, the app shall receive the messages a client connected over TCP publishes on the same broker and topics.
- (b) WHILE connected over WS or WSS, the app shall publish its gate commands so that a client connected over TCP on the same broker and topics receives them.

## 5. Non-functional requirements

- **Security:** WSS encrypts the browser's link to the broker and the browser refuses a broker whose certificate it does not trust; the station's link stays plain TCP (D2). A public web address does not add a new way in (anyone can already publish to the gate topics on the public broker, 002 D4), but it puts gate control one click away from anyone holding the link (Q5).
- **Privacy:** the built site loads nothing from third-party servers at run time; the only outside connection is the broker (plan D7).
- **Durability:** a browser keeps up to the last minute of history when the tab is killed without being hidden, the same bound as the installed app (005 plan D4).
- **Size:** the first load's transfer is measured and recorded at the live check (T09); there is no target until the owner sets one.
- **Language:** new copy in Spanish (Chile), terminal voice (001 D7).

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| Page served over http (a LAN or local server) | WS and WSS both allowed; FR-2.g does not apply. |
| Page served over https, user picks WS | Refused with "Página https: usa WSS" (FR-2.g). |
| Picks WSS on a broker with no WebSocket listener | Connection fails with the URL line (FR-2.i); the log shows the attempt (FR-2.h). |
| Picks a transport on a private broker (not in the port table) | Port field left as it is (FR-2.e); the installer types it. |
| Ruta `mqtt` (no slash) | "Ruta inválida" (FR-2.f). |
| Ruta `/` | Valid; some brokers serve WebSocket at the root. |
| Two tabs of the app open in one browser | Both share the stored settings; with a saved client ID they would push each other off the broker in turns (Q3). Both write history; the last save wins and each only recorded while it was open. |
| Private window, or site data blocked | Works for the session, "-- no se pudo guardar" once (FR-4.c–d); nothing is restored next time. |
| User clears the site's data | Next load starts from the FR-3.a defaults and empty history. |
| Browser storage full | Same as refused (FR-4.c–d); the week of history stays under 1 MB (005 NFR), far below a browser's per-site store. |
| Tab killed without being hidden (crash) | Up to one minute of history lost (005's one-minute save). |
| Installed app after updating to this version | Saved settings have no transport → TCP, the same connection as before (FR-3.b). |
| Phone browser | Same as desktop; the 480 px column already fits a phone. |
| Browser back button | Leaves the page (the app has one address); unsaved topic edits are dropped as when leaving the editor (006 D5). |

## 7. Out of scope

- The layout for wide windows — `009-wide-layout`.
- Changing the station's firmware — not needed (FR-5, D3).
- Broker login (username/password) — unowned (002 D4); a browser would have to hold the password in the page.
- Installing the web version as an offline app (PWA) and working offline — unowned; with no broker there is nothing to show.
- One address per tab (deep links, browser back between tabs) — unowned.
- Hosting the site publicly — decided by Q5; T10 does it only after the answer.
- The Original style's two new [CONFIG] rows — plan D9 (built here only if 007 is built first).

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean, `flutter test` passes, the browser-only tests pass in a browser, and the web build succeeds;
- the built site, served over http on the local network and over https (Q5), connects to the broker over WS and WSS, shows readings published by a TCP client, and a gate command from the browser reaches that TCP client;
- the installed app on Android or Windows still connects over TCP with the settings it saved before this spec.

## 9. Open questions

- [NEED CLARIFICATION] Q1 (affects FR-1, FR-2, FR-3, FR-4, FR-5, T01–T10) **Stack.** Plan D1 recommends building the browser version from the same Flutter codebase (Flutter web). The alternatives are a separate web app (HTML/JS with an MQTT library) or no app at all (a generic MQTT web client). The trade-offs are in plan D1. Nothing is built until the owner picks one.
- [NEED CLARIFICATION] Q2 (affects FR-3.a, T02) **Default broker in the browser.** `broker.hivemq.com` (WSS 8884) keeps the browser in line with the installed app's default (002 FR-1.a); `broker.emqx.io` (WSS 8084) is the broker the station's sketch publishes to, so a first-time browser user would see live data with no typing. Recommended: `broker.emqx.io`, and ask whether 002 FR-1.a should follow (that is 002's change, not this spec's).
- [NEED CLARIFICATION] Q3 (affects FR-3.a, FR-3.d, T02, T05) **Client ID in a browser.** Saving it like the installed app means two open tabs share one ID, and the broker drops one each time the other reconnects (they fight forever with auto-reconnect). Recommended: a new random `climanet-web-xxxx` at every page load, editable for the session but not saved; FR-3.d then saves everything but the client ID in a browser.
- [NEED CLARIFICATION] Q4 (affects FR-2.a, FR-2.b, T06) **Transport choice on the installed app too?** Recommended yes: WS/WSS gets a phone through networks that block port 1883 (schools, offices), and the same MQTT library already does it on Android and Windows. The alternative keeps the installed app TCP-only and shows the "transporte" row only in a browser.
- [NEED CLARIFICATION] Q5 (affects T10, §5 Security) **Hosting.** Local network only (a static server on a PC, http, no certificate needed), or a public https address (GitHub Pages, Netlify or Cloudflare Pages; the repo has no remote yet). A public address puts gate control one click away from anyone with the link. Recommended: local network for the build round; public hosting only with the owner's explicit yes after seeing it work.

## 10. Decisions taken

- **D1 — The spec is stack-neutral; the stack is plan D1, pending Q1.** Every bullet above holds for any browser app, so the spec stays valid whatever the owner picks.
- **D2 — WSS reverses 002 D4 for the browser only.** A secure page cannot use unencrypted WebSocket, so TLS to the broker is required whenever the site is served over https. The station keeps plain TCP; 002 D4's accepted risk (anyone can publish on the public broker) is unchanged.
- **D3 — The station needs no change.** A broker serves one topic space to all its listeners: a message published over TCP reaches subscribers on WS and WSS, and the other way round. Checked 2026-11-20 for the WebSocket upgrade (HTTP 101 with subprotocol `mqtt`) on `broker.hivemq.com` ws 8000 and wss 8884 and `broker.emqx.io` ws 8083 and wss 8084, all at path `/mqtt`; the message-level proof is FR-5's live check (T09).
- **D4 — A port table for the two known brokers, nothing for others.** Picking WSS with port 1883 still in the field would be the first failure every installer hits; the two brokers this project has used cover the real cases, and a private broker's ports are only known to its installer.
- **D5 — The "transporte" row sits between "broker" and "puerto"** because the port depends on it (FR-2.e).
- **D6 — Saving on hide replaces saving on pause in a browser.** A browser reports a hidden page reliably, also when the tab is closed; it does not report "pause" or "detach" the way a phone does. The one-minute save (005) stays on every platform.

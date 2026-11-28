# Backlog — ClimaNet

Known work with no spec yet. When a spec is written for an item, remove it from here.

- **Installed app's default broker follows the station.** 002 FR-1.a starts the installed app on `broker.hivemq.com`, while the station's sketch publishes to `broker.emqx.io` (the browser already starts there, 008 D7). Changing it touches 002 FR-1.a and its tests; settings already saved are not affected. Found 2026-11-20 while writing 008.
- **Public https address for the web version.** 008 dropped its local-network release (008 D12, superseding D9). A public host (GitHub Pages, Netlify or Cloudflare Pages; the repo has no remote yet) needs the owner's explicit yes first, because it puts gate control one click away from anyone holding the link; the site uses WSS only (008 FR-2.l).
- **Original Panel card titles cut at 320 px with 130 % text.** "Humedad" and "Distancia" show as "Hume…" and "Distan…" (010 FR-4.e starts at 390 px). source: 011 round 1 review · target: unowned
- **Wide Tech Panel header at very large text.** The school logo and the text box keep their size, so by calculation (not tested) the header would overflow at 900 px above about 280 % text; 011 FR-4.a covers up to 130 %. source: 011 round 2 review · target: unowned
- **Opening distance differs on a fresh setup.** The sketch starts at 7 cm, while the app shows 20 cm until the broker reports a value. source: 012 T08 · target: unowned
- **Original wordmark looks flat on top.** `assets/images/climanet.png` is cut tight at its upper edge, so the tall letters lose their rounding. source: 012 T07 (seen in a rendered screenshot) · target: unowned
- **Tech temperature chart stops short.** At 390 px it ends about 16 px before the right edge, left of the "ahora" label. source: 012 T07 (seen in a rendered screenshot) · target: unowned
- **Tech log title sits on a darker patch.** The "[05] RX_LOG" title has a background that differs from the page where it crosses the border. source: 012 T07 (seen in a rendered screenshot) · target: unowned

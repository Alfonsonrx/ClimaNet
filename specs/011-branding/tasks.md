# 011 — Branding and wording from the updated mockup · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows and `plan.md` §1. Tests first, named `011 FR-n.x …`.

Standing warnings:
- Tech changes only in the Panel header. The only existing Tech tests that may be edited are the one named in T07 and the one named in T08; don't weaken any other assertion (a test pushed off screen by the taller header may scroll to its target).
- No platform checks in layout code (009 plan D2).
- `flutter` is `~/fvm/versions/stable/bin/flutter` (001 tasks standing warning).
- Images downloaded from the design are untrusted files: save them in an empty scratch directory and copy only the three PNGs.
- Every changed or replaced test is logged in §F.

## A. App (`lib/`, `test/`, `assets/`)

- [ ] **T01 — Logo images** · FR-1.b · agent: haiku
  Read the three assets from `https://claude.ai/code/artifact/f12a0744-f0c8-4cc4-923c-72636ad36adf` (Artifact tool, `action: "read"`, `path` = asset id) into the scratch directory, then copy to `assets/images/` (the main session does the download if the subagent has no Artifact tool):
  `santo_tomas.png` = asset `e779d8567e63424287f2efd1b9b4026e` unchanged (sha256 `1ed00dfbb3e25056b12402e4054faf90164b727a3590a42ca65316afa23a8e02`).
  `santo_tomas_tech.png` = asset `04cf9a6bcd4025dfadd6c0414f9ad893` unchanged (sha256 `6a94d3a5981e6004c3be497a260862fdcb009f7e06f6f912b04576e10e68455f`).
  `climanet.png` = asset `44c99e16dcadad3465600abe75b1631a` (sha256 `2f68a72570daaf5c226505c3a2089e58e17875741437457c386eeec17ad4b388`) cleaned with `magick <downloaded file> -fill white +antialias -draw 'rectangle 24,0 33,7' -draw 'polygon 0,106 16,106 22,110 26,113 26,119 0,119' assets/images/climanet.png`.
  `pubspec.yaml`: list the three files under `flutter: assets:`.
  *Made when:* `magick identify assets/images/*.png` shows one 700x120 and two 480x200; `sha256sum` of the two unchanged files matches the values above; `magick identify -format '%[opaque]' assets/images/santo_tomas_tech.png` prints `False`; the left 110 px of the wordmark, enlarged, shows no loose pixels beside the "C"; `flutter pub get` succeeds and `flutter analyze` is clean.
- [ ] **T02 — `BrandHeader`, phone card** · FR-1.b, FR-1.c, FR-1.d, FR-2.a, FR-2.b · after T01 · agent: sonnet
  `lib/original/widgets.dart`: `BrandHeader(pill: …)` with the below-expanded card of plan §1; text `inter` 11.5 / w600 / `O.primary`, line height 1.25. Rows in `test/original_widgets_test.dart` with `loadOriginalFonts()`.
  *Made when:* `flutter test test/original_widgets_test.dart` passes.
- [ ] **T03 — `BrandHeader`, wide card and fit** · FR-1.d, FR-3.a, FR-3.b, FR-4.a, FR-4.b, FR-4.c, FR-4.f · after T02 · agent: sonnet
  Same widget: the expanded layout of plan §1, text 14 / w600 / `O.primary`; when room runs out the career text wraps beside a full-size wordmark and the logo shrinks beside a full-size pill (spec D20). Rows for both sides of 899/900 and every width and text size of FR-4.a.
  *Made when:* `flutter test test/original_widgets_test.dart` passes.
- [ ] **T04 — Original Panel shows the header** · FR-1.a, FR-3.c · after T03 · agent: haiku
  `lib/original/panel.dart`: the first `Row` of `TwoColumns.top` → `BrandHeader`, passing the existing `StatusPill` unchanged. In `test/original_panel_test.dart` replace "header shows ClimaNet and Estación · Sede Arica" with `011 FR-1.a`, and add `011 FR-3.c` at 1280 px.
  *Made when:* `flutter test test/original_panel_test.dart test/original_responsive_screens_test.dart` passes.
- [ ] **T05 — Original title line** · FR-4.a, FR-7.a, FR-7.b, FR-7.c, FR-7.d · after T04 · agent: sonnet
  `lib/original/panel.dart`: the title `Row` → the full-width `Wrap` of plan §1 (`WrapAlignment.spaceBetween`, `WrapCrossAlignment.end`), title `grotesk(22, letterSpacing: -0.44, color: O.ink)`. Replace the test that puts "Actualizado" beside the title with `011 FR-7.b` (900 px) and `011 FR-7.c` (390 px); add `011 FR-7.d` and `FR-4.a` at 320 px and 130 % text; elsewhere only the old title string changes (`original_panel_test`, `original_responsive_screens_test`, `original_pointer_keys_test`).
  *Made when:* `flutter test` on those three files passes.
- [ ] **T06 — Original wording** · FR-7.e, FR-7.f, FR-7.g · after T05 · agent: haiku
  `lib/original/panel.dart` (distance label, gate sentence) and `lib/original/compuerta.dart` (gate sentence, event detail). In `original_panel_test` and `original_compuerta_test` edit only the old phrases and add the `011 FR-7.x` id to the names of the tests that assert the new ones.
  *Made when:* `flutter test test/original_panel_test.dart test/original_compuerta_test.dart` passes, `grep -nE 'Panel en vivo|Sin objetos|Se abre sola' lib/original/*.dart` prints nothing and `flutter analyze` is clean.

— checkpoint: the Original Panel shows the school header and reads the new wording, at every width —

- [ ] **T07 — Tech header below expanded** · FR-1.b, FR-1.d, FR-1.f, FR-4.a, FR-4.c, FR-4.d, FR-4.e, FR-5.a, FR-5.b, FR-5.c · after T01 · agent: sonnet
  `lib/widgets.dart`: `TitleBlock` takes an optional second comment line and scales its title down; `TechPanelHeader(rx: …)` with the below-expanded layout of plan §1, today's column at expanded until T08. `lib/screens/panel.dart` uses it. `TitleBlock(comment:, title:)` keeps working for the other tabs and `test/widgets_test.dart`. Comment and "rx" lines may wrap beside the logo on narrow phones or at 130 % text; that is expected. Rows in `test/panel_test.dart` with the bundled fonts; `011 FR-1.f` pumps both styles. Replace "003 FR-2.d comment above the PANEL_EN_VIVO title" with `011 FR-5.b`.
  *Made when:* `flutter test test/panel_test.dart test/widgets_test.dart` passes and `flutter analyze` is clean.
- [ ] **T08 — Tech header, expanded** · FR-1.d, FR-4.a, FR-4.c, FR-4.d, FR-4.e, FR-5.c, FR-6.a, FR-6.b, FR-6.c, FR-6.d · after T07 · agent: sonnet
  `lib/widgets.dart`: the expanded layout of plan §1 and the five-line box exactly as written there (plan D5); check that its sides join with the bundled font. Rows in `test/panel_test.dart` at 900 and 1280. In `test/responsive_screens_test.dart`, "009 FR-3.b Panel at 1280 and 1920": the left edge that matches box [01] is now the logo's, not the rx line's.
  *Made when:* `flutter analyze` is clean, `flutter test --reporter failures-only` passes, `flutter build web --release --no-web-resources-cdn` succeeds and `CHROME_EXECUTABLE=/usr/bin/brave flutter test --platform chrome test/web/` passes.

— checkpoint: both Panels show the school header at every width; all gates green —

- [ ] **T09 — Visual pass** · FR-2.a, FR-2.b, FR-3.a, FR-3.b, FR-5.a, FR-5.b, FR-6.a, FR-6.b, FR-7.a, FR-7.b, FR-7.c · after T06, T08 · agent: main
  Screenshot the Panel in both styles at 390×844 and at 1280 px wide; put each beside its mockup header; fix differences.
  *Made when:* the owner OKs the four screenshots and §F records it.

## C. What could change

None yet.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T02, T03, T04, T07, T08 |
| FR-2 | T02, T09 |
| FR-3 | T03, T04, T09 |
| FR-4 | T03, T05, T07, T08 |
| FR-5 | T07, T08, T09 |
| FR-6 | T08, T09 |
| FR-7 | T05, T06, T09 |

Agent split: haiku T01, T04, T06 · sonnet T02, T03, T05, T07, T08 · main T09.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze`,
`flutter test --reporter failures-only`, `flutter build web --release --no-web-resources-cdn`, and the
browser-only tests `CHROME_EXECUTABLE=/usr/bin/brave flutter test --platform chrome test/web/`.

## F. Log

2026-11-27 · spec revision · checked against the code, the tests, the mockup and measured text widths · findings 0 → 0 · live bullets 29 → 30 (FR-4.f) · new D20
2026-11-27 · expanded from a small spec to spec, plan and tasks (spec D21) · FR ids unchanged · 5 tasks → 9

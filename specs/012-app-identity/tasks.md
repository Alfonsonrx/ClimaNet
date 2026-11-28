# 012 — App icon, loading screens and README · Tasks

Status: draft · Spec: `spec.md` · Plan: `plan.md`

How to read a task: `Tnn — title · FRs · deps · agent`; agents as in `001-foundation/tasks.md`
(`haiku`, `sonnet`, `main`). Every subagent prompt gets this task's text, its FR bullets, the matching
`plan.md` §5 rows and `plan.md` §1. Tests first where a file can show the rule, named `012 FR-n.x …`.

Standing warnings:
- Never open `codigo_meteorologico/secrets.h`; learn the sketch's settings from `secrets.h.example`.
- Don't change the owner's `assets/images/Sticker_ClimaNet_v2.3.png`, and don't list it in `pubspec.yaml`.
- No new package (plan D1). `magick` makes the pictures; record each command in §F.
- `flutter` is `~/fvm/versions/stable/bin/flutter` (001 tasks standing warning).
- `flutter doctor` reports unaccepted Android licences (2026-11-28). If an Android build fails on them, stop and ask the owner to run `flutter doctor --android-licenses`; don't accept them.

## A. App (`web/`, `android/`, `windows/`, `docs/`, `README.md`, `test/`)

- [x] **T01 — Cut-out sticker and icon master** · FR-1.a, FR-1.e · agent: main
  `docs/images/sticker.png` and `docs/images/icon.png` per plan §1 pseudocode. A preview in the scratch directory: the icon square, behind a circle and behind a rounded square, each at 192 and 48 px, and the sticker on `#07100A` and on white. First rows of `test/app_identity_test.dart`.
  *Made when:* `flutter test test/app_identity_test.dart` passes and the owner OKs the preview, recorded in §F.

— checkpoint: the owner has approved the icon artwork —

- [x] **T02 — Web icons** · FR-1.c, FR-1.e · after T01 · agent: haiku
  `web/favicon.png` (32), `web/icons/` (192, 512, maskable 192 and 512) from the master, maskable ones per plan §1. Rows in `test/app_identity_test.dart`.
  *Made when:* `flutter test test/app_identity_test.dart` passes and `magick identify web/favicon.png web/icons/*.png` shows those sizes.
- [x] **T03 — Android icon** · FR-1.b, FR-1.e · after T02 · agent: sonnet
  Legacy PNGs (48–192), adaptive icon (foreground per density, background colour). Rows in the test file.
  *Made when:* `flutter test test/app_identity_test.dart` passes and `flutter build apk --debug` succeeds.
- [!] **T04 — Windows icon** · FR-1.d · after T01 · agent: haiku
  `windows/runner/resources/app_icon.ico` with 256, 48, 32 and 16 px. Rows in the test file.
  *Made when:* `flutter test test/app_identity_test.dart` passes and `magick identify windows/runner/resources/app_icon.ico` shows the four sizes.
- [x] **T05 — Web loading screen** · FR-2.a, FR-2.b, FR-2.c, FR-2.d · after T01 · agent: sonnet
  `web/splash.webp` (800 px, at most 200 KB) and `web/index.html` per plan §1. Rows in the test file, including the size limit.
  *Made when:* `flutter test test/app_identity_test.dart` passes and `flutter build web --release --no-web-resources-cdn` copies `splash.webp` into `build/web`.
- [x] **T06 — Android start screen** · FR-3.a, FR-3.b, FR-3.c, FR-3.d · after T03 · agent: sonnet
  The drawables and the four styles files per plan §1. Rows in the test file.
  *Made when:* `flutter test test/app_identity_test.dart` passes and `flutter build apk --debug` succeeds.

— checkpoint: every target has its icon and start screen; gates green —

- [x] **T07 — README screenshots** · FR-4.d · after T06 · agent: sonnet
  `docs/images/panel-tech.png` and `panel-original.png`: the Panel at 390×844, pixel ratio 2, with readings, a connected state and the bundled fonts and icons, rendered by a temporary test that is then deleted (plan D5).
  *Made when:* both files exist at 780 px wide, show readings and no debug banner, and no temporary test is left.
- [x] **T08 — README page** · FR-4.a, FR-4.b, FR-4.c, FR-4.d, FR-4.e, FR-4.f, FR-4.g · after T07 · agent: sonnet
  `README.md` rewritten in Spanish (Chile): centred header, badges, description, features, screenshots, the station's sketch, run steps (commands from the profile). Rows in the test file.
  *Made when:* `flutter test test/app_identity_test.dart` passes and every relative link in `README.md` names an existing file.

— checkpoint: the README reads as the project's front page —

- [ ] **T09 — Live check** · FR-1.b, FR-1.c, FR-1.d, FR-1.e, FR-2.a, FR-2.b, FR-2.d, FR-3.a, FR-3.b, FR-3.d · after T08 · agent: main
  The release web build served locally in headless Brave: the loading screen at 320×568 and 1280×500, gone after the first screen, tab icon. The owner: icon and start screen on a phone, and the Windows icon where a Windows build is at hand; what nobody could check is said so.
  *Made when:* spec §10 "Taken while building" names what was checked, by whom and when.

## C. What could change

None yet.

## D. Requirement coverage

| FR | Tasks |
|---|---|
| FR-1 | T01, T02, T03, T04, T09 |
| FR-2 | T05, T09 |
| FR-3 | T06, T09 |
| FR-4 | T07, T08 |

Agent split: haiku T02, T04 · sonnet T03, T05–T08 · main T01, T09.

## E. The gates

CI gates: none defined (no CI workflow in the repo). Local gates: `flutter analyze`,
`flutter test --reporter failures-only`, `flutter build web --release --no-web-resources-cdn`, and the
browser-only tests `CHROME_EXECUTABLE=/usr/bin/brave flutter test --platform chrome test/web/`. For this
spec also `flutter build apk --debug`.

How the pictures are made (T01; `S` is the owner's sticker, run from the repo root, `$R` a scratch directory):

```
magick $S -alpha set -fuzz 3% -fill none -draw 'alpha 0,0 floodfill' -draw 'alpha 1253,0 floodfill' -draw 'alpha 0,1253 floodfill' -draw 'alpha 1253,1253 floodfill' -trim +repage -resize 1000x1000 -strip docs/images/sticker.png
magick $S -crop 640x560+280+590 +repage -resize 200% $R/zoom.png
magick -size 1280x1120 xc:black -fill white -stroke none \
  -draw 'polygon 330,213 342,182 372,163 420,148 482,144 545,149 595,165 625,188 633,212 618,236 632,262 628,282 610,296 626,316 620,334 598,347 614,364 608,382 585,396 545,405 542,418 510,426 506,484 536,490 542,500 542,528 428,528 428,500 434,490 455,484 455,426 424,418 420,402 385,394 355,378 356,363 374,347 346,334 336,318 352,297 332,282 330,264 349,240 332,226' \
  -draw 'roundrectangle 124,521 809,983 56,56' \
  -draw 'roundrectangle 744,190 1083,343 30,30' -draw 'roundrectangle 851,330 981,373 8,8' \
  -draw 'roundrectangle 903,411 966,474 14,14' -draw 'roundrectangle 936,422 1076,458 17,17' \
  -draw 'roundrectangle 881,470 989,512 8,8' -draw 'rectangle 855,507 1024,655' -draw 'rectangle 1018,509 1043,541' -draw 'rectangle 884,650 949,671' \
  -fill none -stroke white -strokewidth 31 -draw 'path "M 697,530 L 697,480 C 697,447 725,426 762,426 L 856,426 C 878,426 888,412 888,395 L 888,368"' \
  -strokewidth 36 -draw 'path "M 806,658 C 840,654 850,636 878,628"' \
  -strokewidth 44 -draw 'path "M 925,668 L 925,704 C 925,742 890,766 806,768"' \
  -blur 0x0.7 $R/mask.png
magick $R/zoom.png $R/mask.png -alpha off -compose CopyOpacity -composite -trim +repage -strip docs/images/station.png
# place <width> <out>: master 884, adaptive 493, maskable 640
magick -size 1024x1024 gradient:'#55C1F5-#D4F0FD' \( docs/images/station.png -resize <w>x \) -geometry +$((512-485*w/966))+$((512-447*w/966)) -compose over -composite -alpha off -depth 8 -strip <out>
```

## F. Log

2026-11-28 · spec, plan, tasks written · four owner questions answered → spec D3–D6; D7 proposed
2026-11-28 · round base · `b2fa00d`; work tree: only the untracked `specs/012-app-identity/`; commits: ask; `shell_test` 11 pass
2026-11-28 · T01 · done · `docs/images/sticker.png` (1000 px, cut out), `station.png`, `icon.png` (1024, opaque); first row of `app_identity_test` (FR-1.a), failing first; the station is traced and set on a sky gradient instead of a square crop (plan §1 updated); owner approved the preview → spec D8; the owner's sticker unchanged (main)
2026-11-28 · round 1 · T01 · gates green: analyze clean, 500 VM tests, web release build, 4 browser tests in Brave; sdd_check 0 findings (uncited: the bullets of T02–T08; FR-1.e gets its rows with the trimmed icons in T02–T03); floor: one new test file, no test or assertion changed, no skip or suppression; review: pictures and one test only, no app or platform file touched; D7 still proposed; no backlog item
2026-11-28 · T04 · blocked · left pending by the owner (spec D9)
2026-11-28 · round base · `b2fa00d` plus the uncommitted round 1 files (copied to the session scratch directory, `012-r2/base`); commits: ask
2026-11-28 · T02 · done · favicon 32, icons 192/512 and maskable ones from the approved art; rows FR-1.c ×2 and FR-1.e (nothing but background outside the safe circle), failing first; the 16×16 comparison now averages each cell (the decoder's scaling skipped pixels and failed the favicon at 21), checked to fail on the Flutter default icon (60 against a limit of 12) (haiku, comparison fixed by main)
2026-11-28 · T03 · done · legacy icons 48–192, adaptive icon over a sky gradient (plan §1 updated, no `colors.xml`); rows FR-1.b ×2 and FR-1.e, failing first; foregrounds are the T01 command at 493 px, scaled with `-filter Lanczos` (a plain resize left faint pixels outside the safe circle); debug APK builds, no licence error; circle preview seen, launcher on a device not yet (sonnet, checked by main)
2026-11-28 · T05 · done · `web/splash.webp` (800×796, 95 KB, `magick docs/images/sticker.png -resize 800x -strip -quality 85 web/splash.webp`), loading picture in `index.html` with a viewport meta for phones, removed on `flutter-first-frame`; rows FR-2.a–d, failing first; web release build carries the picture; not yet seen in a browser (headless screenshot hung twice; left to T09) (sonnet, checked by main)
2026-11-28 · T06 · done · dark start up to Android 11 with the centred sticker, Android 12+ system screen on the same ground (`values-v31`, `values-night-v31`), `values/colors.xml`; rows FR-3.a–d, failing first; the start sticker is cut again from the 1254 px original so it is not upscaled, as WebP (178 KB, was a 1.35 MB PNG): the T01 first command with `-resize 1152x -quality 90` to `drawable-xxxhdpi/splash_sticker.webp`; not yet seen on a device (sonnet, picture remade by main)
2026-11-28 · round 2 · T02, T03, T05, T06 (T04 left pending, D9) · gates green: analyze clean, 514 VM tests, web release build, 4 browser tests in Brave, debug APK; sdd_check 0 findings (uncited: FR-1.d and FR-4); floor: only `app_identity_test` changed among tests, its round-base row untouched, no skip or suppression; review: icons, start screens and loading screen only; D10 proposed, D7 still proposed; no backlog item; nothing seen on a device or browser yet (T09)
2026-11-28 · round base · `4149af3` (rounds 1 and 2 committed with the owner's OK), work tree clean
2026-11-28 · T07 · done · `panel-tech.png` and `panel-original.png`, 780×1688, the real app pumped offline with made-up readings by a temporary test, now deleted; no broker, no debug banner; both seen (sonnet, checked by main)
2026-11-28 · T08 · done · `README.md` rewritten in Spanish (header, badges, description, features, screenshots, sketch, run steps); rows FR-4.a–g, six failing first on the template (FR-4.g already held); relative links checked; two lines fixed in review (the feature list used the old name "Panel en vivo") (sonnet, checked by main)
2026-11-28 · round 3 · T07, T08 · gates green: analyze clean, 521 VM tests, web release build, 4 browser tests in Brave, debug APK; sdd_check 0 findings (uncited: FR-1.d, pending); floor: test lines only added; review: sketch facts checked against the code, the board model (NodeMCU 1.0) and library names are not in the code, page not viewed on GitHub; no new decision; 4 backlog items (opening distance 7 cm vs 20 cm, wordmark, chart, log title)

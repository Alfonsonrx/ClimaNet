# 012 — App icon, loading screens and README · Implementation plan

Status: draft · Spec: `spec.md` · Reference: none (profile: architecture choices are recorded below as decisions)

Read 2026-11-28 from the code at `b2fa00d`. Every icon (`web/favicon.png` 16×16, `web/icons/*`,
`android/app/src/main/res/mipmap-*/ic_launcher.png`, `windows/runner/resources/app_icon.ico`) is the
Flutter default. `web/index.html` has an empty body but for `flutter_bootstrap.js`; the manifest's colours
are already `#07100A` (`C.bg`). Android: minSdk 24, targetSdk 36; `LaunchTheme` is light or black by
system mode over an empty `launch_background`; no `values-v31`. The Windows runner shows its window on
the first frame (`flutter_window.cpp`). The sticker is `assets/images/Sticker_ClimaNet_v2.3.png`
(1254×1254, 1.8 MB, opaque white outside its border), not listed in `pubspec.yaml`, so not bundled.

## 1. Module structure

### A. App (`web/`, `android/`, `windows/`, `docs/`, `README.md`, `test/`)

| File | Holds | FR |
|---|---|---|
| `docs/images/sticker.png` (new) | the sticker cut out along its border, 1000 px, transparent | FR-4.b, source of FR-2.a, FR-3.a |
| `docs/images/station.png` (new) | the station alone, cut out along a traced outline, transparent | source of FR-1 |
| `docs/images/icon.png` (new) | the 1024×1024 icon master: the station on a sky gradient | FR-1.a |
| `web/favicon.png`, `web/icons/*.png` | from the master: favicon 32, icons 192 and 512, maskable 192 and 512 | FR-1.c, FR-1.e |
| `android/…/res/mipmap-*/ic_launcher.png`, `ic_launcher_foreground.png`, `mipmap-anydpi-v26/ic_launcher.xml`, `drawable/ic_launcher_background.xml` | legacy icon per density; adaptive icon (foreground over the same sky gradient as the master) | FR-1.b, FR-1.e |
| `windows/runner/resources/app_icon.ico` | 256, 48, 32 and 16 px | FR-1.d |
| `web/index.html`, `web/splash.webp` (new) | dark body, the centred picture, its removal on the first frame | FR-2 |
| `android/…/res/drawable/launch_background.xml`, `drawable-v21/…`, `drawable-xxxhdpi/splash_sticker.webp` (new) | dark ground with the centred sticker | FR-3.a |
| `android/…/res/values/styles.xml`, `values-night/styles.xml`, `values-v31/styles.xml`, `values-night-v31/styles.xml` (new two), `values/colors.xml` (new) | both themes on the dark ground; the system start screen's ground on 31+ | FR-3.b–d |
| `README.md`, `docs/images/panel-tech.png`, `panel-original.png` (new) | the front page | FR-4 |
| `test/app_identity_test.dart` (new) | reads the shipped files | FR-1 – FR-4 |

### Pseudocode

```
cut-out   flood-fill transparent from the four corners of the sticker (about 3 % tolerance)
station   shield, sensor, cable, servo, wires and box traced as a mask over the sticker at 200 %
master    station 884 px wide on a 1024 sky gradient (#55C1F5 → #D4F0FD), the centre of its
          enclosing circle at the canvas centre
trimmed   the same at 493 px (adaptive: inside 66 of 108 dp) and 640 px (maskable: inside 80 %)

web/index.html
  body background #07100A
  <img id="splash" src="splash.webp" alt="…FR-2.c…">   fixed, centred, above the app,
                                                       max-width min(90vw, 420px), max-height 90vh
  on window 'flutter-first-frame' → remove #splash
  <script src="flutter_bootstrap.js" async>            unchanged

Android
  launch_background = layer-list[ ground colour, bitmap splash_sticker centred ]
  splash_sticker 1152 px in xxxhdpi (288 dp, fits a 320 dp phone)
  LaunchTheme, NormalTheme → ground colour as window background, light and night
  v31: android:windowSplashScreenBackground = ground (the system draws the launcher icon)
```

## 2. Data model

None. Only files shipped with the project.

## 3. Surface

| Target | Icon | While starting |
|---|---|---|
| Browser | tab and installed app | the whole sticker on the dark ground |
| Android 7–11 | launcher | the whole sticker on the dark ground |
| Android 12+ | launcher | the system screen: icon on the dark ground |
| Windows | program file, window, taskbar | nothing: the window opens drawn |
| README | — | sticker header, description, features, two screenshots, run steps |

## 4. Technical decisions

- **D1 — ImageMagick once, no packages.** The pictures are made by hand-run commands recorded in the tasks. *Discarded:* `flutter_launcher_icons` and `flutter_native_splash` (two dependencies for a one-off; they also rewrite files this plan edits by hand). (FR-1, FR-2, FR-3)
- **D2 — The web loading screen is plain markup in `index.html`,** removed on Flutter's `flutter-first-frame` event, and its picture is served by the site. (FR-2)
- **D3 — WebP for the web picture,** to stay under 200 KB with transparency. (FR-2.a)
- **D4 — Android resources by version:** a layer-list up to 11, `windowSplashScreenBackground` from 31, `values-night-v31` as well because night qualifiers win over version ones, an adaptive icon from 26 with plain PNGs for 24 and 25. (FR-1.b, FR-3)
- **D5 — README screenshots are rendered offline from the app's own screens** with made-up readings, by a temporary widget test that is deleted afterwards. *Discarded:* capturing a live session (it would publish test readings to a public broker). (FR-4.d)
- **D6 — A few static badges from shields.io in the README** (Flutter, MQTT, the targets). They load only for a README reader; the app and the site fetch nothing from there. (FR-4.b)

## 5. Test strategy

`test/app_identity_test.dart` reads the shipped files with `dart:io` and decodes pictures with
`dart:ui`; no new package. "Matches the master" means the picture and `icon.png`, both scaled to
16×16, differ by little on average. What only a device or a browser shows is a live check, recorded in
spec §10 "Taken while building". Names cite `012 FR-n.x`.

| Bullet | Case (Given / When / Then) | Kind |
|---|---|---|
| FR-1.a | The master / Then square, 1024 px, opaque; the owner approves its preview | positive |
| FR-1.b | Android / Then each density's icon has its size and matches the master; the adaptive icon names foreground and background; device: the launcher shows it | both sides |
| FR-1.c | Web / Then favicon and the two plain icons match the master at their sizes; the manifest lists four existing icons | both sides |
| FR-1.d | Windows / Then the `.ico` holds 256, 48, 32 and 16 px entries and its large one matches the master | both sides |
| FR-1.e | Trimmed icons / Then, behind a circle mask, shield, box and sensor are whole (preview, then device) | both sides |
| FR-2.a | `index.html` / Then dark body, the picture present and centred; browser: the sticker shows while loading | both sides |
| FR-2.b | Browser at 320×568 and 1280×500 while loading / Then the picture inside the window, no scroll | both sides |
| FR-2.c | `index.html` / Then the picture's alternative text is the FR-2.c sentence | state |
| FR-2.d | `index.html` / Then it removes the picture on `flutter-first-frame`; browser: gone after the first screen | event |
| FR-3.a | Android resources / Then both launch backgrounds draw the ground colour and the centred sticker | both sides |
| FR-3.b | v31 styles / Then the start screen's ground is the dark colour; device 12+: icon on it | both sides |
| FR-3.c | The four styles files / Then light and night name the same dark ground | state |
| FR-3.d | The four styles files / Then no window background refers to the system's light colour; device: no white flash | state |
| FR-4.a | `README.md` / Then its section headings are the Spanish ones; "A new Flutter project" is absent | positive |
| FR-4.b | `README.md` / Then it starts with the centred sticker, then "ClimaNet", school, career, campus | positive |
| FR-4.c | `README.md` / Then a description and a feature list | positive |
| FR-4.d | `README.md` / Then both screenshot paths appear and the files exist | positive |
| FR-4.e | `README.md` / Then a step for Android, Windows and the browser | positive |
| FR-4.f | `README.md` / Then the sketch folder, the example settings file and each setting name in it | positive |
| FR-4.g | `README.md` / Then no e-mail address, and no setting in it is given a value | negative |

## 6. Build order

1. Cut-out sticker and icon master; the owner approves the preview (T01).
2. Icons: web, Android, Windows (T02–T04).
3. Loading screens: web, Android (T05, T06).
4. README screenshots and page (T07, T08).
5. Live check (T09).

## 7. Requirement coverage

| FR | Plan sections |
|---|---|
| FR-1 | §1 docs, web icons, Android, Windows; §1 pseudocode; §3; §4 D1, D4; §5 |
| FR-2 | §1 web; §1 pseudocode index.html; §3; §4 D1–D3; §5 |
| FR-3 | §1 Android; §1 pseudocode Android; §3; §4 D1, D4; §5 |
| FR-4 | §1 README, docs; §3; §4 D5, D6; §5 |

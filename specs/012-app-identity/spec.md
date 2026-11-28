# 012 — App icon, loading screens and README: the station's own face

Status: draft · Depends on: `001-foundation`, `008-web-version`, `011-branding` (all built)
Source artwork: the owner's sticker, `Sticker_ClimaNet_v2.3` (school logo, career and campus, the ClimaNet
wordmark, "Estación IoT" and a drawing of the station).

## 1. Context and objective

ClimaNet still wears the project template's face: every icon is the framework's default logo, the app
starts on a blank screen, and the README says "A new Flutter project". The owner added the project's
sticker and wants it used where a person first meets the project.

**Objective:** whoever installs, opens or reads about ClimaNet sees that it is the weather station of
Ingeniería en Informática, Santo Tomás, Sede Arica.

## 2. Users

| User | Relationship to this capability |
|---|---|
| Station operator | Finds the app by its icon and sees the project while it starts. |
| School and project team | Present the project, in the app and on its front page. |
| New developer or evaluator | Reads the README to learn what the project is and how to run it. |

## 3. User stories

- As an operator, I want ClimaNet to have its own icon, so that I can tell it apart on my phone, my browser tabs and my taskbar.
- As the project team, I want the sticker to show while the app starts, so that the school and the station are seen first.
- As an evaluator, I want a front page with pictures and run steps, so that I understand the project without reading code.

## 4. Functional requirements

### FR-1 — App icon

The whole sticker is unreadable at icon size, so the icon is the part that still reads small: the
station's drawing (D2).

- (a) The app shall use as its icon a picture cut from the sticker that shows the weather shield, the sensor box with its screen and the distance sensor, without the sticker's words.
- (b) WHERE the app runs on Android, the app shall show that icon as its launcher icon.
- (c) WHERE the app runs in a browser, the app shall show that icon on the page's tab and as the installed web app's icon.
- (d) WHERE the app runs on Windows, the app shall show that icon on its program file and its window.
- (e) WHERE a platform trims the icon to a shape, the app shall keep the weather shield, the sensor box and the distance sensor inside the shape.

### FR-2 — Loading screen in a browser

A browser takes the longest to start, so it is where the whole sticker is seen most. It is cut out
along its white border and set on the dark ground the Tech style opens with (D3).

- (a) WHERE the app runs in a browser, WHILE the app is loading, the app shall show the whole sticker, cut out along its white border, centred on the Tech style's dark background.
- (b) WHERE the app runs in a browser, WHILE the app is loading, the app shall fit the sticker inside any window from 320 px wide, at its proportions, with no scrolling.
- (c) WHERE the app runs in a browser, WHILE the app is loading, the app shall name the picture "ClimaNet, estación IoT. Santo Tomás Instituto Profesional, Ingeniería en Informática, Sede Arica" to a screen reader.
- (d) WHERE the app runs in a browser, WHEN the app draws its first screen, the app shall remove the loading screen.

### FR-3 — Start screen on Android

Android 12 and newer fix the start screen to a small picture in a circle, so there the icon stands in
for the sticker (D4).

- (a) WHERE the app runs on Android 7 to 11, WHILE the app is starting, the app shall show the whole sticker, cut out along its white border, centred on the dark background.
- (b) WHERE the app runs on Android 12 or newer, WHILE the app is starting, the app shall show its icon centred on the dark background.
- (c) WHERE the app runs on Android, WHILE the system is in light mode, the app shall start on the same dark background as in dark mode.
- (d) WHERE the app runs on Android, WHILE the app has not drawn its first screen, the app shall show no light background.

### FR-4 — README

The project's front page: attractive at a glance, and enough to run the whole thing (D5, D6).

- (a) The app shall ship a README written in Spanish (Chile), with none of the project template's text.
- (b) The app shall open that README with the sticker, cut out and centred, above the name "ClimaNet", the school, the career and the campus.
- (c) The app shall describe in that README what the station is, with a list of what the app does.
- (d) The app shall show in that README screenshots of the Panel in the Tech style and in the Original style.
- (e) The app shall give in that README the steps to run it on Android, on Windows and in a browser.
- (f) The app shall give in that README the steps to load the station's sketch, naming each setting the sketch needs.
- (g) The app shall put no password, key or personal e-mail address in that README.

## 5. Non-functional requirements

- **Size:** the browser's loading picture is at most 200 KB, because it has to arrive before the app does.
- **Privacy:** the loading screen comes from the site itself (008 §5: nothing from third-party servers at run time).
- **Look:** the dark ground is the Tech style's background colour.
- **Source:** the owner's sticker file is not changed; every picture is a copy made from it.
- **Testing:** tests read the shipped files; how a start screen and an icon look on a device is a live check.
- **Language:** the README is Spanish (Chile).

## 6. Edge cases

| Situation | Expected behaviour |
|---|---|
| The saved style is Original | The dark loading or start screen, then the light Panel (D3). |
| Android system in light mode | Same dark start as in dark mode (FR-3.c). |
| Android 12 or newer | The icon in the system's circle, not the sticker (FR-3.b). |
| Browser window 320 px wide, or short and wide | The whole sticker, smaller, no scrolling (FR-2.b). |
| Slow connection in a browser | The sticker stays until the first screen (FR-2.a, FR-2.d). |
| The app fails to start in a browser | The sticker stays on screen. |
| Windows | No loading screen: the window opens with the first screen already drawn (D7). |
| Icon at tab size | The station's shape is recognisable; its readings are not legible. |
| README read on a light or a dark page | The cut-out sticker sits on either (FR-4.b). |

## 7. Out of scope

- The sticker inside the app's screens, such as an "about" card — unowned (D1).
- A loading screen on Windows — never in this spec (D7).
- iOS, macOS and Linux icons: the project has no build for them — unowned.
- The Panel headers and their logos — `011-branding`.
- Publishing the web version — backlog.

## 8. Completion criteria

The spec is satisfied when:
- every §4 bullet is cited by a passing test or a recorded live check;
- `flutter analyze` is clean, the tests pass and the web and Android builds succeed;
- the owner has approved a preview of the icon, and has seen the icon and start screens on a phone and in a browser.

## 9. Open questions

None.

## 10. Decisions taken

- **D1 — Icon, loading screens and README; nothing inside the app's screens.** Owner, 2026-11-28: chose the app icon, the loading screen and the README header; an "about" card was offered and not chosen. 011 D7 left the sticker's drawing out of the Panel; that stays.
- **D2 — The icon is a cut of the station's drawing.** Owner, 2026-11-28: accepted with a preview showing that the whole sticker cannot be read at icon size.
- **D3 — Dark ground, sticker cut out.** Owner, 2026-11-28 (recommended, from a preview). The default style is Tech, so the start matches the first screen for most; *discarded:* white.
- **D4 — Android 12 and newer show the new icon.** Owner, 2026-11-28 (recommended). *Discarded:* the sticker shrunk into the circle (its text too small to read); an extra screen inside the app (delays every start).
- **D5 — The README is in Spanish.** Owner, 2026-11-28 (recommended): the app and the school are Spanish-speaking. Specs stay in English.
- **D6 — A full README page.** Owner, 2026-11-28 (recommended): header, description, features, screenshots of both styles, run steps; the template text goes.
- **D7 — Windows gets the icon and no loading screen.** Proposed 2026-11-28: its window stays hidden until the first screen is drawn, so there is no wait to fill.
- **D8 — The icon is the station cut out onto a sky-blue ground.** Owner, 2026-11-28: approved from a preview (square, Android circle and rounded square, installed web app, and the cut-out sticker on dark and white). A plain square of the sticker would have carried parts of its banner, cloud and laptop.
- **D9 — The Windows icon is left pending.** Owner, 2026-11-28: the work is done on Linux; no effort on Windows for now. FR-1.d stays unbuilt (tasks T04).
- **D10 — Up to Android 11 the start sticker has one size.** Proposed (round 2), 2026-11-28: it is drawn 288 dp wide and does not shrink, so it fits a phone but a smaller window (a narrow split screen) crops it, against FR-3.a's "whole". *Alternative:* a second, smaller picture for small windows.

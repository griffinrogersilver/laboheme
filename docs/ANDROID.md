# Bohemian Paris on Android (MVP)

## What you get

A debug-signed APK, `BohemianParis-debug.apk` (about 55 MB). It runs on arm64 phones and
tablets with a recent Android (7 or later), and on x86_64 emulators. It's the whole game, not a cut-down
version: every life, every era, saves and the café shift.

## Installing it

1. Copy the APK to the phone (USB, cloud drive, or download it from the `apk-builds` branch
   on GitHub).
2. Open it from the phone's Files app. Android will ask to allow installs from that app;
   allow it once.
3. Tap Install. The game appears as **Bohemian Paris** in the app drawer.

Because it's debug-signed, Play Protect may warn about an unknown developer. "Install
anyway" is fine for this build. A store build would need a release key; that's a decision
for later.

## Playing with a controller

Pair the controller in Android's Bluetooth settings (or plug it in by USB-C), then start the
game. Xbox, PlayStation, 8BitDo and most Android controllers work.

| Button | What it does |
|---|---|
| Left stick or d-pad | Walk; move between menu buttons |
| A (Cross) | Talk, use, choose |
| B (Circle) | Back, close |
| Y (Triangle) | Journal |
| X (Square) | Stats |
| LB / RB | Normal / fast time |
| Start | Menu (settings, save, load) |

The prompts and the help line switch to the pad's buttons as soon as you touch the controller.
You can rebind buttons in Settings → Controls.

## Playing by touch

With no controller connected, an on-screen d-pad appears bottom left, with A, B and Y
bottom right. Menus and story cards are tapped directly. The phone's Back gesture works like B.

## How it's built and tested

- `export_presets.cfg` has an **Android** preset: arm64 and x86_64, landscape, immersive
  mode. Phones use the Compatibility renderer.
- `.github/workflows/android.yml` builds the APK on every push to `android/**` and to
  `main`, and on demand from the Actions tab.
- Each build is installed on an Android 11 emulator and run in two ways:
  - **With a controller:** the emulator has no gamepad, so the game replays real pad-button
    events through Godot's input (debug builds only; see `scripts/systems/pad_replay.gd`).
    The run goes from the title screen into a life, walks, opens the journal and the menu,
    and must end with a life running.
  - **By touch and keys:** taps and key presses go through the title screen.
- Each run checks the log for script errors.
- The APK, the screenshots and the logs are pushed to the `apk-builds` branch, which only
  ever holds the latest build.

## Known limits of the MVP

- Debug-signed, so it's for sideloading, not for the Play Store.
- The 16:9 picture is letterboxed on wider phones.
- The emulator test can't press a physical controller, so the first test with a real pad
  is on your phone.
- Keyboard keys sent to the emulator reach the game but don't press menu buttons there.
  Real Bluetooth keyboards are untested; a controller and touch are the supported ways to play.

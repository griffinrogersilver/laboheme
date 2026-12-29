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

**Coming from 0.1.0?** Uninstall it first, once. Its signing key no longer exists, so Android
won't install a newer build over it, and uninstalling removes its saves. Later builds are meant
to share one key (see "The signing key") and install over each other.

## Leaving the game

When you switch apps, lock the phone or take a call, the game keeps your place in a file of its
own (`save_N_resume.json`). "Continue your life" uses that or your own save, whichever is newer.
It never overwrites your own save, and saving by hand or retiring a life clears it.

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
| LB / RB | Slow the clock / speed it up |
| Back | Stop the clock, or start it again |
| Start | Menu (settings, save, load) |

The prompts and the help line switch to the pad's buttons as soon as you touch the controller.
You can rebind buttons in Settings → Controls.

## Playing by touch

With no controller connected, an on-screen d-pad appears bottom left, with A, B and Y
bottom right, and the stats panel moves up out of their way. The strip under the clock stops,
slows and hurries time. The buttons hide while a menu or
story card is open. Menus and story cards are tapped directly. The phone's Back gesture works like B.

## How it's built and tested

- `export_presets.cfg` has an **Android** preset: arm64 and x86_64, landscape, immersive
  mode. Phones use the Compatibility renderer.
- `.github/workflows/android.yml` builds the APK on every push to `android/**` and to
  `main`, and on demand from the Actions tab.
- Each build is installed on an Android 11 emulator (2280x1080) and `tools/android_smoke.sh`
  fails the build unless all of these hold:
  - **The update (day 249):** a life is begun in the last version that was handed out, this one is
    installed over it, and "Continue your life" goes on with the same life, day, money and works.
    That version is on the branch `apk-released`, with the button presses that begin a life in it
    (`start.txt`). After handing out a new one, force-push it there.
  - **Controller:** from the title through the flea market into a first life. The emulator has no gamepad, so the game
    replays real pad-button events through Godot's input (debug builds only; see
    `scripts/systems/pad_replay.gd`).
  - **Home button:** the resume file is written and the player's own save is left alone.
  - **After being killed:** "Continue your life" brings the life back.
  - **Touch:** a tap starts the life and holding the d-pad moves the player.
  - **1971 (day 248):** the exhibition opens, the on-screen d-pad walks along the wall, and the poster is
    a real picture in Downloads. (Since Android 10 an app may only put its own files there or in Documents.)
  - The picture has the shape of the screen, there are no script errors, and the game is
    still running at the end.
- The APK, the screenshots and the logs are pushed to `apk-builds` from `main`, and to
  `apk-builds-dev` from any other branch. Each only ever holds the latest build.

## The signing key

Android only installs an update signed with the same key. The repository is public, so the key is
never committed (`*.keystore` is ignored). The workflow uses, in this order:
1. the repository secret `ANDROID_DEBUG_KEYSTORE_B64` (a base64 PKCS12 file, alias
   `androiddebugkey`, password `android`), if the owner has set it;
2. the key kept in GitHub's build cache;
3. a new key, with a warning in the log. GitHub drops caches unused for about a week, so
   without the secret this will happen after a quiet spell, and the old APK must be uninstalled.

A cache made on a feature branch isn't seen by `main`, so install the APKs built from `main`.

## Known limits of the MVP

- Debug-signed, so it's for sideloading, not for the Play Store.
- Gallery levels and the café shift are drawn 16:9, with black at the sides on wider phones.
- Speed on a real phone is unmeasured: the emulator has no graphics chip and runs at 6–8 frames
  a second.
- The emulator test can't press a physical controller, so the first test with a real pad
  is on your phone.
- Keyboard keys sent to the emulator reach the game but don't press menu buttons there.
  Real Bluetooth keyboards are untested; a controller and touch are the supported ways to play.

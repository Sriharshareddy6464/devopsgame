# Phone test

Decides whether Godot 4.8 is fast enough and easy enough to steer on a cheap Android
phone. Grey boxes on purpose: no art, siren, money or score.

## Install

1. Open `devops-phone-test.apk` on the phone (Android 7 or newer).
2. Android asks to allow installs from that app. Allow it, go back and tap Install.
3. If Play Protect warns about an unknown developer, choose to install anyway. The
   build is signed with a throwaway test key.

Afterwards, turn the install permission from step 2 off again. It covers every APK
that app opens, not only this one.

With a USB cable instead: `adb install -r devops-phone-test.apk`, which should print `Success`.

## Play

Use the cheapest phone you can get, unplugged, with battery saver off.

1. Hold and drag anywhere in the lower half of the screen with one thumb.
2. Stand on the white spot for 0.3 s to pick up the load balancer.
3. Stand on the orange spot for 0.3 s to place it. Do this 10 times.
4. Keep moving until the 3 minutes are over. A result panel appears.
5. Tap **Load: blocks** to switch to **Load: detailed** and run it once more.

## Pass

| Check | Pass |
|---|---|
| Lowest one-second frame rate, blocks | 30 FPS or more for 3 minutes |
| Placements with one thumb | 10 of 10, with no fumbles you had to correct |
| Rule check on the desktop | `25 checks, 0 failed` |

The panel measures the frame rate and counts placements. Only you can judge fumbles.
The part cannot be dropped outside the slot, because standing on the slot is the only
way to drop it.

**Detailed** does not decide the test. Plain blocks are far lighter than finished
characters, so a pass on blocks alone says little about the real game. Detailed draws
about 90,000 triangles, close to the budget in `06-gameplay-presentation.md`.

## Check and build

```
godot --headless --path game --script res://tests/run_phone_test_checks.gd
mkdir -p game/build
godot --headless --path game --export-release "Android phone test" build/devops-phone-test.apk
```

The export needs the Godot 4.8 export templates, Java, Android build-tools 36.1.0, and
a keystore in `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` and `_PASSWORD`.

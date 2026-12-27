# Slim Android emulator

One script that creates **Slim_Play**, a lightweight Android emulator for testing
apps on a Mac: Pixel 5, Android 16 (API 36) with Google Play, no cameras and no
audio, with a 1.5 GB / 2-core profile. It is the standard Google Android
emulator with a light configuration, so there is nothing to install beyond the
Android SDK.

Made for the Vibe Coding course.

The idea comes from [avdslim](https://github.com/kdbhalala/avdslim) by kdbhalala
(MIT). Its `tune-avd` command writes the same RAM and GPU settings this script
uses: 1536 MB and the host GPU. avdslim goes further: `avdslim start` also slims
Android after it boots. Its README recommends Google APIs images over Google Play
ones like Slim_Play's, because Play images lock out `adb root` and run Play Store
updaters in the background.

## Requirements

- macOS, Apple Silicon or Intel (the script picks the right system image).
- Java 17, for example Zulu: `brew install --cask zulu@17`.
- **Android SDK Command-line Tools (latest)** in `~/Library/Android/sdk/cmdline-tools/latest`.
  You don't need Android Studio for them: download the
  [command-line tools for Mac](https://developer.android.com/studio#command-line-tools-only),
  unzip the archive and run
  `cmdline-tools/bin/sdkmanager --sdk_root=$HOME/Library/Android/sdk "cmdline-tools;latest"`.
- A few GB of free disk space for the Android 36 system image.

## Create the emulator

```bash
curl -fsSL https://raw.githubusercontent.com/9evxxx/slim-android-emulator/main/create-slim-emulator.sh -o create-slim-emulator.sh
bash create-slim-emulator.sh
```

The script accepts the SDK licences, downloads Android 36 with Google Play,
creates the `Slim_Play` AVD and tunes its config. Running it again is safe: it
stops if Slim_Play is already set up, and finishes the tuning if an earlier run
was interrupted.

## Start it

```bash
~/Library/Android/sdk/emulator/emulator -avd Slim_Play -memory 2560 -cores 2 -no-snapshot -no-boot-anim
```

The flags give the running emulator 2.5 GB and 2 cores, and skip snapshots and
the boot animation. Check that it is up with `adb devices`.

On a Mac with 8 GB of memory, replace `-memory 2560` with `-memory 2048 -lowram`.
Without `-lowram` the emulator raises 2 GB to 2.5 GB. Android then has little
memory to spare and may close your app while it is in the background.

Memory that the emulator takes on an M4 Mac with 32 GB (emulator 37.3.10, an Expo
app as a debug build with Metro):

| Flags | Idle | Peak with the app | App still open after a return from other apps |
|---|---|---|---|
| `-memory 4096` | 8.0 GB | 9.4 GB | 3 of 3 |
| `-memory 2560` | 5.8 GB | 7.0 GB | 6 of 6 |
| `-memory 2048 -lowram` | 4.8 GB | 5.7 GB | 11 of 12 |

Two cores halve the CPU peak at startup compared with four, and scrolling stays
as smooth.

## With Claude Code

Add this rule to your `CLAUDE.md`, so Claude uses this emulator instead of
creating heavier ones:

> For Android, use only the Slim_Play emulator. Start it with
> `~/Library/Android/sdk/emulator/emulator -avd Slim_Play -memory 2560 -cores 2 -no-snapshot -no-boot-anim`
> and don't create new emulators.

## What the script sets

| Setting | Value |
|---|---|
| Device | Pixel 5 (`pixel_5`) |
| System image | `system-images;android-36;google_apis_playstore;<arm64-v8a or x86_64>` |
| RAM / CPU cores in the profile | 1536 MB / 2 |
| Data partition | 6 GB |
| Cameras, audio in and out | off |
| GPU | host |
| Hardware keyboard | on |
| Google Play in the emulator settings | on |

## License

MIT, see [LICENSE](LICENSE).

# Conducteur

A Dutch train conductor in your pocket, for iPhone and Android. Tap, and the conductor holds up the digital whistle and blows it. A warning light flashes, the train doors close, and they open again after a few seconds.

![The conductor waiting, blowing the whistle, and the doors closed](docs/screenshots.png)

- The whistle has the two short peeps of the digital whistle that Dutch conductors use.
- On iPhone it also sounds when the phone is on silent.
- No ads, no tracking, no internet access.
- The app itself is in Dutch.

## Build

**iPhone** (iOS 17 or later): open `apple/Conducteur.xcodeproj` in Xcode, choose your team under Signing & Capabilities, change the bundle identifier `com.example.conducteur` to one of your own, and run.

**Android** (8 or later): needs JDK 21 and the Android SDK. Put `sdk.dir=/path/to/sdk` in `android/local.properties`, connect a phone, and run:

```bash
cd android && ./gradlew installDebug
```

## What is where

| Folder | |
|---|---|
| `apple/` | The iPhone app, in SwiftUI |
| `android/` | The Android app, in Jetpack Compose |
| `tools/` | Makes the whistle and the icons |

There are no image files behind the scene: the conductor and the train are drawn in code. That drawing exists twice, in `apple/Conducteur/Scene.swift` and `android/app/src/main/java/com/example/conducteur/Scene.kt`. Change both.

## The whistle

The sound is computed, not recorded. The pitch, sweep, length and rhythm were measured from the digital whistle in a [video by De Telegraaf](https://www.telegraaf.nl/video/zo-klinkt-de-nieuwe-digitale-conducteursfluit/83815721.html) (at 0:09), and `tools/whistle.py` builds the sound from those numbers. No audio from the video is in this project.

| Command | |
|---|---|
| `python3 tools/whistle.py` | Writes `whistle.wav` into both apps |
| `python3 tools/check_whistle.py` | Compares it with the measurements |
| `swift tools/icons.swift` | Draws the app icons (on a Mac) |

To use a sound of your own, replace both `whistle.wav` files. The rings around the whistle follow the two peeps; their start times are in both Scene files.

## License

[MIT](LICENSE)

This is a hobby project. It is not made by, for or with Nederlandse Spoorwegen (NS), De Telegraaf or the maker of the whistle.

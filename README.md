<p align="center">
  <img src="docs/icon.png" width="128" alt="Pluck app icon">
</p>

<h1 align="center">Pluck</h1>

<p align="center">
  Play or step through a video frame by frame and save any frame as an image.
</p>

<p align="center">
  <img src="docs/screenshot.png" width="420" alt="Pluck playing a vertical video with the Reels safe zone guide, above its playback controls and scrubber">
</p>

## Features

- Step one source frame at a time with the arrow keys, comma and period, or K+J / K+L.
- Save the current frame with <kbd>⌘S</kbd>, copy it with <kbd>⌘C</kbd>, or send it through the system share picker with Share Frame… (Edit menu and the video's context menu). Formats: PNG, JPEG, HEIC, TIFF.
- Hover over the timeline to preview the frame under the pointer.
- Show Instagram Reels or Meta ads safe zone guides on 9:16 videos from View › Safe Zone, the safe zone button, or the video's context menu, and optionally include them in saved and copied frames.
- The title bar and controls fade out after a few seconds without pointer movement. The window resizes to the video's aspect ratio.
- Each video opens in its own window with its own playback state.
- Switch the time between timecode, frame number, and minutes and seconds from View › Time Display, or click the time.
- Open a video by dropping it on the window or the app icon, with Open With, with <kbd>⌘O</kbd>, or from File › Open Recent.
- Windows reopen with their videos after you quit and relaunch.
- The Shortcuts action Extract Frame from Video takes a video, a time in seconds, and a format, and returns the frame as an image.

## Install

Pluck requires **macOS 26 or later**. Grab the latest build from [Releases](https://github.com/dmccullum/Pluck/releases), or build it yourself below.

## Build from source

Double-click `build.command` to build a Release copy into `Build/Pluck.app` and open it.

Or open `Pluck.xcodeproj` in Xcode and run the `Pluck` scheme, or from Terminal:

```sh
xcodebuild -project Pluck.xcodeproj -scheme Pluck -configuration Release build
```

Pluck uses only Apple frameworks: SwiftUI, AppKit, AVFoundation, AppIntents, and UniformTypeIdentifiers.

## Keyboard shortcuts

| Action | Shortcut |
| --- | --- |
| Open video | <kbd>⌘O</kbd> |
| Play / pause | <kbd>Space</kbd> |
| Play backward (repeat for 2×, 4×, 8×) | <kbd>J</kbd> |
| Pause | <kbd>K</kbd> |
| Play forward (repeat for 2×, 4×, 8×) | <kbd>L</kbd> |
| Previous frame | <kbd>←</kbd>, <kbd>,</kbd>, or hold <kbd>K</kbd> and tap <kbd>J</kbd> |
| Next frame | <kbd>→</kbd>, <kbd>.</kbd>, or hold <kbd>K</kbd> and tap <kbd>L</kbd> |
| Jump back / forward 10 frames | <kbd>⇧←</kbd> / <kbd>⇧→</kbd> |
| Go to beginning / end | <kbd>Home</kbd> / <kbd>End</kbd> |
| Save frame | <kbd>⌘S</kbd> |
| Copy frame | <kbd>⌘C</kbd> |
| Show video in Finder | <kbd>⇧⌘R</kbd> |
| Settings | <kbd>⌘,</kbd> |

Command-click the safe zone button to turn the guide on or off.

## Releasing

Mac releases are Developer ID–signed, notarized DMGs that update through Sparkle 2 from `https://apps.danielm.cc/pluck/appcast.xml`.

The releasing Mac needs:

- the Developer ID Application certificate for team 6RTKH54L72, and an Xcode account for that team
- a `notarytool` keychain profile named `notary`
- the Sparkle EdDSA private key in the login keychain, matching the app's `SUPublicEDKey`
- `wrangler` signed in to the Cloudflare account that owns the `danielm-apps` R2 bucket
- DMKit checked out next to this repo

To release:

1. Raise the version: `MARKETING_VERSION` in `Pluck.xcodeproj`, as X.Y.Z.
2. Add a `## X.Y.Z` section to the top of [RELEASE_NOTES.md](RELEASE_NOTES.md). It becomes the notes in the update window.
3. Commit, then run `scripts/release.sh` from a clean working tree.

`release.sh` raises the build number by 1 and commits it, then archives `Pluck.app` and exports it with Developer ID using `scripts/ExportOptions.plist` into `dist/`. It hands the app to `../DMKit/tools/release-app.sh`, which notarizes and staples `dist/Pluck-X.Y.Z.dmg`, signs it for Sparkle, adds an appcast item with the release notes, and uploads the DMG (also as `pluck/latest.dmg`) and the appcast. Last, `release.sh` tags the build commit `vX.Y.Z`. It never pushes. `PUBLISH=0 scripts/release.sh` builds and notarizes without uploading.

## License

[GPL-3.0](LICENSE)

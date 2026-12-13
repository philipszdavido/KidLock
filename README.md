# KidLock

<p align="center">
  <img src="assets/screenshots/app-icon.png" alt="KidLock app icon" width="180">
</p>

KidLock is a macOS menu-bar helper for keeping a child in control of a video without allowing the keyboard or trackpad to change it. It temporarily disables key presses and, optionally, mouse and trackpad input until the selected unlock word is typed.

The app is designed for supervised use at home. It is not a substitute for parental supervision or a complete system lock.

## Features

- **Three-key lock shortcut**: Control + Option + Command + `L`, `K`, or `P`
- **Secret unlock word**: Type the configured word to unlock
- **Optional pointer blocking**: Block trackpad, mouse, and tablet input while locked
- **Stay-awake mode**: Prevent the display and system from sleeping
- **Sound feedback**: Play lock and unlock sounds
- **Login item**: Optionally start KidLock automatically
- **Menu-bar controls**: Lock, open settings, view the guide, or quit from the menu bar
- **Built-in guide and limits**: Explains setup, usage, and important exceptions

## Screenshots

### Settings

![KidLock settings window](assets/screenshots/settings.svg)

### Built-in guide

![KidLock guide window](assets/screenshots/guide.svg)

### Menu-bar controls

![KidLock menu-bar controls](assets/screenshots/menu-bar.svg)

## Requirements

- macOS 13 or newer
- Apple Silicon or Intel Mac
- Accessibility permission for KidLock
- Swift command-line tools

## Install and build

From the repository directory:

```bash
bash build.sh
```

The script:

1. Removes and recreates `KidLock.app`
2. Compiles `KidLock.swift` with Swift
3. Copies `AppIcon.icns`
4. Creates `KidLock.app/Contents/Info.plist`
5. Applies an ad-hoc code signature
6. Opens the app

You can also run the compiled app directly:

```bash
open KidLock.app
```

## First-time setup

1. Open KidLock.
2. macOS will ask for Accessibility permission. Open **System Settings → Privacy & Security → Accessibility**.
3. Enable KidLock.
4. Choose a lock shortcut and unlock word in **Settings**.
5. Test locking and unlocking while you are still in control of the Mac.

KidLock stores settings in macOS `UserDefaults`.

## Using KidLock

### Lock

1. Start and position the video.
2. Hold **Control**, **Option**, and **Command**.
3. Press the letter for the selected shortcut: `L`, `K`, or `P`.

The menu-bar padlock closes. With pointer blocking enabled, mouse and trackpad input are stopped too.

### Unlock

Type the unlock word with the keyboard. KidLock does not display the typed text.

The unlock word:

- Is case-insensitive
- Must contain at least four letters or numbers
- Is matched continuously as keys are typed
- Resets after three seconds without a key press

The app unlocks with a sound, if enabled, and restores pointer control.

### Menu-bar menu

Open the KidLock menu from the lock icon to:

- Lock the keyboard
- Show the expected unlock word
- Open Settings
- Open the built-in Guide
- Open About
- Quit the app

## Settings

| Setting | Default | Behavior |
| --- | --- | --- |
| Lock shortcut | `⌃⌥⌘L` | Keyboard chord used to enter lock mode |
| Unlock word | `unlock` | Word typed to unlock |
| Block trackpad and mouse | On | Prevent pointer, mouse, tablet, and gesture events |
| Keep screen awake | On | Prevent display and system sleep while locked |
| Play sounds | On | Play `Tink` on lock and `Glass` on unlock |
| Open at login | Off | Register KidLock as a macOS login item |

Changing the unlock word strips it to letters and numbers and falls back to `unlock` if fewer than four characters remain.

## Known limitations

KidLock is a helper and cannot block every possible macOS interaction:

- Holding the power button can turn off or sleep the Mac.
- Closing the lid can put the Mac to sleep.
- Some trackpad gestures or hardware-level controls may remain available.
- Wireless headphone, phone, watch, or remote controls may still change media.
- System password and security dialogs can interrupt normal behavior.
- Calls, notifications, updates, low-battery events, ads, and the next video can interrupt playback.

After an emergency, hold the power button until the screen turns off. The keyboard will return to normal after the Mac wakes or restarts.

## Project structure

```text
KidLock/
├── KidLock.swift           # App UI and keyboard/pointer interception
├── build.sh               # Build, package, sign, and launch script
├── AppIcon.icns           # macOS app icon
├── assets/screenshots/    # README screenshots and app icon
└── .gitignore
```

## Development

KidLock is a single-file Swift/Cocoa app. The main implementation in `KidLock.swift` uses:

- SwiftUI for the settings, guide, and about views
- AppKit for the menu bar and application window
- Core Graphics event taps for keyboard and pointer events
- Accessibility APIs for permission detection
- `ServiceManagement` for login-item registration
- `ProcessInfo` to keep the system awake

Build artifacts such as `KidLock.app`, Swift/Xcode output, and macOS metadata are ignored by Git.

## Author

Nnamdi Chidume

- Email: [kurtwanger40@gmail.com](mailto:kurtwanger40@gmail.com)
- GitHub: [github.com/philipszdavido](https://github.com/philipszdavido/)

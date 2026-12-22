<img src="docs/icon.png" width="96" align="right" alt="DockLock icon">

# DockLock · macOS Dock Size Lock

**Keep your Mac Dock at the size you chose.** DockLock prevents accidental resizing when you drag the Dock divider. Open it again to unlock.

[Download v1.0.0 for Mac](https://github.com/thomZ1/macos-dock-size-lock/releases/download/v1.0.0/DockLock-1.0.0-universal.zip) · [SHA-256](https://github.com/thomZ1/macos-dock-size-lock/releases/download/v1.0.0/SHA256SUMS) · [中文说明](README.zh-CN.md)

Universal binary for Apple silicon and Intel · macOS 12+ deployment target · Swift and AppKit

## How to lock the Dock size

1. Drag the divider on your Dock until the icons are the size you want.
2. Open **DockLock** and select **Lock Current Size**. The Dock briefly disappears as it restarts.
3. To resize later, open DockLock again and select **Unlock Size**. Drag the divider, then lock again if needed.

Cancel exits without changing anything. The lock also applies to the Dock size slider in System Settings. Adding, removing and moving apps still works. Magnification stays independent, so icons can still grow on hover.

## Install and verify

Download both files above to the same folder. In Terminal, change to that folder and run:

```sh
shasum -a 256 -c SHA256SUMS
```

Expect `DockLock-1.0.0-universal.zip: OK`. Unzip and drag DockLock to Applications.

**Signing:** The download is ad-hoc signed and has no Apple notarization. macOS may block it. You can review [the Swift source](main.swift) and build locally using the steps below.

## What changes on your Mac?

DockLock writes the current user's `size-immutable` preference in `com.apple.dock`, reads it back, then restarts that user's Dock. It leaves the numeric icon size alone. The setting persists after the app exits. DockLock has no login item, background service, analytics or network calls. A managed Mac can restrict this setting.

**Uninstall:** Unlock first, then move DockLock to Trash. If you already removed the app and the size is still locked, run these commands in Terminal to unlock and restart the Dock.

```sh
defaults write com.apple.dock size-immutable -bool false
killall -u "$(id -un)" Dock
```

## Build and test

With Xcode Command Line Tools installed, run these commands from the repository root on macOS.

```sh
./build.sh
.build/DockLock.app/Contents/MacOS/DockLock --test
.build/DockLock.app/Contents/MacOS/DockLock --check-ui
open .build/DockLock.app
```

The first test writes only to a temporary preferences domain and reads the real lock state. The UI test displays both dialogs and cancels them. Neither test restarts the Dock. The last command opens the app for manual use.

Run `./package.sh` to build both architectures, verify the signature and create a ZIP and checksum in `dist/`. See [release notes](https://github.com/thomZ1/macos-dock-size-lock/releases/tag/v1.0.0) for test coverage.

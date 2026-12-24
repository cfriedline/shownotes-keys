# ShowNotes Keys

Move through your ShowNotes speaker cards while your browser or slide deck keeps keyboard focus. This independent macOS menu bar app lets you change notes and slides separately.

| Shortcut | Action |
| --- | --- |
| Control + Option + Command + → | Next card |
| Control + Option + Command + ← | Previous card |
| ← or → alone | Handled by the foreground app |

## Build and install

You need a Mac, [Apple’s Command Line Tools](https://developer.apple.com/xcode/resources/) or Xcode, and a separate copy of ShowNotes (`com.shownotes.app`). The helper has no third-party dependencies.

1. If you don’t have the developer tools, run `xcode-select --install` and finish the installer.
2. Download or clone this repository. In Terminal, change to its root directory and run

   ```sh
   make
   open -R ".build/ShowNotes Keys.app"
   ```

3. Finder will select the built app. Drag it to Applications and launch it from there. **⇆** in the menu bar means both shortcuts registered.
4. In **System Settings → Privacy & Security → Accessibility**, add **ShowNotes Keys** with the **+** button and enable it. Quit the helper from **⇆** and reopen it.

The build is signed locally with an ad hoc signature. Build on the Mac where you’ll run it. If you rebuild or replace the app, you may need to remove the old Accessibility entry and add the new one.

## Present

In ShowNotes, select your deck and click **Present**. Leave the card open, then click your slides or browser. Use the shortcuts above to move between cards. The helper reserves both shortcuts globally until you choose **⇆ → Quit ShowNotes Keys**, even when ShowNotes is closed.

To start automatically, add the installed helper under **System Settings → General → Login Items & Extensions → Open at Login**. To uninstall, quit it, remove any login and Accessibility entries, and move the app to the Trash.

## Troubleshooting

- **Shortcut already in use?** Quit any other copy of the helper and check for conflicts in other apps and macOS Keyboard Shortcuts.
- **The icon appears but nothing moves?** Check Accessibility access for the installed copy. Make sure ShowNotes is running, visible, and presenting a card. Hidden apps and minimized windows are skipped.
- **Stopped working after an update?** Detection relies on a window titled `ShowNotes` and English accessibility labels such as `Card 1 title` or `Card 1 notes`. A different language or a change to the ShowNotes interface may prevent a match.

## Privacy

Accessibility is a broad macOS permission. On either shortcut, the helper checks ShowNotes window titles, minimized state, and accessibility elements for a card. If it finds one, it sends an arrow key directly to the ShowNotes process. It doesn’t record keystrokes, save notes, or make network requests. See [the event handler](Sources/main.swift) and [card detection](Sources/CardDetection.swift).

## Contributing

Run `make test build` before submitting a change. The tests use simulated accessibility elements and require no permissions. The build also checks the app’s property list and signature.

For a manual check, present a deck with at least two cards. Focus a text editor and try both shortcuts. Confirm that the card changes and focus stays in the editor. Plain arrows should move the cursor. Hide ShowNotes and verify the shortcuts leave the card unchanged.

For bug reports, include your macOS and ShowNotes versions, language, and steps to reproduce. Use sample notes and omit private deck content.

## License

[MIT](LICENSE) © 2026 Chris Friedline

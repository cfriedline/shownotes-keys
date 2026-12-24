# <img src="Assets/AppIcon.png" width="40" height="40" align="left" alt="">ShowNotes Keys

Move through your ShowNotes speaker cards while your browser or slide deck keeps keyboard focus. This independent macOS menu bar app lets you change notes and slides separately.

## Download and install

**[Download the latest ShowNotes Keys release](https://github.com/cfriedline/shownotes-keys/releases/latest)**

You’ll need macOS 15 Sequoia or later (Apple silicon or Intel) and a separate copy of [ShowNotes 2.0.x](https://shownotes.app/). You can install and run the downloaded app without `uv` or developer tools.

1. On the GitHub release page linked above, expand **Assets** and download the file ending in `.dmg`. The installers are attached to the release, separate from the repository’s `Assets/` folder and source code archives.
   - If you prefer the `.dmg.zip` download, double-click it to unpack the same DMG with its Finder icon.
2. Open the DMG, drag **ShowNotes Keys** to **Applications**, then eject the disk image.
3. Launch **ShowNotes Keys** from Applications. If macOS blocks it, follow the steps below. Once **⇆** appears in the menu bar, [allow control of ShowNotes](#allow-control-of-shownotes).

### If macOS can’t verify ShowNotes Keys

ShowNotes Keys is ad hoc signed and hasn’t been notarized by Apple. If macOS says it can’t verify the developer or check the app for malicious software, proceed only if you downloaded it from this project’s GitHub release and trust the app.

1. Dismiss the warning after trying to open **ShowNotes Keys** from **Applications**.
2. Open **System Settings → Privacy & Security** and scroll down to **Security**.
3. Find the message naming **ShowNotes Keys** and click **Open Anyway**. The button is available for about an hour after a blocked launch. If it’s missing, try opening the app again and return to this pane.
4. Authenticate if prompted, then click **Open** to confirm. macOS saves the exception for this app.

If macOS reports that the app is damaged or will harm your Mac, stop. Don’t override that warning. See [Apple’s guide to opening apps safely](https://support.apple.com/en-us/102445). You can also [build from source](#build-from-source).

### Allow control of ShowNotes

If the menu shows **⇆ → Allow Access to ShowNotes…**, select it and click **Open System Settings**. The dialog shows the path of the running helper. Use **Show in Finder** if you have multiple copies. You can also open **System Settings → Privacy & Security** manually if no prompt appears.

**macOS 27.3 and later — use Always for ShowNotes only**

1. Open **System & App Protection Override**. Click **+** and add the running copy of **ShowNotes Keys**. If it’s already listed, open its details.
2. For a new entry, click **Choose Apps** and select **ShowNotes** only. Leave control of your entire Mac off.
3. In the menu next to **ShowNotes**, select **Always** to avoid renewing permission before a talk. For temporary access, keep **Ask First** and choose **Allow Until Tomorrow** when prompted.

If the helper already has control of your entire Mac, [remove that grant and add it again with only ShowNotes selected](https://support.apple.com/en-us/149699).

**macOS 15 through 27.2 — broader Accessibility permission**

Open [**Accessibility**](https://support.apple.com/guide/mac-help/allow-accessibility-apps-to-access-your-mac-mh43185/mac) and turn on **ShowNotes Keys**. If it’s missing, click **+**, select the installed helper, and click **Open**. These versions can’t restrict Accessibility access to ShowNotes alone. Enable it only if you’re comfortable granting the helper permission to control other apps.

On either setup, reopen the ⇆ menu to refresh its status and test a shortcut in Present mode. Screen & System Audio Recording is unnecessary.

If you replace the app and the shortcuts stop working, you may need to remove the old permission entry and add the installed copy again.

## Presenting with Google Slides

One slide might take three cards of speaker notes. With ShowNotes Keys running, you can work through all three while your audience stays on the same slide.

Start your Google Slides slideshow. In ShowNotes, select your deck and click **Present**. Leave the speaker card visible over the slides, then click the slideshow underneath so Google Slides has keyboard focus.

| Default shortcut | What changes |
| --- | --- |
| → or ← alone | Move forward or back in Google Slides. Your notes stay put. |
| Control + Option + Command + → | Advance one ShowNotes card. The slide stays put. |
| Control + Option + Command + ← | Go back one ShowNotes card. The slide stays put. |

When you finish the last card for a slide, press **→** on its own to advance the slide. You can keep Google Slides in focus throughout the talk.

## Change the shortcuts

Click **⇆** in the menu bar to see your current shortcuts. Choose **Keyboard Shortcuts…** to change them.

![ShowNotes Keys menu with the next and previous card shortcuts, Keyboard Shortcuts, and Launch at Login](Assets/MenuBar.png)

Select a key for each action and include at least one of **Control**, **Option**, or **Command**. The picker uses US physical key positions for letters and numbers.

![Keyboard shortcut settings showing Control, Option and Command selected with the right arrow for Next card and left arrow for Previous card](Assets/KeyboardShortcuts.png)

Choose **Save** to apply your changes or **Cancel** to discard them. **Restore Defaults** fills in the original shortcuts for review.

At launch and on Save, the helper checks enabled macOS keyboard shortcuts and requests exclusive global registration. It rejects duplicate assignments and keeps your current shortcuts if either new one fails. If registration fails at launch, the menu says **Shortcuts inactive**. Choose new ones or free the conflict and save again.

macOS doesn't report every shortcut used by individual apps, custom keyboard handlers, or apps that aren't running. Avoid common editing shortcuts like Command+C. Test both combinations with your presentation apps open. Reopen the picker and save again to recheck system settings after changing them.

## Present

In ShowNotes, select your deck and click **Present**. Leave the card open, then click your slides or browser. Use the shortcuts above to move between cards. The helper reserves both shortcuts globally until you choose **⇆ → Quit ShowNotes Keys**, even when ShowNotes is closed.

## Launch at login

Open your installed copy and choose **⇆ → Launch at Login** to start the helper when you sign in. A checkmark means it’s enabled. Choose it again to turn it off. If approval is required, the menu item opens Login Items in System Settings. Quitting the app leaves this preference unchanged.

After replacing the app, check the menu and toggle the setting off and on if needed. To uninstall, quit it, remove any login and Accessibility entries, and move the app to the Trash.

## Troubleshooting

- **Shortcut already in use?** Quit any other copy of the helper and check for conflicts in other apps and macOS Keyboard Shortcuts.
- **The icon appears but nothing moves?** Check the installed copy’s [permission to control ShowNotes](#allow-control-of-shownotes). Make sure ShowNotes is running, visible, and presenting a card. Hidden apps and minimized windows are skipped.
- **Stopped working after an update?** Detection relies on a window titled `ShowNotes` and English accessibility labels such as `Card 1 title` or `Card 1 notes`. A different language or a change to the ShowNotes interface may prevent a match.

## Privacy

On macOS 27.3 and later, the helper requests control of ShowNotes specifically. On either shortcut, the helper checks ShowNotes window titles, minimized state, and accessibility elements for a card. If it finds one, it sends an arrow key directly to the ShowNotes process. It doesn’t record keystrokes, save notes, or make network requests. See [the event handler](Sources/main.swift) and [card detection](Sources/CardDetection.swift).

## Build from source

This optional installation method requires [Apple’s Command Line Tools](https://developer.apple.com/xcode/resources/) or Xcode. You can build, install, and test the app without `uv`.

1. If you don’t have the developer tools, run `xcode-select --install` and finish the installer.
2. Download or clone this repository. If you already have a copy in `~/Applications`, quit it and move it aside. In Terminal, change to the repository root and run

   ```sh
   make install
   open "$HOME/Applications/ShowNotes Keys.app"
   ```

3. Follow the [permission instructions](#allow-control-of-shownotes) for the copy in your personal Applications folder.

### Optional DMG packaging

**[uv](https://docs.astral.sh/uv/) is only required to package the DMG.** If you’re creating an installer for distribution, install `uv` and run `make dmg`.

The packaging script uses `uv` to run [Scripts/layout.py](Scripts/layout.py), which positions the icons and sets the Finder background. The build reads [VERSION](VERSION) and writes the versioned DMG and ZIP to `.build/`.

## Contributing

Open the repository folder in VS Code with the Swift extension. `Package.swift` describes the executable for editor navigation and `swift build`. Use `make` to create the signed app bundle.

Run `make test universal` to build and test locally. It runs tests on the host and checks both architectures and their minimum OS versions in the universal app. A local `make install` builds only for the host. The tests use simulated accessibility elements and shortcut registrations and require no permissions. The build also checks the app’s property list and signature.

GitHub Actions runs only `make test` on a single macOS 15 runner when a pull request targeting `main` opens, reopens, or receives new commits. Builds and releases are manual.

For a local startup check, quit any running copy and run `make smoke` after building. It verifies the signature, launches the app, checks that both shortcuts registered, and quits automatically. This requires a desktop session and available shortcuts. Building both architectures on one Mac only tests startup on that Mac.

For a manual check, present a deck with at least two cards. Focus a text editor and try both shortcuts. Confirm that the card changes and focus stays in the editor. Plain arrows should move the cursor. Hide ShowNotes and verify the shortcuts leave the card unchanged. Swap the shortcuts, relaunch to check persistence, and restore the defaults.

For bug reports, include your macOS and ShowNotes versions, language, and steps to reproduce. Use sample notes and omit private deck content.

## Publishing a release manually

1. Start from a clean checkout of the commit you want to release. Confirm that [VERSION](VERSION) contains the intended version and that the commit is on GitHub.
2. Install [`uv` for DMG packaging](#optional-dmg-packaging), then run `make test dmg`. This builds the universal app and checks the DMG and its ZIP. Quit any running copy and run `make smoke`.
3. In GitHub Releases, draft a new release. Create a tag matching the version (for example, `v0.0.1`) at the tested commit. Attach the matching `.dmg` and `.dmg.zip` from `.build/`.
4. Review the notes and files, then publish the release. Mention that the app is ad hoc signed and unnotarized.

The [publishing skill](.agents/skills/publish-shownotes-keys/SKILL.md) also covers manual releases with the GitHub CLI.

## License

[MIT](LICENSE) © 2026 Chris Friedline

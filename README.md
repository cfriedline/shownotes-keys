# ShowNotes Keys

Move through your ShowNotes speaker cards while your browser or slide deck keeps keyboard focus. This independent macOS menu bar app lets you change notes and slides separately.

## Presenting with Google Slides

One slide might take three cards of speaker notes. With ShowNotes Keys running, you can work through all three while your audience stays on the same slide.

Start your Google Slides slideshow. In ShowNotes, select your deck and click **Present**. Leave the speaker card visible over the slides, then click the slideshow underneath so Google Slides has keyboard focus.

| Default shortcut | What changes |
| --- | --- |
| → or ← alone | Move forward or back in Google Slides. Your notes stay put. |
| Control + Option + Command + → | Advance one ShowNotes card. The slide stays put. |
| Control + Option + Command + ← | Go back one ShowNotes card. The slide stays put. |

When you finish the last card for a slide, press **→** on its own to advance the slide. You can keep Google Slides in focus throughout the talk.

## Build and install

You need macOS 13 Ventura or later on Apple silicon or Intel, [Apple’s Command Line Tools](https://developer.apple.com/xcode/resources/) or Xcode, and a separate copy of **ShowNotes 2.0.x** (`com.shownotes.app`). The helper accepts 2.0 and 2.0 patch releases. It skips other versions and unreadable versions and displays a notice in the menu. The helper has no third-party dependencies.

1. If you don’t have the developer tools, run `xcode-select --install` and finish the installer.
2. Download or clone this repository. In Terminal, change to its root directory and run

   ```sh
   make install
   open "$HOME/Applications/ShowNotes Keys.app"
   ```

3. The first command builds and installs the app in your personal Applications folder. The second launches it. If you already have a copy there, quit it and move it aside before installing. Look for **⇆** in the menu bar. A warning symbol means a shortcut or permission needs attention.

### Allow control of ShowNotes

If the menu shows **⇆ → Allow Access to ShowNotes…**, select it and click **Open System Settings**. The dialog shows the path of the running helper. Use **Show in Finder** if you have multiple copies. You can also open **System Settings → Privacy & Security** manually if no prompt appears.

**macOS 27.3 and later — use Always for ShowNotes only**

1. Open **System & App Protection Override**. Click **+** and add the running copy of **ShowNotes Keys**. If it’s already listed, open its details.
2. For a new entry, click **Choose Apps** and select **ShowNotes** only. Leave control of your entire Mac off.
3. In the menu next to **ShowNotes**, select **Always** to avoid renewing permission before a talk. For temporary access, keep **Ask First** and choose **Allow Until Tomorrow** when prompted.

If the helper already has control of your entire Mac, [remove that grant and add it again with only ShowNotes selected](https://support.apple.com/en-us/149699).

**macOS 13 through 27.2 — broader Accessibility permission**

Open [**Accessibility**](https://support.apple.com/guide/mac-help/allow-accessibility-apps-to-access-your-mac-mh43185/mac) and turn on **ShowNotes Keys**. If it’s missing, click **+**, select the installed helper, and click **Open**. These versions can’t restrict Accessibility access to ShowNotes alone. Enable it only if you’re comfortable granting the helper permission to control other apps.

On either setup, reopen the ⇆ menu to refresh its status and test a shortcut in Present mode. Screen & System Audio Recording is unnecessary.

The build is signed locally with an ad hoc signature. Build on the Mac where you’ll run it. If you rebuild or replace the app, you may need to remove the outdated permission entry for ShowNotes Keys and add the installed copy again.

### Optional packaging

Skip this if you used `make install`. To create a drag-and-drop disk image, install [uv](https://docs.astral.sh/uv/) and run `make dmg`. Only packaging uses uv. It fetches the two Python libraries listed in `Scripts/layout.py` to position the icons and set the Finder background. The build reads the helper’s version from [VERSION](VERSION) for the menu, app metadata, and filenames. For example, version 0.0.1 produces `.build/ShowNotes-Keys-0.0.1.dmg` and a matching `.dmg.zip` that preserves the Finder icon during transfer.

Open the DMG, drag the app to Applications, and eject the image. The disk image includes a universal app for Apple silicon and Intel. It is not notarized. Gatekeeper may block downloaded copies. Building from source with `make install` requires no Apple Developer Program membership.

## Change the shortcuts

Open **⇆ → Keyboard Shortcuts…**. Select a key and modifiers for each action, then choose **Save**. Include Control, Option, or Command in each combination. The picker uses US physical key positions for letters and numbers. **Restore Defaults** fills in the original shortcuts for review. Choose **Save** to apply them or **Cancel** to discard changes.

At launch and on Save, the helper checks enabled macOS keyboard shortcuts and requests exclusive global registration. It rejects duplicate assignments and keeps your current shortcuts if either new one fails. If registration fails at launch, the menu says **Shortcuts inactive**. Choose new ones or free the conflict and save again.

macOS doesn't report every shortcut used by individual apps, custom keyboard handlers, or apps that aren't running. Avoid common editing shortcuts like Command+C. Test both combinations with your presentation apps open. Reopen the picker and save again to recheck system settings after changing them.

## Present

In ShowNotes, select your deck and click **Present**. Leave the card open, then click your slides or browser. Use the shortcuts above to move between cards. The helper reserves both shortcuts globally until you choose **⇆ → Quit ShowNotes Keys**, even when ShowNotes is closed.

## Launch at login

On macOS 13 or later, open your installed copy and choose **⇆ → Launch at Login** to start the helper when you sign in. A checkmark means it’s enabled. Choose it again to turn it off. If approval is required, the menu item opens Login Items in System Settings. Quitting the app leaves this preference unchanged.

After replacing the app, check the menu and toggle the setting off and on if needed. To uninstall, quit it, remove any login and Accessibility entries, and move the app to the Trash.

## Troubleshooting

- **Shortcut already in use?** Quit any other copy of the helper and check for conflicts in other apps and macOS Keyboard Shortcuts.
- **The icon appears but nothing moves?** Check the installed copy’s [permission to control ShowNotes](#allow-control-of-shownotes). Make sure ShowNotes is running, visible, and presenting a card. Hidden apps and minimized windows are skipped.
- **Stopped working after an update?** Detection relies on a window titled `ShowNotes` and English accessibility labels such as `Card 1 title` or `Card 1 notes`. A different language or a change to the ShowNotes interface may prevent a match.

## Privacy

On macOS 27.3 and later, the helper requests control of ShowNotes specifically. On either shortcut, the helper checks ShowNotes window titles, minimized state, and accessibility elements for a card. If it finds one, it sends an arrow key directly to the ShowNotes process. It doesn’t record keystrokes, save notes, or make network requests. See [the event handler](Sources/main.swift) and [card detection](Sources/CardDetection.swift).

## Contributing

Open the repository folder in VS Code with the Swift extension. `Package.swift` describes the executable for editor navigation and `swift build`. Use `make` to create the signed app bundle.

Run `make test universal` to build and test locally. It runs tests on the host and checks both architectures and their minimum OS versions in the universal app. A local `make install` builds only for the host. The tests use simulated accessibility elements and shortcut registrations and require no permissions. The build also checks the app’s property list and signature.

For pull requests targeting `main`, GitHub Actions runs `make test` on macOS 15 and 26 (Apple silicon) when the PR opens, reopens, or receives new commits.

Merging a PR into `main` or pushing a version tag builds the universal app once on macOS 26 (Apple silicon). CI runs unit tests and launches that same app on both Intel and Apple silicon running macOS 15 and 26. All four combinations must pass before a tag can publish a release. GitHub retains the test build for seven days.

The startup check verifies the signature, launches the app, checks that both shortcuts registered, and quits automatically. To run it locally, quit any running copy and run `make smoke` after building. This check needs a desktop session and available shortcuts.

The build checks the macOS 13 deployment target in both executable slices. [GitHub’s standard hosted runners](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) do not cover macOS 13 or 14. Runtime testing on those versions requires a separate Mac or runner. CI also leaves live presentations, permission prompts, and login behavior to manual testing.

For a manual check, present a deck with at least two cards. Focus a text editor and try both shortcuts. Confirm that the card changes and focus stays in the editor. Plain arrows should move the cursor. Hide ShowNotes and verify the shortcuts leave the card unchanged. Swap the shortcuts, relaunch to check persistence, and restore the defaults.

For bug reports, include your macOS and ShowNotes versions, language, and steps to reproduce. Use sample notes and omit private deck content.

## Publishing a release

Pushing a tag such as `v0.0.1` **publishes a GitHub Release** after both Mac jobs pass. PRs, merges, and ordinary branch pushes never publish. Use a new numeric `vMAJOR.MINOR.PATCH` tag matching [VERSION](VERSION) at the tagged commit. The workflow uses GitHub’s built-in token and needs write access to repository contents for the publish job.

To rehearse locally, quit the running helper and run these commands with `uv` installed. They create files in `.build` without creating a tag or contacting GitHub to publish.

```sh
make test universal smoke
GITHUB_REF_NAME="v$(cat VERSION)" make package-release
```

When ready to publish, check out the intended commit, confirm the push destination with `git remote -v`, and check that the tag is unused. To publish that commit, run

```sh
tag="v$(cat VERSION)"
git tag -a "$tag" -m "ShowNotes Keys $tag" &&
git push origin "refs/tags/$tag"
```

Watch **Actions → macOS build**. The release includes generated notes, the universal DMG, and a ZIP of that DMG for Finder metadata. The app is ad hoc signed and unnotarized. If a run fails, check for a draft or existing release before retrying. For agent-assisted publishing, use [the publishing skill](.agents/skills/publish-shownotes-keys/SKILL.md).

## License

[MIT](LICENSE) © 2026 Chris Friedline

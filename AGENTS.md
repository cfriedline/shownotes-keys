# ShowNotes Keys

## Project layout

- Edit the menu bar helper in `Sources/`. The executable starts in `Sources/main.swift`. `Package.swift` supports the Swift extension in VS Code. Use the Makefile for signed app bundles.
- Keep the helper compatible with macOS 13 on Intel and Apple silicon. `Info.plist` supplies the deployment target. Keep `Package.swift` aligned with it.
- `VERSION` holds the helper’s version. The ShowNotes 2.0.x compatibility check lives in `Sources/ShowNotesVersion.swift`.
- Packaging uses `Assets/AppIcon.png` and `Scripts/`. Build outputs go in `.build/`. Leave ignored root-level prototypes, old app copies, logs, and presentation material out of commits and release assets.

## Behavior to preserve

- Plain arrows stay with the foreground app. Only send key events to the supported ShowNotes process when the presentation card is detected. Keep checks for hidden apps and minimized windows.
- Keep shortcut changes atomic. If either shortcut conflicts, preserve both old registrations. macOS cannot detect every app-specific shortcut.
- Launch at Login is opt-in. Read its status from macOS. Use simulated settings in tests. Avoid logging note contents or changing user permissions during testing.

## Checks

- Run `make test` for the Swift tests in `Tests/main.swift`. The test target lists source files explicitly. Update that list when tests need additional files.
- Run `make universal` for both architectures. `make smoke` launches the existing bundle, temporarily registers shortcuts, and quits. It needs a desktop session and the shortcuts must be available. Report any checks that could not run.
- For packaging changes, run `make dmg` with `uv` installed. Inspect the disk image in a fresh Finder window. Keep the app on the left, Applications on the right, and the arrow between them. The ZIP contains the DMG.
- For workflow changes, lint `.github/workflows/build.yml` with `actionlint` when available. PR updates run unit tests. Merges into main and version tags test the same universal app on macOS 15 and 26 on both Intel and Apple silicon. A local cross-build alone cannot establish Intel runtime compatibility.

## Publishing

Use [publish-shownotes-keys](.agents/skills/publish-shownotes-keys/SKILL.md) for release preparation, publishing, or recovery. Pushing a matching version tag triggers a public release on a public repository. Keep routine development and local validation free of release side effects. Only the publish job needs write access to repository contents.

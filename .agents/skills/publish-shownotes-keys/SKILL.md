---
name: publish-shownotes-keys
description: Prepare a local ShowNotes Keys build, publish a manual GitHub Release with its DMG and ZIP, or verify an existing release.
---

# Publish ShowNotes Keys manually

GitHub Actions runs unit tests on PRs only. Work from the repository root. For a readiness check, stop after local preparation and report the version, commit, files and checks.

## Prepare

1. Check `git status --short --branch`, `git remote -v`, and `gh repo view --json nameWithOwner,url`. Use a clean checkout of the intended commit and confirm that commit is on the intended GitHub repository.
2. Read `VERSION`. For a version bump, commit the change before building. Check the matching tag, drafts, and existing releases. Distinguish missing tags from network or authentication errors. Older commits may contain tag-triggered publishing, so inspect their workflow before creating a tag.
3. On a Mac with uv installed, run `make test dmg`. Inspect the installer in Finder. Run `make smoke` with the shortcuts free and report any checks that could not run. A universal build alone does not verify startup on both architectures.

## Publish and verify

Only publish when the user has authorized a release for the selected version and repository. For a new tag, confirm HEAD is still the tested commit. The following command creates the tag at that commit and publishes the release with both files.

```sh
version=$(cat VERSION)
tag="v$version"
dmg=".build/ShowNotes-Keys-$version.dmg"
gh release create "$tag" "$dmg" "$dmg.zip" --target "$(git rev-parse HEAD)" \
  --title "ShowNotes Keys $tag" --generate-notes \
  --notes "The ZIP contains the same DMG with Finder metadata. The app is ad hoc signed and unnotarized."
```

For an existing tag, verify its remote commit matches the tested SHA and use `--verify-tag` in place of `--target`. Never move a published tag to retry a release.

Check `gh release view "$tag" --json url,isDraft,tagName,assets`. Verify both expected files and report the release URL. If publication fails, inspect the remote tag, drafts, and uploaded files before retrying. Do not delete or overwrite an existing release without authorization.

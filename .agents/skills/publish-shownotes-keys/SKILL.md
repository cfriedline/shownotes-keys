---
name: publish-shownotes-keys
description: Prepare, publish, or verify a ShowNotes Keys GitHub release from a version tag. Use for release readiness, version bumps for publication, tag pushes, or failed release runs.
---

# Publish ShowNotes Keys

Work from the repository root. Distinguish a readiness check from a request to publish. A tag push publishes publicly on a public repository. Only push when the user has authorized publication of this version to the identified remote.

## Prepare

1. Check `git status --short --branch`, `git remote -v`, and `gh repo view --json nameWithOwner,url`. Confirm the intended GitHub repository and push destination agree. If no remote exists, report that blocker and complete local checks. Creating a repository or changing its visibility is separate work.
2. Read `VERSION` and inspect the intended commit. The release tag is a lowercase v followed by the three numeric components. ShowNotes 2.0.x is the supported host app, independent of this version. For a bump, edit VERSION and get the change onto the target branch through the project's usual PR flow before tagging.
3. Check the intended commit against the remote branch. Normally release the tested commit on main. Check both the local and remote tag and look for an existing release or draft. Distinguish missing tags from network or authentication errors.
4. Verify `make test universal` and the startup check on a Mac, or review the corresponding CI results for the commit. The startup check needs a desktop session with the shortcuts free. For a local packaging rehearsal run the following from a clean checkout of the target commit.

```sh
tag="v$(cat VERSION)"
GITHUB_REF_NAME="$tag" make check-release-tag
make test universal smoke
GITHUB_REF_NAME="$tag" make package-release
```

For preparation only, report the tag, target commit, checks and any blockers. Stop before creating or pushing a tag.

## Publish

When authorized, set `commit` to the reviewed full commit SHA. Verify the tag matches that commit's VERSION. Substitute the verified remote for origin if needed.

```sh
tag="v$(git show "$commit:VERSION")"
git tag -a "$tag" "$commit" -m "ShowNotes Keys $tag"
git push origin "refs/tags/$tag"
```

Push only the intended tag. If it already exists locally, check the peeled commit with `git rev-parse "$tag^{commit}"` before reusing it. Never move a published tag as a retry.

## Verify

Find the push run with `gh run list --workflow build.yml --event push --commit "$commit"`. Match the tag and SHA, then run `gh run watch RUN_ID --exit-status`. CI tests the same universal app on Apple silicon and Intel before publishing. Check `gh release view "$tag" --json url,isDraft,tagName,assets` for a published release and two nonempty assets named ShowNotes-Keys-X.Y.Z.dmg and ShowNotes-Keys-X.Y.Z.dmg.zip. Report the release URL and asset links.

If the push or workflow fails, inspect remote state and `gh run view RUN_ID --log-failed` before retrying. For a transient failure with no release or draft, rerun failed jobs once if authorized. If a draft, partial upload, or conflicting tag exists, report it before replacing or deleting anything. A source fix for a published version needs a new version.

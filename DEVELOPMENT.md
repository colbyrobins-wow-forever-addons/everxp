# Development and release workflow

Features and fixes are tested in game before establishing a release version.
Keep the TOC at the last established version throughout development.

## Development cycle

1. Make focused changes and add regression coverage for changed behavior.
2. Run `scripts/check.ps1` from the repository root with Docker Desktop running.
   It runs `scripts/check.sh` on Ubuntu 24.04 with the same packages as CI:
   luacheck, all Lua 5.1 suites, and TOC file validation.
3. Leave feature and fix edits uncommitted while iterating through in-game tests.
4. The client loads the addon through a directory junction:
   `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/EverXP`
   -> this repository's `EverXP/` folder (set up 2026-11-29). Saved edits go live
   on `/reload`; restart the client after TOC or file additions. Remove the link
   only with `cmd /c rmdir "<client addon folder>"`, never a recursive delete.
5. Record the base commit (`git rev-parse --short HEAD`), uncommitted changes
   (`git status --short`), client build, date, backup, scenarios, and results.
6. Fix issues, rerun relevant checks, and repeat requested deployment and testing
   until the user accepts the results. Then commit the accepted changes together.

Without Docker, run each `tests/*_test.lua` from the repository root with Lua
5.1, or the existing ignored `.test-deps/` Lupa Lua 5.1 runtime. This fallback
omits luacheck and the scripted TOC check; record those separately.

## Release gate

After in-game acceptance and a request to prepare a release:

1. Choose the next version with the user. Update `EverXP/EverXP.toc`,
   `EverXP/CHANGELOG.md`, READMEs, `release/changelog-<version>.md`, and current
   upload metadata together. Update the project description when features change.
   Do not infer a published baseline from an old archive or upload guide.
2. Run the shared checks and confirm that runtime content matches the accepted
   test build. New runtime changes require relevant retesting.
3. Commit release changes and tag that commit `v<version>`. Prepare
   `dist/EverXP-<version>.zip` with `git archive`, containing only `EverXP/`.
   Keep archives ignored. Preparing a release does not authorize pushing a tag.
4. Publish only when requested. Push one version tag by name. Tag pushes run
   `.github/workflows/ci-release.yml`: checks must pass, the tag must match the
   TOC version, and `release/changelog-<version>.md` must exist. The packager
   creates the GitHub Release and `EverXP-v<version>-forever.zip`, and uploads
   to CurseForge when its configuration is present.
5. Record publication separately. After publication, move completed entries
   unchanged into `docs/development-history.md` and carry pending items forward.

Branch pushes and pull requests targeting `master` run checks without publishing.
The local archive keeps its existing name; the automated archive uses the
packager's version/flavor naming, as in Pally Seal Cooldowns.

## Publishing setup

- `origin` is `https://github.com/colbyrobins-wow-forever-addons/everxp.git`.
  As of 2026-11-29 it holds `master` (CI passing) and tags `v0.1.0`-`v0.5.0`.
- The EverXP CurseForge project ID, 1750530 (provided by the user on
  2026-11-29), is in `EverXP/EverXP.toc` as `## X-Curse-Project-ID`.
- The repository secret `CF_API_TOKEN` was set by the user on 2026-11-29
  (`gh secret set CF_API_TOKEN --repo colbyrobins-wow-forever-addons/everxp`).
  Check with `gh secret list`; the value is never recorded here.
- Without both, the workflow warns and skips the CurseForge upload, while
  GitHub release creation can proceed. Verify the public listing separately.
- Project description, logo, license, and listing fields remain manual updates.

## Current unreleased work

### 2026-11-29: 0.5.1 release preparation

- The user asked for a release so the CurseForge upload runs (the published
  `v0.5.0` tag predates the project ID). Version 0.5.1 (patch: release
  metadata only).
- Runtime Lua is identical to accepted build `f0ca126`. Changes since 0.5.0:
  TOC version and `## X-Curse-Project-ID: 1750530`, the changelog, the addon
  README, `release/changelog-0.5.1.md`, and `release/UPLOAD-GUIDE.md`.
- `CF_API_TOKEN` is set (confirmed with `gh secret list`, 2026-11-29).
- Local: `scripts/check.ps1` passed (luacheck, 5 Lua suites, TOC check).
- Tagged `v0.5.1` and built `dist/EverXP-0.5.1.zip` from the tag.
- Not published: the tag is not pushed and nothing is uploaded.

### 2026-11-29: Carried forward after 0.5.0

- CurseForge does not have 0.4.0 or 0.5.0: the release workflow skipped the
  upload without `## X-Curse-Project-ID` in the TOC and the `CF_API_TOKEN`
  secret. The published `v0.5.0` tag lacks the project ID, so upload
  `dist/EverXP-0.5.0.zip` manually with `release/UPLOAD-GUIDE.md` if wanted.
- Project ID 1750530 added to the TOC; it ships in 0.5.1. `CF_API_TOKEN` is
  set. Automatic upload is unverified until the `v0.5.1` workflow run.

## Test record template

- Date / base commit / uncommitted changes:
- Client build / deployment target / backup and hash verification:
- Local checks and results:
- In-game scenarios and observed results:
- Pending cases / known issues:
- User acceptance:
- Release preparation / publication status:

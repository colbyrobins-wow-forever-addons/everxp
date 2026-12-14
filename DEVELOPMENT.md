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

### 2026-12-13: 0.7.0 release preparation

- The user asked on 2026-12-13 to commit the rested XP work and make a new
  release. That is release authorization, not in-game confirmation: no
  in-game test was reported, and the entry below's checklist is still
  unverified in game.
- Version 0.7.0 (minor: new setting). Runtime matches commit `19325cf`; this
  commit changes only release metadata and documentation. `scripts/check.ps1`
  passes.
- Tag `v0.7.0` created locally, not pushed. Publication pending. Paste the
  updated `release/curseforge-description.md` (rested text line) by hand.

### 2026-12-02: Rested XP percentage in bar text

- XP text shows rested XP as a percentage of the level's required XP
  (`62.5% • 20.0% rested • 7,500 to level 22`), on both bar modes; hidden at zero. Committed as `19325cf`.
- **Show rested XP percentage in XP text** turns it on (saved, off by default);
  the rested fill and tooltip are unaffected.
- `scripts/check.ps1` passed (luacheck, five Lua suites, TOC). In-game acceptance pending. No version change.
  Check: the setting on both bar modes and after `/reload`, its row spacing, text while rested, as it drains and runs out, both bar modes, custom
  text color, and that the longer text fits with the kill estimate.

### 2026-11-30: Carried forward after 0.6.0

- CurseForge has 0.6.0 (automatic upload). Check the listing after
  moderation; description, logo, and license remain manual fields
  (`release/UPLOAD-GUIDE.md`). Paste the updated
  `release/curseforge-description.md` (reputation text line) by hand.

## Test record template

- Date / base commit / uncommitted changes:
- Client build / deployment target / backup and hash verification:
- Local checks and results:
- In-game scenarios and observed results:
- Pending cases / known issues:
- User acceptance:
- Release preparation / publication status:

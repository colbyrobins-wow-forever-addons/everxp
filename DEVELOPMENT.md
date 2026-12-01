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

### 2026-11-30: 0.6.0 release preparation

- The user reported in-game testing of both entries below as passing on
  2026-11-30 ("everything checks out") and asked to commit and release.
  Scenarios and client build were not recorded.
- Version 0.6.0 (minor: new reputation text and settings layout). Runtime
  matches the accepted build (`87067a6`, `4eea06a`); this commit changes only
  release metadata and documentation. `scripts/check.ps1` passes.
- Tag `v0.6.0` created locally, not pushed. Publication pending.

### 2026-11-30: One-row pick-one settings

- Committed as `4eea06a`.

- The settings menu's pick-one settings are single rows of checkboxes:
  `XP text visibility: [x] Always show [ ] On mouseover` and
  `Bar style: [x] Blizzard default [ ] Replacement`. Exactly one stays
  checked. (Radio buttons were tried and dropped in favor of checkboxes.)
  The controls below moved up 104 px (content height 700 -> 600).
  Accepted in game on 2026-11-30.

### 2026-11-30: Detailed reputation text

- With **Apply these settings to the reputation bar too** on, the reputation
  text (native bar and replacement) reads
  `Faction cur / max • x.x% • N to <next standing>`, colored like the XP text
  (plain with a custom text color). Standing names come from the client's
  `FACTION_STANDING_LABEL<n>` globals, with English fallbacks. A capped
  standing (no range left, or Exalted even when the client reports a
  1,000-point range) shows `Faction • Exalted`.
- Kept lean for Forever's vanilla-era content: friendship and renown factions
  do not exist there, so detection for them was written and then removed.
  Every standing is assumed to be on the Hated-to-Exalted ladder.
- Blizzard's latest text is remembered and restored when the option is turned
  off.
- Confirmed in game: Blizzard's reputation bar has no tooltip. EverXP does not
  add one; hover only controls text visibility.
- Committed as `87067a6`. Accepted in game on 2026-11-30.

### 2026-11-29: Carried forward after 0.5.1

- CurseForge has 0.5.1 (automatic upload). 0.4.0 and 0.5.0 were never uploaded
  there; 0.5.1 has the same runtime as 0.5.0, so no manual upload is needed.
- Check the CurseForge listing after moderation: description, logo, and
  license remain manual fields (`release/UPLOAD-GUIDE.md`).

## Test record template

- Date / base commit / uncommitted changes:
- Client build / deployment target / backup and hash verification:
- Local checks and results:
- In-game scenarios and observed results:
- Pending cases / known issues:
- User acceptance:
- Release preparation / publication status:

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

## Publishing setup still required

- `origin` is `https://github.com/colbyrobins-wow-forever-addons/everxp.git`.
  As of 2026-11-11 it holds `master` (CI passing) and tags `v0.1.0`-`v0.3.0`.
- Add the verified EverXP CurseForge project ID as `## X-Curse-Project-ID` in
  `EverXP/EverXP.toc`, and configure the repository secret `CF_API_TOKEN`.
  No ID or token has been guessed or copied from the other addon.
- Without both values the workflow warns and skips CurseForge upload, while
  GitHub release creation can proceed. Verify the public listing separately.
- Project description, logo, license, and listing fields remain manual updates.

## Current unreleased work

### 2026-11-29: 0.5.0 release preparation

- The user accepted the in-game results and asked to release a new version.
  Version 0.5.0 (minor: new features).
- Runtime matches accepted build `f0ca126`; the release commit changes only
  the TOC version and notes, the changelog, READMEs, and `release/` files.
- Local: `scripts/check.ps1` passed (luacheck, 5 Lua suites, TOC check).
- Tagged `v0.5.0` and built `dist/EverXP-0.5.0.zip` from the tag.
- Not published: the tag is not pushed and nothing is uploaded.

### 2026-11-29: Settings layout scrolls

- In game, the user reported settings going off screen after the reputation
  color row was added. The controls now sit in a scroll frame
  (`UIPanelScrollFrameTemplate`) in both the options panel and the standalone
  window (now 460 x 560). Mouse wheel scrolls. Without the template, the old
  fixed layout is used.
- Local: `scripts/check.ps1` passed.
- In game (2026-11-29, through the junction): user reported "it works".
  Accepted.

### 2026-11-29: Reputation replacement color options

- New **Reputation replacement color** dropdown: Standing color (default, from
  `FACTION_BAR_COLORS` by watched-faction reaction), Same as XP bar, or Custom
  color with its own picker. Bar reset also resets it.
- The added row pushed settings off screen in game; fixed by the scrolling
  layout above.
- Local: `scripts/check.ps1` passed (luacheck, 5 Lua suites, TOC check).
  In game (2026-11-29): user reported "it works". Accepted.
- No version change (TOC stays 0.4.0).

### 2026-11-29: Client junction set up

- Replaced the copied client folder (the released 0.4.0 runtime; Lua and fonts
  matched tag `v0.4.0`, and nine text files differed, likely line endings only)
  with a junction to `EverXP/`. The client was running during the switch, at
  the user's request.
- Backup: `C:/Users/colby/OneDrive/Documents/ChatGPT/addon-deployment-backups/EverXP-before-junction-ea33071-bf3462c9-59a3-4f6c-adc5-6cf548c7e98d`
  (21 files, all SHA-256 hashes match the original). All 22 files read through
  the junction match the source.
- Live build: base `ea33071` plus the uncommitted reputation bar changes below.
  Restart the client to load the new `Reputation.lua`.

### 2026-11-29: Reputation bar customization (in development)

- New opt-in setting **Apply these settings to the reputation bar too** applies
  text visibility, taller bar, replacement bar (color, height), and text style
  to the reputation bar. Reputation text mirrors Blizzard's label; the
  replacement lets hover reach Blizzard's bar and tooltip. Turning it off
  restores native font, height, visibility, and artwork.
- XP and reputation replacements now share suppression of container artwork,
  so a hidden bar in the same container cannot un-hide it.
- Settings layout moved down 32 px below the visibility options (standalone
  window 660 -> 692 px); check that the options canvas does not clip.
- Local: `scripts/check.ps1` passed (luacheck, 5 Lua suites, TOC check).
  New suite `tests/ever_xp_reputation_test.lua`.
- In game (2026-11-29, through the junction): user reported "that worked";
  individual scenarios and client build were not itemized. Accepted.
- Committed after acceptance; no version change (TOC stays 0.4.0).

### 2026-11-11: Carried forward after 0.4.0

- CurseForge listing for 0.4.0 is not uploaded; configure the project ID and
  token for automatic uploads, or upload `dist/EverXP-0.4.0.zip` manually.

## Test record template

- Date / base commit / uncommitted changes:
- Client build / deployment target / backup and hash verification:
- Local checks and results:
- In-game scenarios and observed results:
- Pending cases / known issues:
- User acceptance:
- Release preparation / publication status:

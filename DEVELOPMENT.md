# Development and release workflow

Features and fixes are tested in game before establishing a release version.
Keep the TOC at the last established version throughout development.

## Development cycle

1. Make focused changes and add regression coverage for changed behavior.
2. Run `scripts/check.ps1` from the repository root with Docker Desktop running.
   It runs `scripts/check.sh` on Ubuntu 24.04 with the same packages as CI:
   luacheck, all Lua 5.1 suites, and TOC file validation.
3. Leave feature and fix edits uncommitted while iterating through in-game tests.
4. Deploy only when requested: back up the client's existing `EverXP` directory
   outside this repository, copy only `EverXP/`, and verify copied file hashes.
   The existing target is
   `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/EverXP`.
   No junction is assumed. Reload the UI, or restart after TOC/file additions.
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

### 2026-11-11: Release 0.4.0 preparation

- User reported the in-game test of the 2026-11-11 fonts-and-resets deployment
  as accepted ("tested, all good") and requested release and publication of
  0.4.0. Detailed scenarios and the client build were not recorded.
- Updated TOC version and notes, `CHANGELOG.md`, READMEs,
  `release/changelog-0.4.0.md`, `curseforge-description.md`, and
  `UPLOAD-GUIDE.md`.
- Docker shared checks passed: luacheck 0 warnings in 6 files, all four Lua
  suites, TOC files. Runtime Lua and font files match the accepted deployment
  hashes; only TOC, CHANGELOG, and README differ (release metadata).
- CurseForge upload remains unconfigured (no project ID or token), so the
  release workflow is expected to skip it.

### 2026-11-11: XP text appearance settings

- New **XP text appearance** settings: font (game default, Friz Quadrata,
  Arial Narrow, Skurri, Morpheus), size 8-24 pt, outline (none/thin/thick),
  and an optional single custom text color with preview and Cancel. Applies to
  both Blizzard's bar and the replacement. Defaults match the previous look.
- Adds `TextStyle.lua` to the TOC, so the client needs a restart, not only
  `/reload`. The settings window grew from 480 to 640 px tall.
- Local verification: all four Lua suites pass under the Lupa fallback and
  `git diff --check` is clean. Docker was not running, so luacheck and the
  scripted TOC check were not run.
- In-game verification pending: font files load on the Forever client, the
  options canvas fits the new section, and text styling survives combat and
  bar-mode switches. Uncommitted; no version change (stays 0.3.0).
- Test deployment 2026-11-11: base `dc925ea` plus the uncommitted text
  appearance changes above, copied to the client `EverXP` folder (a real
  folder, not a junction). Backup:
  `addon-deployment-backups/EverXP-before-deploy-dc925ea-20261111-184512`
  (SHA-256 verified); all 9 deployed files match source hashes. The client was
  running during the copy and needs a restart. In-game acceptance pending.
- Font and outline are now dropdown menus: the modern `WowStyle1DropdownTemplate`
  menu when `MenuUtil` exists, else classic `UIDropDownMenu`, else the earlier
  cycle button. Settings window is 660 px tall. Lupa suites pass (luacheck not
  run). Which dropdown style the Forever client uses is unverified in game.
- Test deployment 2026-11-11 (dropdowns): same base, updated `Settings.lua`
  and `README.md` copied. Backup:
  `addon-deployment-backups/EverXP-before-deploy-dc925ea-20261111-184824`
  (SHA-256 verified); all 9 files match source. In-game acceptance pending.
- More fonts: bundled six SIL OFL 1.1 fonts from the google/fonts repository
  in `EverXP/Fonts` with their license files; added locale client fonts
  (Cyrillic Friz, Nimrod, Korean, Chinese, 2002) that are listed only when a
  hidden probe confirms they load; added optional LibSharedMedia fonts.
  Added **Reset to default** buttons (bar reset keeps bar mode). Lupa suites
  pass; luacheck not run (Docker down). In game pending: probe accuracy on the
  Forever client, bundled font rendering, and menu length/scrolling.
- Test deployment 2026-11-11 (fonts and resets): same base `dc925ea` plus all
  uncommitted changes, including `EverXP/Fonts/`. Backup:
  `addon-deployment-backups/EverXP-before-deploy-dc925ea-20261111-185923`
  (SHA-256 verified); all 21 files match source. Client was running and needs
  a full restart for the new font files. In-game acceptance pending.

### 2026-11-10: Release workflow alignment

- Adapted Pally Seal Cooldowns' shared Docker checks, tag-gated GitHub Actions,
  and packager configuration for EverXP and this repository's `master` branch.
- Adopted commit-after-in-game-acceptance guidance for feature/fix work and
  separated historical records into `docs/development-history.md`.
- Workflow setup is a separate local maintenance commit. Version stays 0.3.0.
- Local verification: Docker shared checks passed (luacheck: zero warnings,
  all three Lua suites, TOC files); historical records preserved exactly and
  Git whitespace checks passed. GitHub execution, packaging,
  and CurseForge upload require the remaining publishing setup and have not run.
- No runtime changes or new in-game acceptance are claimed. Existing historical
  test records retain their original status.

## Test record template

- Date / base commit / uncommitted changes:
- Client build / deployment target / backup and hash verification:
- Local checks and results:
- In-game scenarios and observed results:
- Pending cases / known issues:
- User acceptance:
- Release preparation / publication status:

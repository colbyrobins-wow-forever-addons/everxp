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
4. Publish only when requested. Push `master` first (`git push origin master`)
   so the release commit is on GitHub's branch, then push one version tag by
   name (`git push origin v<version>`). Tag pushes run
   `.github/workflows/ci-release.yml`: checks must pass, the tag must match the
   TOC version, and `release/changelog-<version>.md` must exist. The packager
   creates the GitHub Release and `EverXP-v<version>-forever.zip`, and uploads
   to CurseForge when its configuration is present.
5. Record publication separately. After publication, move completed entries
   unchanged into `docs/development-history.md`, carry pending items forward,
   commit the record, and push `master` again. Released versions must always
   live on `master` on GitHub, never only under a tag.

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

### 2027-01-01: 0.7.2 release preparation

- The user accepted the in-game results and asked to deploy 0.7.2 on
  2027-01-01, which authorizes both preparation and publication.
- Version 0.7.2 (patch: fix only). Runtime matches commit `11664f4`; this
  commit changes only release metadata and documentation. The CurseForge
  description is unchanged.
- Local: all five Lua suites pass with Lupa Lua 5.1, and every TOC file exists.
  Docker was not running, so luacheck was skipped locally; CI must pass on
  `master` before the tag is pushed.

### 2026-12-31: Reputation bar color after a standing change (user report)

- Report: "Went from neutral to friendly, but the bar was still yellow. Had to
  relog before it was green." The reporter's settings are unknown.
- Cause, from the `forever` branch of the `Gethe/wow-ui-source` mirror
  (1.60.1.71619): Blizzard's bar queues its new color texture until a level-up
  animation. `SetBarValues` looks for `supportsAnimation` on the bar, but the
  template sets it on the inner `StatusBar`, so the animation never runs and
  the queue is applied only when the watched faction changes or the UI loads.
  EverXP's replacement bar sets its own color and does not have this path.
- Fix: after each Blizzard reputation bar update, apply the queued texture. It
  runs whether or not reputation customization is on.
- Tested as uncommitted edits on base commit `6072241`. No version change.
- Local: all five Lua suites pass with Lupa Lua 5.1; the new regression test
  failed before the fix. Docker was not running, so luacheck and the TOC check
  were not run.
- In game, 2026-12-31 (user, client 1.60.1.71619, same build as the source
  read): simulated by painting the bar red, then swapping gear. With EverXP
  disabled the user first reported not being able to reproduce the stuck color.
- In game, 2027-01-01 (user screenshot): same simulation, asked for with EverXP
  disabled, printing the bar's state. After the gear swap the shown bar's
  texture was still `...Faction-Red`, `pendingBarTexture` was
  `...Faction-Green`, and `supportsAnimation` was nil. This confirms the cause:
  Blizzard queues the right color and does not apply it. The earlier report is
  unexplained.
- In game, 2027-01-01 (user screenshot): same simulation, asked for with EverXP
  enabled. The shown bar's texture and `pendingBarTexture` were both
  `...Faction-Green`, so the fix applied the queued color. The hidden second
  bar stayed red, as expected: Blizzard updates it only when it is shown.
- In game, 2027-01-01 (user): given the combat checklist (paint the bar red,
  swap weapons, use action bars during and after combat, watch for errors and
  blocked actions), reported "tested and no errors". Accepted.
- Not reported individually, so still unconfirmed: a real standing change, the
  reputation option turned off, and switching the watched faction.

### 2026-12-25: Carried forward after 0.7.1

- Still unverified in game: the rested XP checklist from 0.7.0 (2026-12-02
  entry in `docs/development-history.md`), and from 0.7.1 several fonts,
  reputation tracking with its option on and off, and height changes in combat.
- CurseForge has 0.7.1 (automatic upload). Check the listing after
  moderation, and paste the updated `release/curseforge-description.md`
  (rested text line, plus the reputation text line from 0.6.0 if not yet done)
  by hand. Description, logo, and license remain manual fields.

## Test record template

- Date / base commit / uncommitted changes:
- Client build / deployment target / backup and hash verification:
- Local checks and results:
- In-game scenarios and observed results:
- Pending cases / known issues:
- User acceptance:
- Release preparation / publication status:

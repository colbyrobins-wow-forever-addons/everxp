# Development and release workflow

Features and fixes are tested in game before establishing a release version.
Keep the TOC at the last established version throughout development.

## Development cycle

1. Make focused changes and add regression coverage for changed behavior.
2. Run `scripts/check.ps1` from the repository root with Docker Desktop running.
   It runs `scripts/check.sh` on Ubuntu 24.04 with the same packages as CI:
   luacheck, all Lua 5.1 suites, and TOC file validation.
3. Commit tested changes on an isolated topic branch and open a draft PR with
   regression evidence, risks and a client checklist. Wait for CI and independent
   review. Deploy only on request, from the exact clean PR head.
4. The client loads the addon through a directory junction:
   `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/EverXP`
   -> this repository's `EverXP/` folder (set up 2026-11-29). Saved edits go live
   on `/reload`; restart the client after TOC or file additions. Remove the link
   only with `cmd /c rmdir "<client addon folder>"`, never a recursive delete.
5. Record the tested SHA, client build, date, backup, scenarios and results on the PR.
6. Return to draft after any change and repeat checks, review and testing.
   Require passing CI, resolved findings and explicit in-game acceptance of the
   exact SHA before readiness or approval. Merge only on owner request.
   Documentation-only changes need owner review instead of a playtest.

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

### 2027-01-01: Carried forward after 0.7.2

- Still unverified in game: from 0.7.2, a real standing change (ask the user who
  reported it), the fix with the reputation option turned off, and switching the
  watched faction; the rested XP checklist from 0.7.0 (2026-12-02 entry in
  `docs/development-history.md`); and from 0.7.1, several fonts, reputation
  tracking with its option on and off, and height changes in combat.
- CurseForge has 0.7.2 (automatic upload). Check the listing after moderation,
  and paste the current `release/curseforge-description.md` by hand if not yet
  done (reputation text line from 0.6.0, rested text line from 0.7.0, and the
  Buy Me a Coffee link). Description, logo, and license remain manual fields.

## Test record template

- Date / base commit / uncommitted changes:
- Client build / deployment target / backup and hash verification:
- Local checks and results:
- In-game scenarios and observed results:
- Pending cases / known issues:
- User acceptance:
- Release preparation / publication status:

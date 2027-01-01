# Development history

## 2027-01-01: Release 0.7.2 publication

- Pushed `master` (`0842ffe`) on request and waited for its workflow run to pass
  (luacheck 0 warnings / 0 errors, five suites, TOC files), then pushed
  annotated tag `v0.7.2`. Its workflow run passed too.
- CurseForge: "Uploading EverXP-v0.7.2-forever.zip (1.60.1 release) to
  https://wow.curseforge.com/projects/1750530 ... Success!". Listing
  moderation and public visibility not yet checked.
- GitHub Release v0.7.2 is published with `EverXP-v0.7.2-forever.zip`;
  downloaded and verified: TOC 0.7.2, all 22 tagged files present with no
  extras, contents matching the tag apart from line endings. Local archive:
  `dist/EverXP-0.7.2.zip`, built from the tag.

## 2027-01-01: 0.7.2 release preparation

- The user accepted the in-game results and asked to deploy 0.7.2 on
  2027-01-01, which authorizes both preparation and publication.
- Version 0.7.2 (patch: fix only). Runtime matches commit `11664f4`; this
  commit changes only release metadata and documentation. The CurseForge
  description is unchanged.
- Local: all five Lua suites pass with Lupa Lua 5.1, and every TOC file exists.
  Docker was not running, so luacheck was skipped locally; CI must pass on
  `master` before the tag is pushed.

## 2026-12-31: Reputation bar color after a standing change (user report)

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

## 2026-12-25: Carried forward after 0.7.1

- Still unverified in game: the rested XP checklist from 0.7.0 (2026-12-02
  entry in `docs/development-history.md`), and from 0.7.1 several fonts,
  reputation tracking with its option on and off, and height changes in combat.
- CurseForge has 0.7.1 (automatic upload). Check the listing after
  moderation, and paste the updated `release/curseforge-description.md`
  (rested text line, plus the reputation text line from 0.6.0 if not yet done)
  by hand. Description, logo, and license remain manual fields.

## 2026-12-25: Release 0.7.1 publication

- Pushed `master` (`b4ba503`), then annotated tag `v0.7.1`, on request. Both
  workflow runs passed.
- CurseForge: "Uploading EverXP-v0.7.1-forever.zip (1.60.1 release) to
  https://wow.curseforge.com/projects/1750530 ... Success!". Listing
  moderation and public visibility not yet checked.
- GitHub Release v0.7.1 is published with `EverXP-v0.7.1-forever.zip`;
  downloaded and verified: TOC 0.7.1, all 22 tagged files present with no
  extras, contents matching the tag apart from line endings. Local archive:
  `dist/EverXP-0.7.1.zip`, built from the tag.

## 2026-12-25: 0.7.1 release preparation

- The user accepted the in-game results and asked to deploy the new version on
  2026-12-25, which authorizes both preparation and publication.
- Version 0.7.1 (patch: fixes only). Runtime matches commit `59990ce`; this
  commit changes only release metadata and documentation. `scripts/check.ps1`
  passes. The CurseForge description is unchanged.

## 2026-12-25: Text centering and taller-bar frame (user report)

- Report: with Blizzard's look, the text is slightly too high, and the taller
  bar grows the fill but not the frame.
- Cause, from the `forever` branch of the `Gethe/wow-ui-source` mirror: the label
  is anchored `CENTER` with `y="1"`, and the frame artwork fills the tracking
  container (17 px), which EverXP never resized. Blizzard also resets bar
  heights from the container height on each layout pass.
- Fix: center the label, and grow the container and its dividers by the same
  amount as the shown bar. Heights still wait for combat to end. The container
  keeps its native height in replacement mode and for an unstyled reputation bar.
- Tested as uncommitted edits on base commit `42274d5`. No version change.
- In-game result, 2026-12-25 (user): text is centered at the taller height but
  still slightly high at normal height; the replacement bar's text looks right
  at both. Follow-up: lower normal-height text another 0.5 px, to the same
  position as the replacement's (13 px bar on the same bottom edge). User
  accepted the retest: text and taller-bar frame look correct.
- Accepted in game by the user on 2026-12-25 ("it looks correct"). Not reported
  individually, so still unconfirmed: several fonts, reputation tracking with
  its option on and off, and height changes during combat.

## 2026-12-13: Carried forward after 0.7.0

- 0.7.0 was published without in-game testing. The rested XP checklist in
  `docs/development-history.md` (2026-12-02 entry) is still unverified in game.
- CurseForge has 0.7.0 (automatic upload). Check the listing after
  moderation, and paste the updated `release/curseforge-description.md`
  (rested text line, plus the reputation text line from 0.6.0 if not yet done)
  by hand. Description, logo, and license remain manual fields.

## 2026-12-13: Release 0.7.0 publication

- Pushed annotated tag `v0.7.0` (`9c8ddb1`) on request; `master` was not
  pushed. The workflow run passed: checks and the release job. The
  CurseForge skip warning did not fire.
- CurseForge: "Uploading EverXP-v0.7.0-forever.zip (1.60.1 release) to
  https://wow.curseforge.com/projects/1750530 ... Success!". Listing
  moderation and public visibility not yet checked.
- GitHub Release v0.7.0 is published with `EverXP-v0.7.0-forever.zip`;
  downloaded and verified: one `EverXP` folder, TOC 0.7.0, all 22 tagged
  files present with no extras, contents matching the tag apart from line
  endings. Local archive: `dist/EverXP-0.7.0.zip`, built from the tag.

## 2026-12-13: 0.7.0 release preparation

- The user asked on 2026-12-13 to commit the rested XP work and make a new
  release. That is release authorization, not in-game confirmation: no
  in-game test was reported, and the entry below's checklist is still
  unverified in game.
- Version 0.7.0 (minor: new setting). Runtime matches commit `19325cf`; this
  commit changes only release metadata and documentation. `scripts/check.ps1`
  passes.
- Tag `v0.7.0` created locally, not pushed. Publication pending. Paste the
  updated `release/curseforge-description.md` (rested text line) by hand.

## 2026-12-02: Rested XP percentage in bar text

- XP text shows rested XP as a percentage of the level's required XP
  (`62.5% • 20.0% rested • 7,500 to level 22`), on both bar modes; hidden at zero. Committed as `19325cf`.
- **Show rested XP percentage in XP text** turns it on (saved, off by default);
  the rested fill and tooltip are unaffected.
- `scripts/check.ps1` passed (luacheck, five Lua suites, TOC). In-game acceptance pending. No version change.
  Check: the setting on both bar modes and after `/reload`, its row spacing, text while rested, as it drains and runs out, both bar modes, custom
  text color, and that the longer text fits with the kill estimate.

## 2026-11-30: Carried forward after 0.6.0

- CurseForge has 0.6.0 (automatic upload). Check the listing after
  moderation; description, logo, and license remain manual fields
  (`release/UPLOAD-GUIDE.md`). Paste the updated
  `release/curseforge-description.md` (reputation text line) by hand.

## 2026-11-30: Release 0.6.0 publication

- Pushed `master` (`cf3225b`) and annotated tag `v0.6.0` on request. Both
  workflow runs passed: checks (luacheck 0 warnings, five suites, TOC files)
  and the release job. The CurseForge skip warning did not fire.
- CurseForge: "Uploading EverXP-v0.6.0-forever.zip (1.60.1 release) to
  https://wow.curseforge.com/projects/1750530 ... Success!". Listing
  moderation and public visibility not yet checked.
- GitHub Release v0.6.0 is published with `EverXP-v0.6.0-forever.zip`;
  downloaded and verified: one `EverXP` folder, TOC 0.6.0 with the project
  ID, all 22 tagged files matching, no extras. Local archive:
  `dist/EverXP-0.6.0.zip`, built from the tag.

## 2026-11-30: 0.6.0 release preparation

- The user reported in-game testing of both entries below as passing on
  2026-11-30 ("everything checks out") and asked to commit and release.
  Scenarios and client build were not recorded.
- Version 0.6.0 (minor: new reputation text and settings layout). Runtime
  matches the accepted build (`87067a6`, `4eea06a`); this commit changes only
  release metadata and documentation. `scripts/check.ps1` passes.
- Tag `v0.6.0` created locally, not pushed. Publication pending.

## 2026-11-30: One-row pick-one settings

- Committed as `4eea06a`.

- The settings menu's pick-one settings are single rows of checkboxes:
  `XP text visibility: [x] Always show [ ] On mouseover` and
  `Bar style: [x] Blizzard default [ ] Replacement`. Exactly one stays
  checked. (Radio buttons were tried and dropped in favor of checkboxes.)
  The controls below moved up 104 px (content height 700 -> 600).
  Accepted in game on 2026-11-30.

## 2026-11-30: Detailed reputation text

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

## 2026-11-29: Carried forward after 0.5.1

- CurseForge has 0.5.1 (automatic upload). 0.4.0 and 0.5.0 were never uploaded
  there; 0.5.1 has the same runtime as 0.5.0, so no manual upload is needed.
- Check the CurseForge listing after moderation: description, logo, and
  license remain manual fields (`release/UPLOAD-GUIDE.md`).

## 2026-11-29: Release 0.5.1 publication

- Pushed `master` (`d883747`) and annotated tag `v0.5.1` on request. Both
  workflow runs passed: checks (luacheck 0 warnings, five suites, TOC files)
  and the release job. The CurseForge skip warning did not fire.
- CurseForge: the packager reported project 1750530 with the token set, and
  "Uploading EverXP-v0.5.1-forever.zip (1.60.1 release) ... Success!". This
  is the first automatic CurseForge upload. Listing moderation and public
  visibility not yet checked.
- GitHub Release v0.5.1 is published with `EverXP-v0.5.1-forever.zip`;
  downloaded and verified: one `EverXP` folder, TOC 0.5.1 with the project
  ID, all 22 tagged files matching, no extras. Local archive:
  `dist/EverXP-0.5.1.zip`, built from the tag and verified.

## 2026-11-29: 0.5.1 release preparation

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

## 2026-11-29: Carried forward after 0.5.0

- CurseForge does not have 0.4.0 or 0.5.0: the release workflow skipped the
  upload without `## X-Curse-Project-ID` in the TOC and the `CF_API_TOKEN`
  secret. The published `v0.5.0` tag lacks the project ID, so upload
  `dist/EverXP-0.5.0.zip` manually with `release/UPLOAD-GUIDE.md` if wanted.
- Project ID 1750530 added to the TOC; it ships in 0.5.1. `CF_API_TOKEN` is
  set. Automatic upload is unverified until the `v0.5.1` workflow run.

## 2026-11-29: Release 0.5.0 publication

- Pushed `master` (`bfcc65c`, which also carried the unpushed 0.4.0
  publication record `ea33071`) and annotated tag `v0.5.0` on request. Both
  workflow runs passed: checks (luacheck 0 warnings, five suites, TOC files)
  and the release job.
- GitHub Release v0.5.0 is published with `EverXP-v0.5.0-forever.zip`;
  downloaded and verified: one `EverXP` folder, TOC 0.5.0, all 22 tagged
  files present with matching content and no extras. Local archive:
  `dist/EverXP-0.5.0.zip`, built from the tag and verified (CRLF text from
  `core.autocrlf`, content identical).
- CurseForge upload was skipped by the workflow (no `X-Curse-Project-ID` or
  `CF_API_TOKEN`). Upload manually with `release/UPLOAD-GUIDE.md` if wanted.

## 2026-11-29: 0.5.0 release preparation

- The user accepted the in-game results and asked to release a new version.
  Version 0.5.0 (minor: new features).
- Runtime matches accepted build `f0ca126`; the release commit changes only
  the TOC version and notes, the changelog, READMEs, and `release/` files.
- Local: `scripts/check.ps1` passed (luacheck, 5 Lua suites, TOC check).
- Tagged `v0.5.0` and built `dist/EverXP-0.5.0.zip` from the tag.
- Not published: the tag is not pushed and nothing is uploaded.

## 2026-11-29: Settings layout scrolls

- In game, the user reported settings going off screen after the reputation
  color row was added. The controls now sit in a scroll frame
  (`UIPanelScrollFrameTemplate`) in both the options panel and the standalone
  window (now 460 x 560). Mouse wheel scrolls. Without the template, the old
  fixed layout is used.
- Local: `scripts/check.ps1` passed.
- In game (2026-11-29, through the junction): user reported "it works".
  Accepted.

## 2026-11-29: Reputation replacement color options

- New **Reputation replacement color** dropdown: Standing color (default, from
  `FACTION_BAR_COLORS` by watched-faction reaction), Same as XP bar, or Custom
  color with its own picker. Bar reset also resets it.
- The added row pushed settings off screen in game; fixed by the scrolling
  layout above.
- Local: `scripts/check.ps1` passed (luacheck, 5 Lua suites, TOC check).
  In game (2026-11-29): user reported "it works". Accepted.
- No version change (TOC stays 0.4.0).

## 2026-11-29: Client junction set up

- Replaced the copied client folder (the released 0.4.0 runtime; Lua and fonts
  matched tag `v0.4.0`, and nine text files differed, likely line endings only)
  with a junction to `EverXP/`. The client was running during the switch, at
  the user's request.
- Backup: `C:/Users/colby/OneDrive/Documents/ChatGPT/addon-deployment-backups/EverXP-before-junction-ea33071-bf3462c9-59a3-4f6c-adc5-6cf548c7e98d`
  (21 files, all SHA-256 hashes match the original). All 22 files read through
  the junction match the source.
- Live build: base `ea33071` plus the uncommitted reputation bar changes below.
  Restart the client to load the new `Reputation.lua`.

## 2026-11-29: Reputation bar customization (in development)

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

## 2026-11-11: Carried forward after 0.4.0

- CurseForge listing for 0.4.0 is not uploaded; configure the project ID and
  token for automatic uploads, or upload `dist/EverXP-0.4.0.zip` manually.

## 2026-11-11: Release 0.4.0 publication

- Pushed `master` (`3ee25df`) and annotated tag `v0.4.0` on request. Both
  workflow runs passed: checks (luacheck 0 warnings, four suites, TOC files)
  and the release job.
- GitHub Release v0.4.0 is published with `EverXP-v0.4.0-forever.zip`
  (21 files; bundled fonts byte-identical to the tag). Local archive:
  `dist/EverXP-0.4.0.zip`, built from the tag and verified.
- CurseForge upload was skipped by the workflow (no `X-Curse-Project-ID` or
  `CF_API_TOKEN`). Upload manually with `release/UPLOAD-GUIDE.md` if wanted.

## 2026-11-11: Release 0.4.0 preparation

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

## 2026-11-11: XP text appearance settings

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

## 2026-11-10: Release workflow alignment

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

## 2026-11-06: CurseForge upload kit

- Added `release/` following the Pally Seal Cooldowns process:
  `UPLOAD-GUIDE.md` (project/file fields, submission steps, assistant prompt),
  `curseforge-description.md`, and `changelog-0.3.0.md`. The logo stays at
  `assets/everxp-logo.png`. Added the development cycle and release gate above.
- Documentation only, committed after tag `v0.3.0`; the tag and
  `dist/EverXP-0.3.0.zip` are unchanged because the archive contains only
  `EverXP/`. No upload or publication.

## 2026-11-06: 0.3.0 release preparation

- User requested packaging after the kills estimate test deployment; treated as
  acceptance and release authorization. Detailed in-game results/client build
  were not provided; no independent in-game verification is claimed.
- Committed the deployed working tree unchanged as `4bc0ebf`; runtime Lua files
  match the deployed files (line endings normalized). Updated the version,
  addon description, READMEs, and changelog.
- All three Lua 5.1 test files, TOC references, and whitespace checks passed.
- Package `EverXP/` from local tag `v0.3.0` as `dist/EverXP-0.3.0.zip`;
  verify archive paths and contents against tagged source. Preserve old ZIPs.
- No upload, push, or publication requested.

## 2026-11-06: Kills estimate test deployment

- Deployed the working tree (base commit `f0c01df` plus the uncommitted kills
  estimate changes in `EverXP.lua`, `Presentation.lua`, `XPText.lua`, README,
  and CHANGELOG) to
  `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/EverXP`.
  All eight deployed files matched source SHA-256 hashes.
- All eight previous files backed up and hash-verified at
  `C:/Users/colby/OneDrive/Documents/ChatGPT/addon-deployment-backups/EverXP-before-f0c01df-uncommitted-fe90cd141f6340d89c6741a745230180`.
- Saved settings unchanged. Reload, kill a mob, and check the `~N kills` bar
  text and tooltip line, including rested kills and quest XP not changing it.
  In-game acceptance pending. Version remains 0.2.0; no release or publication.

## 2026-11-06: Kills to next level estimate

- Parse the localized `COMBATLOG_XPGAIN_FIRSTPERSON` kill message from
  `CHAT_MSG_COMBAT_XP_GAIN`; quest/exploration XP never counts as a kill.
  Rested and group suffixes are accepted; the reported total (including rested
  bonus) is used. The last kill's XP is kept for the session only.
- Bar text appends `~N kills` (rounded up) and the tooltip adds a "Kills to
  level (est.)" line once a kill has been seen. Nothing shows before the first kill.
- All three Lua 5.1 test files passed through local Lupa, including English and
  positional localized templates, non-kill messages, rounding, singular text,
  and live bar/tooltip updates. Whitespace checks passed. In-game verification
  pending. No deployment or version change; version remains 0.2.0.

## 2026-11-05: 0.2.0 release preparation

- User requested packaging after test deployment of `1153d78`; treated as
  acceptance and release authorization. Detailed in-game results/client build
  were not provided; no independent in-game verification is claimed.
- Runtime Lua files remain identical to deployed commit `1153d78`. Updated the
  version, addon description, README, and changelog for changes since 0.1.1.
- All three Lua 5.1 test files, TOC references, and whitespace checks passed.
- Package `EverXP/` from local tag `v0.2.0` as `dist/EverXP-0.2.0.zip`;
  verify archive paths and contents against tagged source. Preserve old ZIPs.
- No upload, push, or publication requested.

## 2026-11-05: Border and height slider test deployment

- Deployed clean source commit `1153d78` to
  `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/EverXP`.
  All eight deployed files matched source SHA-256 hashes.
- All eight previous files backed up and hash-verified at
  `C:/Users/colby/OneDrive/Documents/ChatGPT/addon-deployment-backups/EverXP-before-1153d78-c77952e92b6349dfb0dec201e30aaf89`.
- Saved settings unchanged. Reload and test the full-width border and 8-32 px
  replacement height slider under `/everxp`, including persistence and combat
  deferral. In-game acceptance remains pending.
- Version remains 0.1.1; no release archive, tag, or publication.

## 2026-11-05: Replacement height control

- Added a saved replacement height slider, bounded to 8–32 pixels in integer
  steps. Defaults to the previous 13/18-pixel preference until adjusted.
  Default-bar height retains its existing checkbox. Replacement height grows
  upward from the native bottom edge and applies after combat ends.
- All three Lua 5.1 test files passed, including bounds, malformed preferences,
  rounding, slider refresh recursion prevention, and combat deferral.
  Whitespace checks passed. Border/slider appearance still needs in-game testing.
- No deployment or release version change.

## 2026-11-05: Replacement bar outline

- Added a thin gray outline around the full replacement frame so the empty
  portion and total bar extent remain visible. Edges follow the frame's size
  independently of current/rested XP and the selected fill color.
- All three Lua 5.1 test files and whitespace checks passed locally.
  In-game visual verification remains pending. No deployment or version change.

## 2026-11-05: Replacement bar test deployment

- Deployed clean source commit `eb8b56d` to
  `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/EverXP`.
  All eight deployed files matched source SHA-256 hashes.
- All seven previous files backed up and hash-verified at
  `C:/Users/colby/OneDrive/Documents/ChatGPT/addon-deployment-backups/EverXP-before-eb8b56d-6ef2564f98dd43e78517849637b8601c`.
- Saved settings unchanged. Reload, open `/everxp`, select the solid replacement,
  and test the color picker, including Cancel and persistence after reload.
  In-game validation and acceptance remain pending.
- Version remains 0.1.1; no release archive, tag, or publication.

## 2026-11-05: Optional replacement bar and color picker

- Added default/replacement mode choices and a replacement RGB color picker.
  Default remains Blizzard's bar; removed unsuccessful divider modifications.
  Replacement uses solid fills, lighter rested preview, existing text and hover
  details, and native position/height. Mode and height changes defer in combat.
- Native bar and container regions are visually suppressed only while a valid
  replacement is shown; native alpha updates are captured for restoration.
  Blizzard's layout/visibility logic stays active; reputation artwork restores
  when XP hides. Color preview and Cancel work with modern and legacy pickers.
- All three Lua 5.1 test files passed through local Lupa, including mode changes,
  native alpha refresh/restoration, unavailable XP, rested clamping, mouseover,
  malformed color normalization, and picker preview/cancel. TOC references and
  whitespace checks passed. No in-game verification or deployment of this feature.
- In-game checklist: both mode choices, color wheel preview/OK/Cancel and reload
  persistence, normal/tall heights, XP gains and rested XP, hover tooltip,
  reputation switching, and mode changes during combat. Confirm no default
  divider artwork remains visible in replacement mode. Version stays 0.1.1.

## 2026-11-05: Correct divider removal after in-game feedback

- Deployed clean correction commit `94eea49` to the WoW Forever EverXP directory;
  all seven source files verified by SHA-256. Previous files backed up and verified:
  `C:/Users/colby/OneDrive/Documents/ChatGPT/addon-deployment-backups/EverXP-before-94eea49-0f6461a2e01a4119b17f6ddeef350a6e`.
  Saved settings unchanged. Reload the UI for the retest.

- User reported that `ac35bc4` changed colors but left divider lines visible.
  Removed the fill override so Blizzard supplies the original XP/rested colors.
- Hide Classic container border artwork while its XP bar is shown; segment
  marks are baked into this artwork. This also removes the decorative border.
  Restore original artwork alpha when XP hides so reputation retains its frame.
  Legacy bars without container artwork are left unchanged.
- Both Lua 5.1 suites and diff whitespace checks passed. Regression checks cover
  original fill preservation, both border styles, repeat application, XP return,
  restoring shared artwork, and missing containers. In-game retest pending.
- Version remains 0.1.1.

## 2026-11-05: Solid XP test deployment

- Deployed clean source commit `ac35bc4` to
  `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/EverXP`.
  All seven deployed files matched source SHA-256 hashes.
- Previous installation backed up and hash-verified at
  `C:/Users/colby/OneDrive/Documents/ChatGPT/addon-deployment-backups/EverXP-before-ac35bc4-d8de7b0a45b84c01a04abfb0a3d31751`.
- Saved settings untouched. Reload the UI and check the continuous fill,
  rested colors, XP gains, and normal/tall heights. In-game acceptance pending.
- Version remains 0.1.1; no release archive, tag, or publication.

## 2026-11-05: Solid XP fill

- Replace the XP and rested fill textures with a continuous solid texture.
  Reapply after native texture refreshes; retain native color and XP values.
- Both Lua 5.1 suites passed through the local Lupa runtime, including
  regression coverage for legacy/manager bars and native texture refreshes.
  TOC file references and `git diff --check` passed.
- In-game appearance remains pending. Check normal/tall heights, rested and
  unrested colors, XP gains, and reputation layout changes after deployment.
- No deployment or version change. Identify this development build by its
  Git commit; version remains 0.1.1.

## 2026-11-04: New WoW Forever installation deployment

- Deployed clean source commit `d23c4c2` (version 0.1.1) to
  `C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/EverXP`.
- No existing EverXP directory was present, so no backup was needed.
  All seven deployed files matched source SHA-256 hashes. Saved settings
  and other addons were untouched.
- Both Lua 5.1 test suites and TOC reference checks passed locally.
  In-game verification remains pending; launch the new client, enable EverXP,
  and check XP display and `/everxp` settings.
- No version change, release archive, tag, or publication.

## 2026-10-17: 0.1.1 release preparation

- User requested a new release after settings-menu test deployment, treated
  as acceptance and release authorization. Detailed in-game results and client
  build were not supplied; no independent in-game validation is claimed.
- Runtime remains identical to deployed commit `549cad1`; only release metadata
  and documentation change. Earlier pending-test entries remain historical.
- Package `EverXP/` from local tag `v0.1.1` as `dist/EverXP-0.1.1.zip`.
  Keep the previous archive intact. No upload or publication requested.
- Both Lua 5.1 suites and TOC reference checks passed; Git comparison verified
  unchanged runtime Lua files against `549cad1`.

## 2026-10-17: Settings menu test deployment

- Deployed clean commit `549cad1` to
  `C:/Program Files (x86)/World of Warcraft/_classic_beta_/Interface/AddOns/EverXP`.
  All seven source files verified by SHA-256 after copying.
- Previous installation backed up and hash-verified at
  `C:/Users/colby/OneDrive/Documents/ChatGPT/addon-deployment-backups/EverXP-before-549cad1-80ac0d3bbcf243219fdef9b3f521d389`.
- Saved settings untouched. Reload the UI and open Esc > Options > AddOns >
  EverXP. Test visibility choices, taller-bar toggle, reopening, and persistence
  after reload. In-game layout and acceptance remain pending.
- Local Lua suites passed before deployment. Version remains 0.1.0; no release
  ZIP update or publication. Actual client build was not captured.

## Unreleased: AddOns settings menu

- Added EverXP to Esc > Options > AddOns with direct visibility and bar-height
  controls. Registration supports modern Settings and legacy Interface Options,
  retries on addon/world events, and avoids duplicate categories.
- The optional `/everxp` shortcut opens the menu; a standalone window remains
  available when no supported options menu API exists. Preferences save and
  apply immediately, with bar height still deferred during combat.
- Both Lua 5.1 suites passed, including menu registration, reentry, direct edits,
  API availability, and shortcut routing. In-game layout and interaction need
  acceptance. Version remains 0.1.0; existing release ZIP is unchanged.

## 2026-10-17: 0.1.0 release preparation

- User requested an upload build after test deployment; treated as acceptance
  and authorization for the initial 0.1.0 release. Detailed in-game scenarios
  and client build were not supplied; no independent in-game test is claimed.
- Runtime Lua files remain identical to tested deployment commit `3e387fb`.
  Only version metadata and documentation changed for this release.
- Both Lua 5.1 suites and TOC reference checks passed. Git comparison confirmed
  the runtime Lua files are unchanged from `3e387fb`.
- Release archive: `dist/EverXP-0.1.0.zip`, from local tag `v0.1.0`, containing
  only `EverXP/`, its runtime files, README, and changelog.
- Keep archives ignored. Public upload and publication remain separate.

## 2026-10-17: EverXP test deployment

- Deployed clean source commit `3e387fb` to
  `C:/Program Files (x86)/World of Warcraft/_classic_beta_/Interface/AddOns/EverXP`.
  All six files matched source SHA-256 hashes.
- Moved the previous ForeverXP installation outside AddOns and verified its
  backup hashes at
  `C:/Users/colby/OneDrive/Documents/ChatGPT/addon-deployment-backups/EverXP-before-3e387fb-a094b63a4d3849928bdeddd498fdfde9/ForeverXP`.
- WoW was running. Saved variables were left untouched; EverXP starts with
  defaults unless its settings already exist. Restart the client to discover
  the renamed folder, enable EverXP, and test `/everxp` settings and XP updates.
- Both Lua suites passed before deployment. In-game testing and acceptance
  remain pending. Interface 16001; actual running client build not captured.
- No version assignment, release ZIP, or publication.

## 2026-10-17: EverXP rename

- Current addon name, installation folder, TOC, entry point, UI identifiers,
  commands, test filenames, and artwork filenames use EverXP.
- Install `EverXP/` and use `/everxp`. Saved settings now use `EverXPDB`.
  See the addon README for migrating existing saved settings.
- Package only `EverXP/` into ignored `dist/`. Release version and in-game
  acceptance remain pending. No deployment or publication performed.
- Earlier entries below retain the names and paths used at the time.
- Local validation: both Lua 5.1 suites pass using Lupa 2.8 installed in this
  project's ignored `.test-deps/`. Checks include renamed slash registration
  and settings title. In-game rename and saved-settings migration remain untested.

## 2026-10-17: Standalone project migration

- Moved the unchanged ForeverXP folder and both focused Lua test suites from
  `../wow-addons-pallysealcooldowns`. Original Git history remains in that
  repository; latest addon change: `5db969d0ce62d007ed85d79c0c7f94a871a90d2f`.
- Preserve the `ForeverXP` installation directory and `ForeverXPDB` saved variable.
- No runtime changes, version assignment, deployment, or publication.
- Run the two `tests/*_test.lua` files from this project root with Lua 5.1.
  Attempted the migration check using the original project's Lupa Lua 5.1 runtime;
  access to `.test-deps/lupa/__init__.py` was denied even with escalation, so
  the tests could not run. Prior passing runs are recorded below.
- In-game acceptance of the latest settings changes remains pending. After
  acceptance and release preparation authorization, assign release metadata,
  rerun checks, and package only `ForeverXP/` under ignored `dist/`.
- Commit focused changes after relevant checks. Never commit local dependencies,
  build archives, or deployment backups. Push and publish only when requested.

## Previous development history

### 2026-10-16: Forever XP settings window

- `/foreverxp` and `/foreverxp settings` open a movable window with mutually
  exclusive always/mouseover visibility choices and a taller-bar checkbox.
  Changes save and apply immediately; height changes still defer in combat.
  The window supports Escape/close and refreshes saved values when reopened.
- Diagnostic output moved to `/foreverxp status`; existing setting shortcuts
  remain available. All ten Lua 5.1 suites pass, including window control state,
  callback application, reopening, combat notices, and slash-command routing.
- Actual client layout and interaction remain pending in-game verification.

### 2026-10-16: XP text visibility setting

- Added saved `/foreverxp always` (default) and `/foreverxp mouseover` options.
  The full text format and default-position tooltip are preserved. Only the
  text hides when idle in mouseover mode; the XP bar remains visible.
- Focused Lua coverage verifies native refresh suppression, hover/leave,
  persistence through settings normalization, and switching during combat.
  In-game verification remains pending.

### 2026-10-16: one permanent full XP display

- Full styled XP totals, percentage, and XP to next level now show at all times.
  Hover changes only the tooltip. Removed compact/full commands and retired
  the saved mode preference; tall/normal height choices remain available.
- Focused Forever XP Lua 5.1 suite covers full text without hover, unchanged
  text on hover/leave, and migration from the old compact preference.
  In-game confirmation remains pending.

### 2026-10-16: Forever XP default tooltip position

- Use Blizzard's default screen tooltip anchor for expanded XP details instead
  of anchoring above the bar. Retains ownership for refresh and leave handling.
- Focused Forever XP Lua 5.1 suite passes, including default-anchor coverage.
  In-game positioning confirmation remains pending.

### 2026-10-16: Forever XP presentation and tooltip

- User confirmed the container discovery repair works, then requested styled
  compact/full text, optional taller bar, and expanded hover information.
- Compact default: gold percentage and soft-white XP remaining/next level;
  hover expands current/required XP. Text uses an outline and subtle shadow.
- Tooltip shows current/required XP, percentage, next-level XP, and rested bonus
  XP. Includes rested tick hover and guards against delayed native tooltip text
  overwrites. It never replaces unrelated owned tooltips during XP updates.
- Saved `/foreverxp compact|full` and `/foreverxp tall|normal` controls. Normal
  height remains the default; tall is 18 pixels minimum. Height/font changes
  defer during combat; native bar colors and rested indicator remain intact.
- All nine Lua 5.1 suites pass, including hover transitions, tooltip refreshes,
  formatting, combat-deferred height, and restoring original height. Visual fit,
  tooltip behavior, tall-bar layout, and persistence still need in-game retest.

### 2026-10-16: Forever XP bar discovery repair

- First in-game report: addon loaded but did not change the bar. Initial
  discovery only supported `MainMenuExpBar`; installed XPForever code identifies
  the newer status-tracking manager and its per-container experience bars.
- Added discovery and independent bindings for all manager XP bar copies,
  including reputation layout changes, plus native SetShown handling.
- Added `/foreverxp` attachment/XP status and a warning when XPForever is loaded.
  XPForever is installed and its code hides Blizzard's bar; whether it is enabled
  in the user's current session is not known. Other addons are left unchanged.
- All nine Lua suites pass, now including newer container discovery, late
  loading, combat deferral, multiple XP copies, and the conflict diagnostic.
  Actual client verification remains pending after redeployment.

### 2026-10-16: Forever XP development addon

- Added the independent `ForeverXP` addon for interface 16001. It changes the
  existing Blizzard XP label to current/maximum XP, percentage, and XP till
  level. The text remains visible while Blizzard shows the XP bar.
- Uses post-hooks on the existing label; leaves bar fill, layout, rested XP,
  tooltips, and CVars intact. Requires the default `MainMenuExpBar`; does not
  claim compatibility with replacement action bars.
- All nine Lua 5.1 suites passed through Lupa, including the new formatting and
  event tests. See `ForeverXP/README.md` for installation and in-game checks.
- No deployment or in-game verification yet. No release version or archive
  assigned. Pally Seal Cooldowns source and release version are unchanged.

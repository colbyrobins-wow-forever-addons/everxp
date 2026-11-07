# Development and release workflow

Features and fixes are developed and tested in game before establishing a new
release version. Git commits track development independently of release numbers.

## Development cycle

1. Make a focused change and add regression coverage for changed behavior.
2. Run the local Lua tests. Record what passed and what still needs the client.
3. When in-game deployment is requested, back up the client's existing
   `EverXP` folder outside the source tree, copy only the `EverXP` folder, and
   verify the copied files. Do not bump the TOC version or build an archive.
4. Record the base Git commit, any uncommitted changes deployed on top of it,
   the backup path, and the scenarios to test. Record observed results and
   untested cases honestly.
5. Fix problems, rerun relevant tests, redeploy, and repeat until the user
   accepts the in-game results.

Run all local suites from the repository root with Lua 5.1. Recent runs used
Lupa's Lua 5.1 runtime from the ignored `.test-deps/` folder because no
standalone `lua` executable is installed.

## Release gate

After in-game acceptance and a request to prepare a release:

1. Choose the next version and update the TOC, `EverXP/CHANGELOG.md`, READMEs,
   and the CurseForge upload kit in `release/` together: a new
   `changelog-<version>.md`, `curseforge-description.md` when features change,
   and the current version, file name, and changelog in `UPLOAD-GUIDE.md`.
2. Run the local suites and check that the release content matches the accepted
   test build, apart from release metadata and documentation.
3. Commit the release changes, tag that commit as `v<version>`, and create
   `dist/EverXP-<version>.zip` with `git archive`, containing only `EverXP/`.
4. Publish only when requested. Record publication separately from preparation.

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

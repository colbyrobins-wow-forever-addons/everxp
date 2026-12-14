# CurseForge upload kit

Current prepared release: **0.7.0**. Follow `../DEVELOPMENT.md` for development,
in-game acceptance, and release preparation. Public upload is a separate step.

## Automated upload

Pushing a `v<version>` tag runs `.github/workflows/ci-release.yml`. After checks
and version/changelog validation, it creates the GitHub Release and packages
`EverXP-v<version>-forever.zip` for Forever / 1.60.1 using
`changelog-<version>.md`. CurseForge upload requires the `CF_API_TOKEN` repository
secret and EverXP's verified `## X-Curse-Project-ID` TOC field; without both it
warns and skips that upload. Both are configured as of 2026-11-29 (project ID
1750530), starting with 0.5.1. See `../DEVELOPMENT.md`.

Tag pushes are publication, so never push a tag during release preparation.
When publishing, push `master` before the tag and again after the publication
record, so every released version is on `master`.
The local ZIP below is for manual upload only if the automated upload fails. Project
fields, description, and logo still need manual updates.

## Project fields

| Field | Value |
| --- | --- |
| Game | World of Warcraft |
| Name | EverXP |
| Suggested slug | everxp |
| Summary | XP details and a kills-to-level estimate on Blizzard's XP bar or a custom solid replacement bar for WoW Forever. |
| Project class | Addons |
| Main category | Quests & Leveling |
| Additional category | HUDs |
| Logo | `../assets/everxp-logo.png`; original 1254 × 1254 PNG |
| Description | Paste `curseforge-description.md` using Markdown mode |
| Comments | Enabled for feedback |
| Experimental | Off for normal distribution |
| License | Choose your preference: All Rights Reserved to retain control, or MIT to allow reuse with attribution. No license has been selected on your behalf. |
| Source / issue URL | Source: https://github.com/colbyrobins-wow-forever-addons/everxp ; Issues: https://github.com/colbyrobins-wow-forever-addons/everxp/issues |
| Dependencies | None |

Check that the proposed name is available and that the suggested categories
exist in the form before submitting.

## File upload fields

- File: `dist/EverXP-0.7.0.zip` in the repository.
- Display name: **EverXP 0.7.0 — Forever**.
- Game version type/flavor: **Forever**.
- Supported game version: **1.60.1** (interface 16001).
- Release type: **Release** for normal availability in the CurseForge app. The game client being a beta does not require a Beta addon file. Choose Beta instead if you deliberately want opt-in beta distribution.
- Changelog: paste `changelog-0.7.0.md`.
- Dependencies / related projects: none required.

If Forever or 1.60.1 is unavailable in your upload form, stop and verify the game/project selection or contact CurseForge support. Do not substitute Retail or Classic Era.

## Submission steps

1. Sign into the CurseForge author dashboard and open the existing EverXP project.
2. If a project has not been created, create it using the project fields above.
3. Update the project description with the current copy, including the kills estimate notes and the reputation bar feature.
4. Preserve the existing project license and settings; for a new project choose the license before submission.
5. Open Files and upload the ZIP with the version/flavor and changelog above.
6. Submit for moderation and watch the project notifications for approval or requested changes.

The ZIP contains one top-level `EverXP` folder with its matching TOC, Lua files, README, and changelog. It excludes tests, development dependencies, old builds, artwork sources, and private settings.

## Optional screenshots

Capture actual in-game screenshots of the bar text with the `~N kills` estimate, the hover tooltip, the replacement bar in a custom color, and the reputation bar styled to match. These are useful for the listing, but are not required for an addon submission. Avoid presenting a mockup as an in-game screenshot.

## Copy-ready upload assistant prompt

```text
Help me open the existing CurseForge World of Warcraft addon project named EverXP and prepare its 0.7.0 update on the existing project. Use the metadata and exact copy in release/UPLOAD-GUIDE.md, release/curseforge-description.md, and release/changelog-0.7.0.md. Upload assets/everxp-logo.png as the project logo if the project has none, and dist/EverXP-0.7.0.zip as the addon file. Select Forever / 1.60.1 only, with Release as the file type. There are no required addon dependencies. Preserve the existing project license. Include the text styling, rested XP text, and reputation bar features and the bundled font license credit. Set the source link to https://github.com/colbyrobins-wow-forever-addons/everxp and the issues link to https://github.com/colbyrobins-wow-forever-addons/everxp/issues. Do not claim compatibility with Retail or Classic Era. Prepare all fields for review and stop before final public submission.
```

## Logo prompt

The prompt used for the current logo is in `../assets/everxp-logo-prompt.txt`.

## Announcement copy

```text
EverXP 0.7.0 for WoW Forever can show your rested XP right in the bar text, as a percentage of your current level: turn on "Show rested XP percentage in XP text" in the settings. EverXP still shows full XP details and a kills-to-level estimate. Open settings with /everxp. Available on CurseForge: [paste your approved project link]
```

## References

- https://support.curseforge.com/support/solutions/articles/9000197241-creating-and-submitting-a-project
- https://support.curseforge.com/support/solutions/articles/9000199552-project-submission-guide-and-tips

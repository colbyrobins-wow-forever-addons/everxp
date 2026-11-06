# EverXP

Adds configurable XP text to Blizzard's existing XP bar in WoW Forever beta
(interface 16001). Works independently of Pally Seal Cooldowns, on any class.

Text: `12,500 / 20,000 XP • 62.5% • 7,500 to level 22`

The bar has one display format, shown always (default) or only on mouseover.
Hovering also opens the detailed tooltip. Previous compact/full preferences
are removed automatically.

The denominator is the total XP required for the level; the final number is
remaining XP. Updates on XP gains, level changes, login, and Blizzard text
refreshes. Gold percentage, soft-white numbers, a thin outline, and subtle
shadow improve readability. Keeps the bar's native fill, rested indicator,
position, and visibility. The expanded tooltip shows current/required XP,
percentage, XP to next level, and exact rested bonus XP.
The tooltip uses Blizzard's default screen anchor rather than floating above the bar.
Disable EverXP and reload to restore Blizzard's text behavior.

## Replacement bar

The default mode keeps Blizzard's XP bar. Enable **Use a solid replacement bar**
under `/everxp` settings for a continuous bar in the same position and size.
A thin gray outline marks the full bar width, including the empty portion.
Click **Choose replacement color** to open the color picker. Changes preview
immediately; Cancel restores the previous color. The chosen RGB color is saved.
A lighter area in the same color previews rested XP. Existing XP text and hover
information also apply to the replacement. Use **Replacement bar height** to
choose 8�32 pixels in one-pixel steps. The height is saved and grows upward from
the bar's bottom edge. The taller default-bar checkbox controls Blizzard's bar.

Switching back restores Blizzard's visuals. Bar mode and height changes defer
until combat ends. The replacement follows Blizzard's XP visibility and layout;
reputation bars retain their original visuals. Disable EverXP and reload to
restore all native visuals. Replacement appearance needs in-game validation.

## Settings menu

Open **Esc > Options > AddOns > EverXP** to change display settings.
Choose **Always show XP text** or **Show XP text only on mouseover**, and toggle
**Use a taller XP bar**. Changes save automatically.
The optional `/everxp` shortcut also opens this menu. On clients without an
options registration API, the shortcut opens a standalone settings window.

The following shortcuts remain available:

- `/everxp always`: show XP text all the time (default).
- `/everxp mouseover`: show XP text only while hovering the bar or rested tick.
- `/everxp tall`: increase the bar and fill to at least 18 pixels.
- `/everxp normal`: restore the original bar height (default).

Choices persist across reloads. Height changes requested during combat apply
after combat ends. The taller layout needs testing with your action-bar and
reputation layout; use `normal` to revert. There are no addon dependencies.

## Installation

### Upgrading from Forever XP

Exit the game before replacing the old `ForeverXP` installation with `EverXP`.
Remove the old addon folder so both copies do not run together.
To preserve settings, back up `WTF/Account/<account>/SavedVariables/ForeverXP.lua`,
copy it to `EverXP.lua` in the same directory, and change the saved table name
from `ForeverXPDB` to `EverXPDB` in the copied file. Keep the backup intact.
Without that migration, EverXP starts with default settings.
The command is now `/everxp`.

### Installing EverXP

Copy this `EverXP` folder into the Forever beta client's `Interface/AddOns`
folder. Enable **EverXP** on the character screen and log in (or reload
if the client already recognizes the addon). It requires Blizzard's default
XP bar; replacement action-bar addons are not supported. Both the newer
status-tracking containers and the older `MainMenuExpBar` are supported.

Run `/everxp status` to refresh attachment and report the number of XP bars found,
their shown state, and current XP. If XPForever is loaded, the command also
reports that conflict: XPForever hides Blizzard's XP bar. Disable XPForever and
reload when using this addon. A shown bar may still be transparent because of
another addon; this addon does not override other addons' bar visibility.

## Development and verification

Release 0.1.1 packages the runtime deployed as Git commit `549cad1`.
The user authorized release preparation after test deployment on 2026-10-17.
Run both `tests/ever_xp_test.lua` and `tests/ever_xp_settings_test.lua`
from the repository root with Lua 5.1.

Local tests cover formatting, invalid/restricted inputs, XP gains, level
rollover, default text overwrites, hover hiding, bar visibility, late loading,
attachment deferred during combat, tooltips, persistent full details during hover,
and deferred/restored heights. Actual Forever beta behavior and visual
fit still require in-game testing.

In-game checklist: gain XP from kills and quests, level up, hover/leave the bar,
toggle XP text settings, track reputation, enter combat, and reload. Check that
the label stays legible and that the tooltip/rested fill still work. At maximum
level or with XP disabled, Blizzard may hide the bar; this addon does not force
it visible. Record the Git commit, client build, results, and acceptance before
requesting a version or release.

API reference inspected: Blizzard's mirrored
[beta XP bar definition](https://github.com/Gethe/wow-ui-source/blob/classic_beta/Interface/AddOns/Blizzard_ActionBar/Classic/MainMenuBar.xml).

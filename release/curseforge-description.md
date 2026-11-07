# EverXP

See exactly where you stand on your way to the next level: current XP, percent complete, XP remaining, and roughly how many kills it will take. Keep Blizzard's default XP bar or switch to a clean solid bar in your own color and height. Built for **WoW Forever beta**, works on any class, and needs no other addons.

## Features

- **Full XP readout:** `12,500 / 20,000 XP • 62.5% • 7,500 to level 22 • ~38 kills`
- **Kills to next level:** an estimate based on the XP from your most recent kill, updated with every kill. Quest and exploration XP don't affect it.
- **Default or replacement bar:** keep Blizzard's bar, or use a continuous solid bar with no segment lines.
- **Your color:** pick the replacement color with a color picker, including live preview and Cancel.
- **Adjustable height:** 8 to 32 pixels, with a thin border so the full bar stays visible even at low XP.
- **Rested XP preview:** rested XP shows as a lighter area in your chosen color.
- **Detailed tooltip:** hover for current XP, level progress, XP remaining, kills to level, and rested bonus.
- **Text on mouseover:** keep the XP text always visible, or show it only when you hover.
- **Combat-safe:** bar mode and height changes made in combat apply when combat ends.
- **Saved preferences:** settings persist between sessions.

## Settings

Open **Esc > Options > AddOns > EverXP**, or type `/everxp`.

| Command | Effect |
| --- | --- |
| `/everxp` | Open settings |
| `/everxp always` | Always show XP text |
| `/everxp mouseover` | Show XP text only on hover |
| `/everxp tall` / `/everxp normal` | Taller or normal default bar |
| `/everxp status` | Report XP bar status |

## Kills estimate notes

The estimate appears after your first kill each session. Kill XP includes any rested bonus, so the estimate rises once rested XP runs out.

## Compatibility

- WoW Forever beta (interface 16001).
- Both modes follow Blizzard's XP bar position and visibility, so reputation tracking keeps working. At maximum level, or when Blizzard hides the XP bar, EverXP stays hidden too.
- **Disable XPForever** when using EverXP, because it can hide Blizzard's XP bar.
- Addons that replace the action bars are not supported.

## Upgrading from Forever XP

Remove the old `ForeverXP` folder before installing EverXP so both copies don't run together. To keep your old settings, follow the migration steps in the README included in the download.

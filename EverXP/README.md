# EverXP

EverXP adds clear XP details and a customizable experience bar to WoW Forever
(interface 16001). Keep Blizzard's default XP bar or choose a solid replacement
with your own color and height. Works on any class with no addon dependencies.

## Features

- Show current/required XP, percentage complete, and XP to the next level.
- Optionally show rested XP in the bar text as a percentage of the level.
- Keep XP text always visible or show it only on mouseover.
- Choose Blizzard's default bar or a continuous replacement without segment lines.
- Pick the replacement color using the color picker, with live preview and Cancel.
- See the replacement's full extent with a thin gray border, even at low XP.
- Adjust replacement height from 8 to 32 pixels in one-pixel steps.
- Preview rested XP as a lighter area in your selected color.
- Hover for current XP, level progress, remaining XP, and rested bonus details.
- After a kill, see an estimate of kills to the next level based on that kill's XP.
- Customize the XP text font, size, outline, and color on either bar.
- Optionally give the reputation bar the same look and detailed text (progress,
  percentage, and reputation to the next standing), with its replacement in
  standing colors, the XP bar color, or a custom color.
- Save preferences automatically between sessions.

## Settings and commands

Open **Esc > Options > AddOns > EverXP**, or type `/everxp`.
**XP text visibility** offers **Always show** or **On mouseover**.
Blizzard's default bar is selected initially. Under **Bar style**, select
**Replacement** to enable the replacement, then use **Choose replacement color** and
**Replacement bar height** to customize it. The height grows upward from the
bar's bottom edge. **Use a taller default XP bar** controls Blizzard's bar.

**Show rested XP percentage in XP text** (off by default) adds your rested XP to
the bar text when you have any. The rested preview and tooltip are unaffected.

Under **XP text appearance**, pick a **Font** and **Outline** from their
dropdown menus, and drag **Text size**. The font list includes six bundled
fonts, any extra fonts your game client has, and fonts registered through
LibSharedMedia (for example by SharedMedia or ElvUI) when those are installed. Check **Custom
text color**, then use **Choose text color** to show the text in one color
instead of the built-in highlight colors. These apply to both bar modes.
Each appearance section has a **Reset to default** button. Resetting the bar
restores its color and heights but keeps your default/replacement choice.

Check **Apply these settings to the reputation bar too** to give the reputation
bar the same text visibility, taller bar, replacement bar (color and height),
and text font, size, outline, and color. Its text becomes
`Faction 1,500 / 6,000 • 25.0% • 4,500 to Friendly`, in the same colors as the
XP text; at Exalted it shows `Faction • Exalted`.
It is off by default; turning it off restores Blizzard's reputation bar and
text.
Its replacement bar color follows **Reputation replacement color**: **Standing
color** (the default, Blizzard's colors from hostile to exalted), **Same as XP
bar**, or **Custom color** chosen with **Choose rep color**.

Bundled fonts in `EverXP/Fonts` are licensed under the SIL Open Font License
1.1; each font's license is included beside it.

Both modes support always-visible or mouseover-only text and the detailed
hover tooltip. Switching back to the default mode restores Blizzard's visuals.
Bar mode and height changes requested during combat apply after combat ends.

- `/everxp` or `/everxp settings`: open settings.
- `/everxp always`: keep XP text visible.
- `/everxp mouseover`: show XP text on hover.
- `/everxp tall`: use a taller default bar (at least 18 pixels), frame included.
- `/everxp normal`: restore the original default-bar height.
- `/everxp status`: report attached XP bars and current XP.

Until a replacement height is explicitly selected, it follows the previous
normal/tall preference (13 or 18 pixels). Once selected, its height is independent.

## Installation and compatibility

Extract the `EverXP` folder into your WoW Forever client's `Interface/AddOns`
folder. Enable **EverXP** on the character screen. When upgrading an existing
installation, replace its files and reload the UI.

Both display modes rely on Blizzard's XP bar for position and visibility.
The replacement follows its width and preserves reputation-bar behavior.
At maximum level or with XP disabled, Blizzard may hide the XP bar; EverXP does
not force it visible. Modern status-tracking containers and the older
`MainMenuExpBar` are supported. Replacement action-bar addons are not supported.
Disable XPForever when using EverXP because it can hide Blizzard's XP bar.
Disable EverXP and reload to restore the native display.

### Migrating from Forever XP

Exit the game before replacing the old `ForeverXP` installation with `EverXP`.
Remove the old addon folder so both copies do not run together. To preserve
settings, back up `WTF/Account/<account>/SavedVariables/ForeverXP.lua`, copy it
to `EverXP.lua` in that directory, and rename the saved table from `ForeverXPDB`
to `EverXPDB` in the copy. Keep the backup. Without migration, defaults apply.

## Development and verification

Release 0.7.2 (reputation bar color at a new standing) was tested and accepted
in game on 2027-01-01 by simulating the stuck color, including in combat; a real
standing change was not reported.
Release 0.7.1 (centered bar text and a frame that fits the taller bar) was
tested and accepted in game on 2026-12-25; fonts, reputation tracking, and
height changes in combat were not individually reported. The rested XP text
added in 0.7.0 was released without a reported in-game test.

Run all five `tests/*_test.lua` files from the repository root with Lua 5.1.
Coverage includes XP formatting and updates, invalid inputs, settings, tooltips,
mode switching, native visual restoration, color preview/cancel, height bounds,
combat deferral, text fonts, outlines, sizes, colors, font availability,
SharedMedia fonts, dropdown menus, resets, and optional reputation-bar styling. See `DEVELOPMENT.md` in the source repository for history.

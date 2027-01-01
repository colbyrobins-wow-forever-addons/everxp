# Changelog

## 0.7.2 - 2027-01-01

- Fixed Blizzard's reputation bar keeping its old color after you reach a new
  standing, such as staying yellow at Friendly until you relogged.

## 0.7.1 - 2026-12-25

- Fixed Blizzard's bar text sitting slightly too high. It is now vertically
  centered in the bar.
- **Use a taller default XP bar** now stretches the bar's frame, segment
  dividers, and rested marker along with the fill. Action bars stacked above it
  move up to make room the next time the game updates its layout.

## 0.7.0 - 2026-12-13

- Check **Show rested XP percentage in XP text** to add rested XP to the bar text
  as a percentage of the current level, such as `20.0% rested`. Off by default,
  and hidden when you have no rested XP.

## 0.6.0 - 2026-11-30

- With **Apply these settings to the reputation bar too** on, the reputation
  bar shows detailed text like the XP bar:
  `Faction 1,500 / 6,000 • 25.0% • 4,500 to Friendly`, in the same colors (or
  your custom text color). At Exalted it shows `Faction • Exalted`. Turning
  the option off restores Blizzard's reputation text.
- Clearer settings: **XP text visibility** (**Always show** or **On mouseover**)
  and **Bar style** (**Blizzard default** or **Replacement**) are each one row,
  so it is obvious they are a single choice. The rest of the settings moved up
  to fit.

## 0.5.1 - 2026-11-29

- First release uploaded to CurseForge automatically. No gameplay or settings
  changes since 0.5.0.

## 0.5.0 - 2026-11-29

- Optionally apply the same customization to the reputation bar: check
  **Apply these settings to the reputation bar too** to use the XP text
  visibility, taller bar, replacement bar color and height, and text font,
  size, outline, and color there as well. Off by default.
- Choose the reputation replacement color: **Standing color** (Blizzard's
  hostile-to-exalted colors, the default), **Same as XP bar**, or **Custom color**
  with **Choose rep color**. **Reset to default** for bar appearance resets it too.
- Settings now scroll, in both the options panel and the `/everxp` window, so
  every option stays reachable on smaller screens.

## 0.4.0 - 2026-11-11

- Customize the XP text in settings: font, size (8 to 24 pt), outline
  (none, thin, or thick), and an optional single custom text color.
  Applies to both Blizzard's default bar and the replacement bar.
- Choose from more fonts: six bundled fonts (Bebas Neue, Fjalla One, Russo One,
  Bangers, MedievalSharp, Press Start 2P), extra game-client fonts when your
  client has them, and fonts from SharedMedia-style addons when installed.
- **Reset to default** buttons for bar appearance and XP text appearance.

## 0.3.0 - 2026-11-06

- Show estimated kills to the next level, based on the most recent kill's XP,
  on the bar text and in the hover tooltip.

## 0.2.0 - 2026-11-05

Changes since 0.1.1:

- Choose between Blizzard's default XP bar and a solid replacement in settings.
- Customize the replacement color with a color picker, live preview, and Cancel.
- See the full replacement bar extent with a thin gray border.
- Set replacement height from 8 to 32 pixels; the setting persists across reloads.
- See rested XP as a lighter preview in the selected color.
- Keep existing XP text visibility options and detailed hover information in both modes.
- Restore native visuals when returning to the default bar or displaying reputation.
- Defer bar mode and height changes until combat ends.
- Update the addon description and installation/settings documentation.

## 0.1.1 - 2026-10-17

- Change display settings from Esc > Options > AddOns > EverXP.
- Choose XP text visibility and bar height directly from the menu; changes
  save automatically.
- The optional `/everxp` shortcut now opens the registered settings menu.
- Support modern and legacy options menus, with a standalone window fallback.

## 0.1.0 - 2026-10-17

- Initial EverXP release for WoW Forever beta (interface 16001).
- Display current/required XP, progress percentage, and XP to the next level
  on Blizzard's existing XP bar.
- Choose always-visible or mouseover-only text and an optional taller bar.
- View XP and rested bonus details in the tooltip.
- Open saved display settings with `/everxp`; inspect attachment with
  `/everxp status`.
- Renamed from Forever XP. See README.md for saved-settings migration.

# 0.4.0

- New **XP text appearance** settings for the text on the XP bar, on both
  Blizzard's default bar and the replacement bar:
  - **Font** dropdown with six bundled fonts (Bebas Neue, Fjalla One, Russo One,
    Bangers, MedievalSharp, Press Start 2P), the game's own fonts, and any
    fonts from SharedMedia-style addons you have installed.
  - **Outline** dropdown: none, thin, or thick.
  - **Text size** slider from 8 to 24 pt.
  - **Custom text color** with a color picker, live preview, and Cancel.
- **Reset to default** buttons for bar appearance and XP text appearance.
  Resetting the bar keeps your default/replacement bar choice.

Defaults match the previous look, so nothing changes until you pick something.
Bundled fonts are licensed under the SIL Open Font License 1.1; their license
files are included in `EverXP/Fonts`.

Targets Forever beta 1.60.1, interface 16001. Four Lua test suites pass locally.

# Ametrine

A smoked-glass theme for Obsidian. On macOS your desktop shows through the whole window, scrolling stays smooth, and the glass takes any tint you pick.

![Ametrine on macOS: a note beside a Canvas board, with the desktop showing through](screenshot.png)

## Features

- **macOS Liquid Glass translucency.** Sidebars, tabs, headers and notes share one translucent surface. Turn on **Translucent window** under Settings -> Appearance.
- **Smooth while translucent.** No blur filter runs on the translucent window, so text never ghosts and scrolling never lags.
- **Eight glass atmospheres.** Ametrine Violet (Custom), Crystal Clear, Smoked Obsidian, Midnight Sapphire, Emerald Dusk, Espresso Amber, Rose Quartz, and Glacier Frost, with independent opacity and darkness sliders plus live preview inside Settings.
- **Colour-blind safe.** Okabe-Ito accents on callouts, tags, tasks, graph and Canvas, and every state also carries a shape or an underline.
- **Dark and light.** Smoked violet glass in dark mode, pearl glass in light mode.
- **Alternate checkboxes.** `[/]` `[-]` `[>]` `[<]` `[?]` `[!]` `[*]` `[i]`, each with its own icon.
- **Helper classes.** `wide`, `max`, `table-max`, and `cards`, which turns a Dataview table into tiles. Same names as Minimal, so notes keep working if you switch.
- **Everything styled.** Bases, Canvas, Graph view, Properties, Settings, search, command palette and mobile. Follows reduced motion, reduced transparency and increased contrast.

## Preview

### Dark glass

![Math, a table, callouts and alternate checkboxes in dark glass](docs/preview/01-dark-glass.png)

### Light glass

![Light mode with a note beside a Bases card view](docs/preview/02-light-glass.png)

### Presets and Style Settings

![Style Settings panel alongside Emerald Dusk, Crimson Ember, and Glacier Frost light across four glass transparency levels](docs/preview/03-tints-style-settings.png)

### Graph and cards

![Graph view with colour groups beside a Dataview table shown as cards](docs/preview/04-canvas-graph-cards.png)

### Command palette

![Command palette in Ametrine](docs/06-palette-dark.png)

## Install

1. Open **Settings -> Appearance -> Themes -> Manage**, search for **Ametrine**, and click **Install and use**.
2. On macOS, turn on **Translucent window** in the same Appearance tab.

Manual install: download `manifest.json` and `theme.css` from the [latest release](https://github.com/abhaymettu/obsidian-ametrine/releases/latest) into `<vault>/.obsidian/themes/Ametrine/`.

## Customize

Install the [Style Settings](https://github.com/mgmeyers/obsidian-style-settings) plugin to adjust Ametrine inside Obsidian:

| Setting | Options |
|---|---|
| Glass preset | Ametrine Violet (Custom), Crystal Clear, Smoked Obsidian, Midnight Sapphire, Emerald Dusk, Espresso Amber, Rose Quartz, Glacier Frost |
| Glass opacity | 0 (crystal clear) to 0.8 (heavy frost), default 0.35 |
| Glass darkness | 0 (luminous crystal) to 1 (dark smoked glass), default 0.45 |
| Custom tint | Any colour (used with Ametrine Violet, driving surfaces, hovers, tags and selection) |
| Accent | Ice blue (default), Soft lilac, Warm amber, or your Obsidian accent colour |
| Text font | Sans, Serif, Editorial (serif headings) |
| Line width | 560 to 1000 px (default 740 px) |
| Line height | 1.4 to 1.9 |

Add a helper class to a note through the `cssclasses` property:

```yaml
---
cssclasses:
  - cards
---
```

## License

MIT.

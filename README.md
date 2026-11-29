# Ametrine

A glass theme for Obsidian. The desktop shows through one pane of smoked violet glass; the tint follows any colour.

![Ametrine over a dark desktop, translucency on](docs/08-glass-dark.png)

Ametrine has one mode: glass. Enable it under Settings, Appearance, Translucency (macOS). Linux and Windows have no window translucency, so there the same tokens render as one deep violet plane.

## Mechanism

- **Window.** `.app-container` is the only fill. Sidebars, tab bar, view header, note, Properties, graph, Bases and status bar are transparent above it.
- **Glass curve.** Fill lightness falls from 8% to 5.6% and alpha rises from 0.55 to 0.91 across the opacity slider. Over the flat grey (36, 36, 36) that macOS vibrancy shows behind the window, the fill composites to (24, 22, 33) at 0, (20, 17, 29) at the 0.35 default and (13, 10, 23) at 0.8. The window stays dark glass at every setting and never turns opaque.
- **Light.** One violet radial glow at the top-left corner, `hsl(hue 70% 38% / 0.12)`, and a 1px top rim near `rgb(215 200 255 / 0.08)`.
- **No blur while translucent.** On macOS, one `backdrop-filter` in a transparent Electron window stops Chromium clearing redrawn areas, so stale pixels accumulate: ghosted text, pointer trails, a closed graph behind a note. Measured residual after removing a white block: 158.8 grey levels with the filter, 5.6 without. Menus, the command palette and modals use fills of alpha 0.94 and 0.97 instead.
- **Tint.** Every surface, hover, hairline, tag and selection is built from `--am-hue` and `--am-k`. A grey tint gives neutral glass with no violet left.

## Reading

- Body text in the system sans (SF Pro, Inter, Segoe), 740px line, 1.62 line height. Monospace only for code and property names.
- Dark text at 95%, 81% and 66% lightness, with a `0 1px 2px` black 0.22 text-shadow over the translucent workspace.
- Links in ice blue with an underline, so they do not depend on colour. Callouts, tags, tasks and code use Okabe-Ito colours, each paired with an icon or shape.
- Properties, Bases, the command palette, the graph view and the phone layout are each styled.
- A light pearl glass is included.

## Screens

| | |
|---|---|
| ![Graph view, translucent](docs/02-graph-dark.png) | ![Bases table, translucent](docs/05-bases-dark.png) |
| ![Command palette, translucent](docs/06-palette-dark.png) | ![Apex and Ametrine, same note](docs/04-before-vs-after.png) |

The last still compares the same note in [Apex](https://github.com/clearlysid/apex), the theme Ametrine derives from: Apex sets body text in monospace and links in muted violet on violet.

## Install

Settings, Appearance, Themes, Manage, search for Ametrine. Then turn on Translucency in the same Appearance tab.

By hand: download `manifest.json` and `theme.css` from the [latest release](https://github.com/abhaymettu/obsidian-ametrine/releases/latest) into `<vault>/.obsidian/themes/Ametrine/`.

From a clone, the script validates both files first:

```sh
./install.sh --vault ~/path/to/vault --activate
```

`--check` reports each vault's state and changes nothing. Several vaults, including over ssh, go one per line in `~/.config/ametrine/targets` (`/local/path` or `host:path`).

## Style Settings

With the [Style Settings](https://github.com/mgmeyers/obsidian-style-settings) plugin:

| Setting | Options |
|---|---|
| Glass preset | Ametrine Violet (default, follows the tint), Clear Glass, Midnight Blue, Obsidian Smoke, Amethyst, Emerald Dusk |
| Glass tint | Any colour. Hovers, tags and selection follow it |
| Glass opacity | 0 (clearest) to 0.8 (darkest), 0.35 default |
| Accent | Ice blue (default), Soft lilac, Warm amber, the Obsidian accent colour |
| Glass blur | 0 to 48px, for menus and popups on systems without window translucency |
| Text font | Sans, Serif, Editorial (serif headings) |
| Line width | 560 to 1000px, 740 default |
| Line height | 1.4 to 1.9 |

The theme follows the system settings for reduced motion, reduced transparency and increased contrast.

## License

MIT

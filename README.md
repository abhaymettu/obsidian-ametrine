# Ametrine

A dark glass theme for Obsidian. Violet by default, or any tint you pick.

![Before and after](docs/04-before-vs-after.png)

It started from [Apex](https://github.com/clearlysid/apex), which I used for a long time. I liked how Apex looked: deep plum glass, the desktop glowing through the window. But it sets the whole note in a monospace font, puts muted purple links on purple, and was made before Bases and the newer Properties panel existed. It also leans entirely on macOS window translucency, so on Linux or Windows it renders flat grey.

Ametrine keeps the atmosphere and fixes the reading.

## What changed from Apex

- **Text.** Notes use the system sans (SF Pro on a Mac, Inter or Segoe elsewhere) with tighter headings and a 740 pixel line. Monospace is for code and property names only.
- **Contrast.** Links are a light ice blue with an underline, so they read without relying on colour. Callouts, tags, tasks and code use a palette built on Okabe-Ito colours, each one with its icon or shape.
- **One plane.** Sidebars, tab bar, headers, Properties and the note all sit on the same surface, with no boxes or panels of a different shade. A single hairline marks where the sidebars end.
- **Real see-through glass.** Turn on translucency in Obsidian's Appearance settings (macOS) and your desktop shows through the whole window under one pane of dark smoked violet glass with a thin light rim along the top. Drag the opacity from the clearest setting, which still reads as dark glass, to solid obsidian violet. While the window is translucent the theme uses no blur filters at all, because on macOS a single blurred element in a see-through window makes old pixels pile up on screen (ghosted text, trails, a closed graph still showing behind your note). Without translucency (Linux, Windows, or Solid surfaces), the window is one flat deep violet.
- **Newer Obsidian.** Properties, Bases, the command palette, the graph view and the phone layout are each styled.
- **Light mode.** A cool pearl version is included. The dark mode gets the attention.

## Screens

| | |
|---|---|
| ![Translucent](docs/08-glass-dark.png) | ![Note without translucency](docs/01-note-dark.png) |
| ![Graph view](docs/02-graph-dark.png) | ![Bases table](docs/05-bases-dark.png) |
| ![Command palette](docs/06-palette-dark.png) | |

## Install

In Obsidian, open Settings, Appearance, Themes, select Manage and search for Ametrine.

By hand: download `manifest.json` and `theme.css` from the [latest release](https://github.com/abhaymettu/obsidian-ametrine/releases/latest) into `<your vault>/.obsidian/themes/Ametrine/`, then pick it under Settings, Appearance, Themes.

From a clone, the script validates both files first:

```sh
./install.sh --vault ~/path/to/vault --activate
```

`--check` reports what each vault has without changing anything. To install into several vaults at once, including over ssh, list them one per line in `~/.config/ametrine/targets` (`/local/path` or `host:path`).

## Style Settings

With the [Style Settings](https://github.com/mgmeyers/obsidian-style-settings) plugin, these appear under Ametrine:

| Setting | Options |
|---|---|
| Glass preset | Ametrine Violet (default, follows your tint), Clear Glass, Midnight Blue, Obsidian Smoke, Amethyst, Emerald Dusk |
| Glass tint | Any colour. Hovers, tags and selection follow it. A grey gives neutral glass |
| Glass opacity | From the clearest dark glass (0) to solid (1), 0.35 default. Needs translucency on |
| Accent | Ice blue (default), Soft lilac, Warm amber, your Obsidian accent colour |
| Solid surfaces | Turns off blur and transparency |
| Glass blur | 0 to 48 px, for menus and popups when translucency is off |
| Text font | Sans, Serif, Editorial (serif headings) |
| Line width | 560 to 1000 px (740 default) |
| Line height | 1.4 to 1.9 |

The theme also follows the system settings for reduced motion, reduced transparency and increased contrast.

## License

MIT

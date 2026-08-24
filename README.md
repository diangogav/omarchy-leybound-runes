# Leybound Runes

The official companion workspace widget for the [Leybound Omarchy theme](https://github.com/diangogav/omarchy-leybound-theme). It works with any Omarchy theme and keeps workspace numbers readable while adding a restrained runic identity.

![Leybound Runes preview](preview.png)

## Install

Leybound Runes requires Omarchy Quattro and replaces the first-party workspace widget while enabled.

```bash
omarchy plugin add https://github.com/diangogav/omarchy-leybound-runes.git --enable
```

Plugins run as unsandboxed code inside the long-lived `omarchy-shell` process. Review [`Workspaces.qml`](Workspaces.qml) before enabling this or any third-party plugin.

## Features

- Numbered runes preserve fast workspace recognition.
- Focused workspaces use a filled gradient and subtle outer glow.
- Occupied workspaces use a brighter outline, energy mark, and a thin leyline between active neighbors.
- Urgent workspaces add a gold marker, explicit `!` badge, and organic pulse.
- Hover reveals state and window count; click focuses the workspace.
- Shape, weight, and markers communicate state in addition to color.

Leybound Runes has no external runtime dependencies.

## Theme behavior

With Leybound installed, the widget consumes its optional `leybound-signature` shell tokens:

```toml
[leybound-signature]
energy-start = "#bd24df"
energy-end   = "#2d6ade"
warning      = "#e5bc59"
```

Without those tokens, it falls back to the active theme's accent, popup-border, and urgent colors. The Leybound theme is optional.

## Manage

```bash
# Pull and validate the latest release
omarchy plugin update io.github.diangogav.leybound-runes

# Temporarily restore the first-party workspace widget
omarchy plugin disable io.github.diangogav.leybound-runes

# Enable Leybound Runes again in the left section
omarchy plugin enable io.github.diangogav.leybound-runes --section left

# Remove it and restore the first-party workspace widget
omarchy plugin remove io.github.diangogav.leybound-runes
```

## License

[MIT](LICENSE) © Diango

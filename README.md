# end4-hypr-SW

My Hyprland config — the window-manager half of my rice, built on
[dots-hyprland](https://github.com/end-4/dots-hyprland) (Lua config, v0.57 native)
paired with my [Quickshell fork](https://github.com/SteveWufeng/end4-SW) (`end4-pC`).

## Showcases

| Desktop | Overview | Clipboard history | Emoji picker |
|---|---|---|---|
| ![desktop](showcase/images/desktop.png) | ![overview](showcase/images/overview.png) | ![clipboard](showcase/images/overview-clipboard.png) | ![emoji](showcase/images/overview-emoji.png) |

Regenerate with `showcase/capture.sh` (requires `grim`, `ydotool`).

## Layout

```
hyprland.lua        entry point, requires everything below
hyprland/           upstream-ish layer (overwritten by rice updates)
  keybinds.lua      general.lua (incl. 0.57 native Lua config)
  rules.lua env.lua exec.lua colors.lua services/ scripts/
custom/             my overrides — never overwritten
  keybinds.lua      incl. the tap-Super interrupt fix (see below)
monitors.conf workspaces.conf
```

## Notable fixes

- **tap-Super chord interrupt** — upstream relies on
  `binditn = SUPER, catchall, global, quickshell:searchToggleReleaseInterrupt`,
  which Hyprland 0.57's Lua API rejects (catchall is submap-only). Re-implemented
  with an `input.keyboard.key` handler in `custom/keybinds.lua` so the overview
  opens on a Super *tap* but never on chords like `Super+W`.

## Credits

- [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland)
- [pctrade/end4-pC](https://github.com/pctrade/end4-pC) Quickshell shell

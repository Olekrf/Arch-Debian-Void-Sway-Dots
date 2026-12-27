# Arch / Debian / Void — Sway Dotfiles

Minimal, keyboard-driven **Sway (Wayland)** setup with automated cross-distro installation for **Void Linux**, **Arch Linux**, and **Debian**, powered by dynamic theming via [riceswitcher](https://github.com/0lekrf/riceswitcher).

Configs are copied via `cp -a` instead of symlinked, so experimenting with themes and settings on a live system never dirties the Git repository. Use `./setup.sh --sync` whenever you want to pull changes back into the repo.

---

## Screenshots

### Desktop & Waybar
![Desktop](assets/desktop.png)

### Terminal (`foot` + `fastfetch`)
![Fastfetch](assets/fetch.png)

### Theme & Wallpaper Switcher (`riceswitcher`)
![Riceswitcher](assets/riceswitcher.png)

---

## Stack

| Component | Software |
| :--- | :--- |
| **Window Manager** | Sway + `autotiling` |
| **Status Bar** | Waybar |
| **Terminal** | Foot |
| **App Launcher** | Fuzzel |
| **File Manager** | PCManFM |
| **Wallpaper & Themes** | `riceswitcher` + `swaybg` |
| **Audio** | PipeWire + WirePlumber |
| **Display Manager** | `greetd` + `tuigreet` (Void) / `sddm` (Arch, Debian) |
| **GTK / Cursor** | Dark Adwaita + dynamic CSS (`gtk-3.0`, `gtk-4.0`) |

---

## Installation

Clone the repository and run the setup script:

```bash
git clone [https://github.com/0lekrf/Arch-Debian-Void-Sway-Dots.git](https://github.com/0lekrf/Arch-Debian-Void-Sway-Dots.git) ~/dots
cd ~/dots
chmod +x setup.sh
./setup.sh
```
## Keymaps

### Sway

> `$mod` = `Super` (Windows key). All letter keybinds use `--to-code`, so they work regardless of the active keyboard layout (EN/UA).

#### Applications & Menus
| Keybind | Action |
| :--- | :--- |
| `$mod + t` | Open terminal (`foot`) |
| `$mod + a` | Open app launcher (`fuzzel`) |
| `$mod + b` | Open browser (`firefox`) |
| `$mod + e` / `$mod + Shift + f` | Open file manager (`pcmanfm`) |
| `$mod + r` / `$mod + y` | Open theme & wallpaper switcher (`riceswitcher`) |
| `$mod + i` | Open Wi-Fi TUI (`impala`) |
| `$mod + x` | Power menu (`logout` / `reboot` / `poweroff`) |
| `$mod + p` | Power profile menu (`performance` / `balanced` / `power-saver`) |
| `$mod + Shift + n` | Restore last notification (`makoctl`) |

#### Windows & Layout
| Keybind | Action |
| :--- | :--- |
| `$mod + q` | Kill focused window |
| `$mod + h / j / k / l` (or Arrows) | Move focus |
| `$mod + Shift + h / j / k / l` (or Arrows) | Move focused window |
| `$mod + f` | Toggle fullscreen |
| `$mod + w` | Toggle tabbed / horizontal split layout |
| `$mod + Shift + w` | Toggle pseudo-maximize (floating 100% centered) |
| `$mod + [` / `$mod + ]` | Split horizontal / vertical |
| `$mod + Shift + t` | Toggle floating mode |
| `$mod + Shift + v` | Switch focus between tiling and floating |
| `$mod + =` / `$mod + -` | Resize width (`+10%` / `-10%`) |
| `$mod + Shift + =` / `$mod + Shift + -` | Resize height (`+10%` / `-10%`) |

#### Workspaces
| Keybind | Action |
| :--- | :--- |
| `$mod + 1..9` | Switch to workspace `1..9` |
| `$mod + Shift + 1..9` | Move window to workspace `1..9` |
| `$mod + u` | Next workspace |
| `$mod + Tab` | Toggle between current and previous workspace |
| `$mod + Ctrl + u` / `$mod + Ctrl + i` | Move window to next / previous workspace |

#### System, Screenshots & Hardware
| Keybind | Action |
| :--- | :--- |
| `$mod + s` | Screenshot selected area to clipboard (`slurp` + `grim`) |
| `$mod + Shift + s` | Screenshot full screen to clipboard (`grim`) |
| `$mod + Space` | Switch keyboard layout |
| `$mod + Shift + p` | Toggle display power |
| `$mod + Shift + c` | Reload Sway config |
| `$mod + Shift + e` | Exit Sway |
| `XF86AudioRaiseVolume` / `LowerVolume` | Volume `±3%` (`pamixer`) |
| `XF86AudioMute` / `XF86AudioMicMute` | Toggle audio / mic mute |
| `XF86MonBrightnessUp` / `Down` | Brightness `±5%` (`brightnessctl`) |

### `riceswitcher` TUI

| Key | Action |
| :--- | :--- |
| `Tab` / `h` / `l` | Switch between Themes and Wallpapers tabs |
| `j` / `k` | Move selection down / up |
| `Enter` | Apply selected theme or wallpaper |
| `d` | Apply wallpaper + dynamic dark theme |
| `D` | Apply wallpaper + dynamic light theme |
| `a` | Auto-match closest static theme |
| `q` | Quit |

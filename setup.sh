#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIRS=(sway waybar foot fuzzel gtk-3.0 gtk-4.0)
HOME_FILES=(.bashrc)
WALLPAPERS_DIR="$HOME/Pictures/wallpapers"
RICE_THEMES_DIR="$HOME/.config/rice/themes"
RICE_STATE_FILE="$HOME/.config/rice/state.json"
DEFAULT_THEME="gothic-mono"
DEFAULT_WALLPAPER="dan-otis-OYFHT4X5isg-unsplash.jpg"

run_sudo() {
  if [ "$(id -u)" -ne 0 ]; then
    sudo "$@"
  else
    "$@"
  fi
}
detect_os() {
  if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    case "${ID:-}" in
    void | arch | debian)
      echo "$ID"; return
      ;;
    esac
    case "${ID_LIKE:-}" in
    *debian* | *ubuntu*)
      echo "debian"; return
      ;;
    *arch*)
      echo "arch"; return
      ;;
    esac
  fi
  echo "unknown"
}

install_deps() {
  local os
  os="$(detect_os)"

  local common_pkgs=(
    git
    curl
    sway
    foot
    fuzzel
    pcmanfm
    pipewire
    wireplumber
    adwaita-icon-theme
    xdg-desktop-portal-gtk
    ca-certificates
    swaybg
    grim
    slurp
    wl-clipboard
    pamixer
    brightnessctl
  )

  case "$os" in
  void)
    local void_pkgs=(mako Waybar firefox autotiling base-devel dbus seatd greetd tuigreet)
    run_sudo xbps-install -Suy "${common_pkgs[@]}" "${void_pkgs[@]}"
    ;;
  arch)
    local arch_pkgs=(waybar mako firefox autotiling base-devel pipewire-pulse sddm)
    run_sudo pacman -Syu --needed --noconfirm "${common_pkgs[@]}" "${arch_pkgs[@]}"
    ;;
  debian)
    local debian_pkgs=(waybar build-essential pipx mako-notifier firefox-esr pipewire-pulse sddm)
    run_sudo apt-get update
    run_sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y "${common_pkgs[@]}" "${debian_pkgs[@]}"
    if ! command -v autotiling >/dev/null 2>&1; then
      pipx install autotiling
      pipx ensurepath
    fi
    ;;
  *)
    echo "Unsupported OS: $os" >&2
    exit 1
    ;;
  esac
}
enable_services() {
  local os
  os="$(detect_os)"
  case "$os" in
  void)
    if [ -d /var/service ]; then
      local svc
      for svc in dbus seatd greetd; do
        if [ -d "/etc/sv/$svc" ] && [ ! -e "/var/service/$svc" ]; then
          run_sudo ln -s "/etc/sv/$svc" "/var/service/$svc"
        fi
      done
    fi
    if [ "$(id -u)" -ne 0 ] && getent group _seatd >/dev/null 2>&1; then
      run_sudo usermod -aG _seatd "$USER"
    fi
    ;;
  arch | debian)
    if systemctl cat sddm.service >/dev/null 2>&1; then
      run_sudo systemctl enable sddm
    fi

    if [ "$(id -u)" -ne 0 ] && [ -n "${XDG_RUNTIME_DIR:-}" ]; then
      systemctl --user enable --now pipewire pipewire-pulse wireplumber 2>/dev/null || true
    fi
    ;;
  esac
}

install_riceswitcher() {
  echo "==> installing riceswitcher"
  local arch
  case "$(uname -m)" in
  x86_64) arch="amd64" ;;
  aarch64 | arm64) arch="arm64" ;;
  *)
    echo "Unsupported architecture: $(uname -m)" >&2
    exit 1
    ;;
  esac

  local base_url="https://github.com/Olekrf/riceswitcher/releases/latest/download"
  local bin_path="$HOME/.local/bin/riceswitcher"

  mkdir -p "$HOME/.local/bin"
  if ! curl -fsSL "${base_url}/riceswitcher-linux-${arch}" -o "$bin_path"; then
    curl -fsSL "${base_url}/rice-linux-${arch}" -o "$bin_path"
  fi
  chmod +x "$bin_path"
}

init_riceswitcher_state() {
  mkdir -p "$HOME/.config/rice"

  if [ -f "$RICE_STATE_FILE" ]; then
    return 0
  fi

  local wp_path=""
  if [ -f "$WALLPAPERS_DIR/$DEFAULT_WALLPAPER" ]; then
    wp_path="$WALLPAPERS_DIR/$DEFAULT_WALLPAPER"
  else
    wp_path="$(find "$WALLPAPERS_DIR" -maxdepth 2 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null | sort | head -n 1 || true)"
  fi

  cat >"$RICE_STATE_FILE" <<EOF
{
  "theme": "$DEFAULT_THEME",
  "wallpaper": "$wp_path"
}
EOF
  echo "rice state.json initialized"
}

install_configs() {
  echo "==> copying configs"
  mkdir -p "$HOME/.config"

  if [ -d "$DOTFILES_DIR/config" ]; then
    cp -a "$DOTFILES_DIR/config/." "$HOME/.config/"
    echo ".config successful"
  fi
  if [ -d "$DOTFILES_DIR/wallpapers" ]; then
    mkdir -p "$WALLPAPERS_DIR"
    cp -a "$DOTFILES_DIR/wallpapers/." "$WALLPAPERS_DIR/"
    echo "wallpapers successful"
  fi

  init_riceswitcher_state

  if [ -d "$DOTFILES_DIR/home" ]; then
    cp -a "$DOTFILES_DIR/home/." "$HOME/"
    echo ".bashrc successful"
  fi
}

sync_configs() {
  echo "==> copying current configs into local github repo"
  mkdir -p "$DOTFILES_DIR/config"

  local dir
  for dir in "${CONFIG_DIRS[@]}"; do
    if [ -d "$HOME/.config/$dir" ]; then
      rm -rf "${DOTFILES_DIR:?}/config/$dir"
      cp -a "$HOME/.config/$dir" "$DOTFILES_DIR/config/"
      echo "config/$dir updated"
    fi
  done

  if [ -d "$RICE_THEMES_DIR" ]; then
    rm -rf "${DOTFILES_DIR:?}/config/rice/themes"
    mkdir -p "$DOTFILES_DIR/config/rice"
    cp -a "$RICE_THEMES_DIR" "$DOTFILES_DIR/config/rice/themes"
    echo "config/rice/themes updated"
  fi

  if [ -d "$WALLPAPERS_DIR" ]; then
    rm -rf "${DOTFILES_DIR:?}/wallpapers"
    mkdir -p "$DOTFILES_DIR/wallpapers"
    find "$WALLPAPERS_DIR" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) -exec cp -a {} "$DOTFILES_DIR/wallpapers/" \;
    echo "wallpapers updated"
  fi

  local file
  for file in "${HOME_FILES[@]}"; do
    if [ -f "$HOME/$file" ]; then
      mkdir -p "$DOTFILES_DIR/home"
      cp -a "$HOME/$file" "$DOTFILES_DIR/home/"
      echo "home/$file updated"
    fi
  done
}
configure_greetd() {
  local os
  os="$(detect_os)"

  if [ "$os" != "void" ]; then
    return 0
  fi

  echo "==> Configuring /etc/greetd/config.toml"
  run_sudo mkdir -p /etc/greetd
  run_sudo tee /etc/greetd/config.toml >/dev/null <<'EOF'
[terminal]
vt = 1

[default_session]
command = "tuigreet --time --remember --cmd sway"
user = "_greeter"
EOF
}
main() {
  case "${1:-}" in
  "")
    install_deps
    configure_greetd
    enable_services
    install_riceswitcher
    install_configs
    echo "==> Dots are Ready!, reboot is recommended "
    ;;
  --sync)
    sync_configs
    echo "==> Successful"
    ;;
  *)
    echo "Usage: $0 [--sync]" >&2
    exit 1
    ;;
  esac
}

main "$@"

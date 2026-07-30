#!/usr/bin/env bash
# bootstrap.sh — set up this machine from a fresh `dots checkout`.
#
#   ~/setup/bootstrap.sh
#
# Idempotent: safe to re-run any time. Installs packages, wires up the shell,
# and generates every wallust color file from the seed wallpaper.
#
# Assumes Arch Linux and that the bare repo is already cloned to ~/.dotfiles.

set -euo pipefail

SEED_WALL="$HOME/pix/wall/wallhaven-3q6kmd.jpg"
SETUP_DIR="$(cd "$(dirname "$0")" && pwd)"

say()  { printf '\n\033[1;34m==>\033[0m \033[1m%s\033[0m\n' "$*"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '\033[1;33m  ! %s\033[0m\n' "$*" >&2; }
die()  { printf '\033[1;31m==> %s\033[0m\n' "$*" >&2; exit 1; }

dots() { /usr/bin/git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME" "$@"; }

[ "$(id -u)" -ne 0 ] || die "run this as your normal user, not root"
command -v pacman >/dev/null || die "this script assumes Arch Linux (no pacman found)"

# ── 1. packages ─────────────────────────────────────────────────────────
say "Installing repo packages"
if [ -f "$SETUP_DIR/pkglist.txt" ]; then
    # strip comments and blank lines before handing the list to pacman
    sed -e 's/#.*//' -e '/^[[:space:]]*$/d' "$SETUP_DIR/pkglist.txt" \
        | sudo pacman -S --needed --noconfirm -
else
    warn "pkglist.txt missing — skipping"
fi

say "Installing AUR packages"
if ! command -v paru >/dev/null 2>&1; then
    warn "paru not installed. Install it first, then re-run this script:"
    warn "  sudo pacman -S --needed base-devel git"
    warn "  git clone https://aur.archlinux.org/paru.git /tmp/paru && cd /tmp/paru && makepkg -si"
elif [ -f "$SETUP_DIR/pkglist-aur.txt" ]; then
    sed -e 's/#.*//' -e '/^[[:space:]]*$/d' "$SETUP_DIR/pkglist-aur.txt" \
        | xargs -r paru -S --needed --noconfirm
fi

# ── 2. repo settings (per-clone, they don't travel with the repo) ───────
say "Configuring the dotfiles repo"
if [ -d "$HOME/.dotfiles" ]; then
    dots config --local status.showUntrackedFiles no
    info "status.showUntrackedFiles = no"
else
    warn "~/.dotfiles not found — did you clone --bare and run \`dots checkout\`?"
fi

# ── 3. directories the configs expect to exist ──────────────────────────
say "Creating directories"
mkdir -p "$HOME/pix/wall" "$HOME/pix/ss" "$HOME/.cache/wall" \
         "$HOME/.local/bin" "$HOME/.local/share"
info "pix/wall, pix/ss (hyprshot), .cache/wall"

# ── 4. firefox profile that userChrome.css lives in ─────────────────────
say "Firefox wallust profile"
PROFILES_INI="$HOME/.mozilla/firefox/profiles.ini"
if [ -f "$PROFILES_INI" ] && grep -q '^Path=wallust$' "$PROFILES_INI"; then
    info "already registered in profiles.ini"
elif command -v firefox >/dev/null 2>&1; then
    # The tracked chrome/userChrome.css and user.js are already checked out at
    # this path; -CreateProfile only adds the profiles.ini entry.
    firefox -CreateProfile "wallust $HOME/.mozilla/firefox/wallust" >/dev/null 2>&1 \
        && info "registered profile 'wallust'" \
        || warn "could not register the profile — add it via about:profiles"
    info "select it with: firefox -P wallust   (or set it default in about:profiles)"
else
    warn "firefox not installed — skipping"
fi

# ── 5. login shell ──────────────────────────────────────────────────────
say "Login shell"
if [ "$(getent passwd "$USER" | cut -d: -f7)" = /usr/bin/zsh ]; then
    info "already zsh"
else
    chsh -s /usr/bin/zsh && info "changed to zsh (takes effect next login)" \
        || warn "chsh failed — run: chsh -s /usr/bin/zsh"
fi

# ── 6. theme everything (must be last — generates the color files) ──────
say "Generating wallust colors"
WALL_BIN="$HOME/.local/bin/wall"
[ -x "$WALL_BIN" ] || die "$WALL_BIN missing or not executable — is the checkout complete?"

# Prefer a previously chosen wallpaper, then the seed, then anything present.
IMG=""
if [ -s "$HOME/.cache/wall/last" ] && [ -f "$(cat "$HOME/.cache/wall/last")" ]; then
    IMG="$(cat "$HOME/.cache/wall/last")"
elif [ -f "$SEED_WALL" ]; then
    IMG="$SEED_WALL"
else
    IMG="$(find "$HOME/pix/wall" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
        | head -1 || true)"
fi

if [ -n "$IMG" ]; then
    info "using $IMG"
    # Works outside a running Hyprland too: wallust still writes every color
    # file, and the hyprctl/reload calls no-op harmlessly.
    "$WALL_BIN" "$IMG"
    info "wrote colors for foot, waybar, fuzzel, hyprland, tmux, dunst, firefox"
else
    warn "no wallpaper found in ~/pix/wall — drop one in and run: wall <image>"
fi

say "Done"
cat <<'EOF'
    Next:
      - log out and back in on tty1 (.zprofile starts Hyprland), or
        `exec Hyprland` if you are already in a graphical session
      - `wall` opens the wallpaper picker (needs a plain foot tab, not tmux)
      - `sixel-check` if lf image previews come up blank

    Review the machine-specific bits listed in README.md — the nvidia env
    vars and the eDP-1 monitor line in .config/hypr/hyprland.conf especially.
EOF

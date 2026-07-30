# dotfiles

My current **Hyprland / Wayland** setup on Arch Linux. Everything is themed from the
wallpaper — pick an image with `wall` and the terminal, bar, launcher, notifications,
tmux, prompt and Firefox chrome all recolor to match.

> [!NOTE]
> **My old dwm dotfiles are on the [`dwm-x11`](https://github.com/bugswriter/dotfiles/tree/dwm-x11) branch.**
> That was the X11 setup (`dwm`, `.xinitrc`, `dwm_bar`, `pinentry-dmenu`) and its full
> history is preserved there untouched. `master` is the Hyprland setup and shares no
> history with it.

## What's in here

| | |
|---|---|
| Compositor | **hyprland** + hyprpaper, hyprshot |
| Bar | **waybar** |
| Terminal | **foot** (server mode) |
| Launcher | **fuzzel** — also the clipboard and password pickers |
| File manager | **lf** with sixel image previews |
| Notifications | **dunst** |
| Editor | **neovim** |
| Multiplexer | **tmux** |
| Shell | **zsh** — hand-rolled prompt, no framework |
| Colors | **wallust** — generates every palette from the wallpaper |
| Misc | cava, spotify-player, bluetuith, pass |

Fonts: JetBrainsMono Nerd Font.

## Install on a new machine

This is a **bare repo** whose work-tree is `$HOME`, so config files live at their real
paths — no symlink farm, no `stow`.

```sh
git clone --bare git@github.com:bugswriter/dotfiles.git "$HOME/.dotfiles"

alias dots='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
dots checkout                      # back up / remove any conflicting files it names
dots config --local status.showUntrackedFiles no

~/setup/bootstrap.sh               # installs packages, then themes everything
```

Then log out and back in — `.zprofile` starts Hyprland on tty1.

`bootstrap.sh` is idempotent; re-run it any time.

### Check these after installing

A few things are specific to this laptop and will need editing:

- `.config/hypr/hyprland.conf` — the nvidia env block (`LIBVA_DRIVER_NAME`,
  `GBM_BACKEND`, `__GLX_VENDOR_LIBRARY_NAME`) and `monitor = eDP-1, preferred, auto, 1.2`
- `.config/hypr/hyprland.conf` — `HYPRSHOT_DIR` is an absolute `/home/bugs/pix/ss`
- `.config/zsh/.zshenv` — sources cargo's env from an absolute `/home/bugs/...` path

Not in this repo, by design: `~/.config/rclone/rclone.conf` (API tokens), `.ssh`,
`.gnupg` keys, and the password store.

## Day-to-day

Edit files in `~/.config` directly — that *is* the working tree.

```sh
dots status                        # only tracked files show up
dots add -u                        # stage edits to tracked files
dots commit -m "tweak waybar"
dots push

dots-push "tweak waybar"           # or all of the above in one shot
```

**New** files need to be named explicitly once, since untracked files are hidden:

```sh
dots add .config/newthing/config.toml
```

## Theming

`wall` is the entry point:

```sh
wall                 # lf picker with live sixel previews — Enter applies
wall path/to/img     # set a specific image
wall -r              # random from ~/pix/wall
```

It sets the wallpaper, runs wallust, reloads foot/waybar/dunst/hyprland, and remembers
the choice in `~/.cache/wall/last` so it survives a reboot.

Only one seed wallpaper ships with the repo (`pix/wall/wallhaven-3q6kmd.jpg`) to keep
clones small — drop your own into `~/pix/wall`.

### Editing colors the right way

Wallust **generates** these files, so edits to them are overwritten on the next `wall`
and they are gitignored:

| generated — don't edit | edit this instead |
|---|---|
| `.config/foot/colors-wallust.ini` | `.config/wallust/templates/foot.ini` |
| `.config/waybar/colors-wallust.css` | `.config/wallust/templates/waybar.css` |
| `.config/hypr/colors-wallust.conf` | `.config/wallust/templates/hyprland.conf` |
| `.config/tmux/colors-wallust.conf` | `.config/wallust/templates/tmux.conf` |
| `.config/dunst/dunstrc.d/wallust.conf` | `.config/wallust/templates/dunst.conf` |
| `.mozilla/firefox/wallust/chrome/colors-wallust.css` | `.config/wallust/templates/firefox.css` |
| `.config/fuzzel/fuzzel.ini` — **entirely** generated | `.config/wallust/templates/fuzzel.ini` |

Change a template, run `wall`, done. Non-color options for fuzzel also live in its
template, since the whole file is generated.

Layout and behaviour (not colors) stay in the normal configs: `waybar/style.css`,
`dunst/dunstrc`, `foot/foot.ini`, `hypr/hyprland.conf`.

## Keybindings

`SUPER` is the mod key. Full list in `.config/hypr/hyprland.conf`.

| Key | Action |
|---|---|
| `SUPER` + `Return` | foot |
| `SUPER` + `Space` | fuzzel |
| `SUPER` + `E` | lf |
| `SUPER` + `Q` | close window |
| `SUPER` + `C` | clipboard history (cliphist + fuzzel) |
| `CTRL` + `X` | password picker (pass + fuzzel) |
| `SUPER` + `J` / `K` | cycle windows |
| `SUPER` + `SHIFT` + `Return` | swap with master |
| `SUPER` + `O` | cycle master orientation |
| `SUPER` + `F` | fullscreen |
| `SUPER` + `S` | scratchpad |
| `SUPER` + `B` | toggle waybar |
| `SUPER` + `G` / `SUPER` + `SHIFT` + `G` | gaps off / on |
| `Print` | region screenshot |
| `SUPER` + `SHIFT` + `X` | exit Hyprland |

Layout is `master`, single workspace-per-number, 4px gaps, no rounding.

## Scripts

In `.local/bin`:

| | |
|---|---|
| `wall` | wallpaper picker + wallust theming (see above) |
| `clipboard-menu` | cliphist history through fuzzel |
| `pass-menu` | pass entries through fuzzel, copies with a dunst toast |
| `sixel-check` | diagnose the sixel preview chain when lf previews go blank |
| `dots-push` | stage tracked edits, commit, push |

## Layout

```
.config/
  hypr/       hyprland.conf, hyprpaper.conf
  waybar/     config.jsonc, style.css
  wallust/    wallust.toml + templates/   <- all colors originate here
  foot/  dunst/  lf/  nvim/  tmux/
  zsh/        .zshrc, .zshenv
  shell/      profile (env + Hyprland autostart), aliasrc
  cava/  spotify-player/  bluetuith/
.local/bin/   scripts
.mozilla/firefox/wallust/   userChrome.css + user.js only
setup/        bootstrap.sh, package lists
pix/wall/     one seed wallpaper
.zprofile     -> symlink to .config/shell/profile
```

`.zprofile` is committed **as a symlink** — it's the only thing that sets `ZDOTDIR`, so
without it zsh never finds `.config/zsh/.zshrc`.

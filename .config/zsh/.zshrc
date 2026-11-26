##### ─────────────────────────────
# ZSH CORE SETTINGS
##### ─────────────────────────────

autoload -Uz colors && colors

# Emacs keybindings
bindkey -e

# Globbing & navigation
setopt EXTENDED_GLOB
setopt AUTO_CD
setopt AUTO_PUSHD          # cd pushes onto the dir stack
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
setopt INTERACTIVE_COMMENTS # allow # comments in the interactive shell
setopt NO_BEEP


##### ─────────────────────────────
# HISTORY
##### ─────────────────────────────

HISTSIZE=100000
SAVEHIST=100000
HISTFILE="$HOME/.local/share/zsh_history"

setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY          # expand !! etc. onto the line instead of running blind


##### ─────────────────────────────
# COMPLETION SYSTEM
##### ─────────────────────────────

autoload -Uz compinit
compinit -d "$ZDOTDIR/.zcompdump"

zmodload zsh/complist
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'          # case-insensitive
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"           # colorful matches
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}%d%f'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/compcache"

setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END
setopt AUTO_MENU


##### ─────────────────────────────
# PROMPT  (pure zsh, git-aware via vcs_info)
##### ─────────────────────────────

autoload -Uz vcs_info

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr  ' %F{yellow}●%f'
zstyle ':vcs_info:git:*' stagedstr    ' %F{green}●%f'
zstyle ':vcs_info:git:*' formats       ' %F{magenta}%b%f%u%c'
zstyle ':vcs_info:git:*' actionformats ' %F{magenta}%b%f%F{red}(%a)%f%u%c'

# Mark a repo dirty when there are untracked files too.
zstyle ':vcs_info:git*+set-message:*' hooks git-untracked
+vi-git-untracked() {
  if git rev-parse --is-inside-work-tree &>/dev/null && \
     [[ -n $(git ls-files --others --exclude-standard 2>/dev/null) ]]; then
    hook_com[unstaged]+=' %F{red}●%f'
  fi
}

precmd() { vcs_info }

setopt PROMPT_SUBST

# Single line: [user@host] cwd git-info $   ($ is green on success, red on failure)
# Colors map to the ansi palette, which wallust keeps in sync with the wallpaper.
PROMPT='%F{4}%B[%b%f%F{7}%B%n%b%f%F{4}@%f%F{6}%B%m%b%f%F{4}%B]%b%f %F{6}%~%f${vcs_info_msg_0_} %(?.%F{2}.%F{1})$%f '

# Right prompt: show non-zero exit codes.
RPROMPT='%(?..%F{red}✘ %?%f)'


##### ─────────────────────────────
# KEYBINDINGS
##### ─────────────────────────────

# Substring history search on ↑ / ↓ (matches what you've typed so far).
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search      # Up
bindkey '^[[B' down-line-or-beginning-search    # Down

bindkey '^[[H' beginning-of-line                # Home
bindkey '^[[F' end-of-line                      # End
bindkey '^[[3~' delete-char                     # Delete
bindkey '^[[1;5C' forward-word                  # Ctrl+Right
bindkey '^[[1;5D' backward-word                 # Ctrl+Left


##### ─────────────────────────────
# ALIASES
##### ─────────────────────────────

alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias la='ls -A --color=auto'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'

# Custom aliases
[[ -f $HOME/.config/shell/aliasrc ]] && source $HOME/.config/shell/aliasrc


##### ─────────────────────────────
# PLUGINS  (syntax highlighting must be sourced LAST)
##### ─────────────────────────────

# Autosuggestions — before syntax highlighting.
if [[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
  bindkey '^ ' autosuggest-accept              # Ctrl+Space accepts the suggestion
fi

# Syntax highlighting — keep this the LAST plugin sourced.
[[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] &&
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh


##### ─────────────────────────────
# EXTRAS
##### ─────────────────────────────

# wallust colors — apply the wallpaper palette to this shell.
# `sequences` sets colors 0-15 + fg/bg; it forces bg to pure black, so we
# re-apply foot's tinted background afterwards to stay consistent.
if [[ -o interactive && -f ~/.cache/wallust/sequences ]]; then
  cat ~/.cache/wallust/sequences
  if [[ -f ~/.config/foot/colors-wallust.ini ]]; then
    _wl_bg=$(sed -n 's/^background=//p' ~/.config/foot/colors-wallust.ini | head -1)
    [[ -n $_wl_bg ]] && printf '\e]11;#%s\e\\' "$_wl_bg"
    unset _wl_bg
  fi
fi

# Local bin PATH shim (cargo/uv installer)
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"

# superfile: cd into the last directory on quit
spf() {
  local SPF_LAST_DIR spf_status
  SPF_LAST_DIR="$(command spf pl --ld 2>/dev/null)"

  if [[ "$SPF_LAST_DIR" != /* || "$SPF_LAST_DIR" == *$'\n'* ]]; then
    SPF_LAST_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/superfile/lastdir"
  fi
  export SPF_LAST_DIR

  command spf "$@"
  spf_status=$?

  if [[ -s "$SPF_LAST_DIR" ]]; then
    source "$SPF_LAST_DIR"
    rm -f -- "$SPF_LAST_DIR"
  fi

  return "$spf_status"
}

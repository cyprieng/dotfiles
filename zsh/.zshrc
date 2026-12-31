# Global configuration
export VISUAL="nvim"
export PAGER="bat"
export BAT_PAGER="less -R"
export BAT_THEME_DARK="Catppuccin Frappe"
export BAT_THEME_LIGHT="Catppuccin Latte"
export EDITOR="$VISUAL"
export GPG_TTY=$TTY
export PATH="$HOME/.local/share/mise/shims:/usr/local/bin/:$HOME/.local/bin:$PATH"
if [[ "$OSTYPE" == "darwin"* ]]; then
  export PUPPETEER_EXECUTABLE_PATH="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
fi

# Load .zshrc_secrets.sh if it exists
[ -f "$HOME/.zshrc_secrets.sh" ] && source "$HOME/.zshrc_secrets.sh"

# Load brew (static equivalent of `brew shellenv`, which costs a subprocess)
if [[ "$OSTYPE" == darwin* ]]; then
  export HOMEBREW_PREFIX="/opt/homebrew" HOMEBREW_REPOSITORY="/opt/homebrew"
elif [[ "$OSTYPE" == linux* ]]; then
  export HOMEBREW_PREFIX="/home/linuxbrew/.linuxbrew" HOMEBREW_REPOSITORY="/home/linuxbrew/.linuxbrew/Homebrew"
fi
if [[ -n "$HOMEBREW_PREFIX" ]]; then
  export HOMEBREW_CELLAR="$HOMEBREW_PREFIX/Cellar"
  typeset -U path fpath
  path=("$HOMEBREW_PREFIX/bin" "$HOMEBREW_PREFIX/sbin" $path)
  fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
  [ -z "${MANPATH-}" ] || export MANPATH=":${MANPATH#:}"
  export INFOPATH="$HOMEBREW_PREFIX/share/info:${INFOPATH:-}"
fi

# Source a tool's init script, regenerated only when its binary changes
_cached_init() {
  local name=$1 bin=${commands[$1]} cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/$1-init.zsh
  shift
  [[ -n $bin ]] || return
  if [[ ! -s $cache || $bin -nt $cache ]]; then
    mkdir -p ${cache:h} && "$bin" "$@" >| $cache
  fi
  source $cache
}

# Direnv (auto-allow in ~/projects)
_cached_init direnv hook zsh
functions[_direnv_hook_orig]=$functions[_direnv_hook]
_direnv_hook() {
  if [[ "$PWD" == "$HOME/projects"* ]] && direnv status 2>/dev/null | grep -q "Found RC allowed [^0]"; then
    direnv allow 2>/dev/null
  fi
  _direnv_hook_orig
}

# Load zinit
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

# Plugins
zinit snippet OMZL::git.zsh
zinit snippet OMZL::history.zsh
zinit snippet OMZL::completion.zsh
zinit snippet OMZL::key-bindings.zsh
zinit snippet OMZL::directories.zsh
zinit snippet OMZ::plugins/common-aliases
zinit snippet OMZ::plugins/git
zinit snippet OMZ::plugins/extract
zinit load Aloxaf/fzf-tab
zinit load zsh-users/zsh-completions
zinit load zsh-users/zsh-autosuggestions
zinit load zsh-users/zsh-syntax-highlighting
zinit load MichaelAquilina/zsh-you-should-use
zinit load wfxr/forgit
alias ziclean='find "${XDG_DATA_HOME:-$HOME/.local/share}/zinit/completions" -type l ! -exec test -e {} \; -print -delete'

# fzf-tab configuration
# disable sort when completing `git checkout`
zstyle ':completion:*:git-checkout:*' sort false
# set descriptions format to enable group support
# NOTE: don't use escape sequences (like '%F{red}%d%f') here, fzf-tab will ignore them
zstyle ':completion:*:descriptions' format '[%d]'
# set list-colors to enable filename colorizing
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# force zsh not to show completion menu, which allows fzf-tab to capture the unambiguous prefix
zstyle ':completion:*' menu no
# custom fzf flags
# NOTE: fzf-tab does not follow FZF_DEFAULT_OPTS by default
zstyle ':fzf-tab:*' fzf-flags --color=fg:1,fg+:2 --border=rounded --border-label=' completion ' --margin=0,2 --padding=0,1 --input-border=rounded --list-border=rounded
zstyle ':fzf-tab:*' fzf-min-height 20
# To make fzf-tab follow FZF_DEFAULT_OPTS.
# NOTE: This may lead to unexpected behavior since some flags break this plugin. See Aloxaf/fzf-tab#455.
zstyle ':fzf-tab:*' use-fzf-default-opts yes
# switch group using `<` and `>`
zstyle ':fzf-tab:*' switch-group '<' '>'
# remove default prefix (·) before completion items
zstyle ':fzf-tab:*' prefix ''
# preview directory's content with eza when completing cd
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
# Preview command
zstyle ':fzf-tab:complete:-command-:*' fzf-preview \
  '(out=$(tldr --color always "$word") 2>/dev/null && echo $out) || (out=$(MANWIDTH=$FZF_PREVIEW_COLUMNS man "$word") 2>/dev/null && echo $out) || (out=$(which "$word") && echo $out) || echo "${(P)word}"'

# Aliases
export DOTFILES_DIRECTORY="$HOME/dotfiles"
alias dotfiles="cd $DOTFILES_DIRECTORY && nvim"
alias v="nvim"

# Send commands to the Neovim instance in the same Rex window
nvr() {
  local window_id sock
  [[ -n "$REX_BLOCK" ]] && window_id=$(rex whoami --json 2>/dev/null | jq -r '.window_id // empty')
  sock="/tmp/nvim-rex-${window_id#window:}.sock"
  if [[ -z "$window_id" || ! -S "$sock" ]]; then
    echo "No Neovim instance found in this window"
    return 1
  fi
  nvim --server "$sock" "$@"
}

alias g="git" 
alias ls="eza --icons=always --group-directories-first --git"
alias lla="ls -la"
alias cz="cz --config ~/.cz.toml"
alias load.env="set -a && source .env && set +a"

# Open files from Hunk in a Neovim pane next to it. `hunk open` edits a temporary
# copy and needs an editor that blocks until it is closed.
hunk() {
  if [[ -z $REX_BLOCK || $1 == open ]]; then
    command hunk "$@"
  else
    EDITOR="$HOME/.config/hunk/editor/code" command hunk "$@"
  fi
}
# Hunk reviews open in the browser; `--web` already watches for changes
alias hd="hunk diff --web"
# Branch vs its merge-base with a parent branch (default: origin's master/main), uncommitted changes included
hD() {
  local base=$1
  if [[ -z $base ]]; then
    for base in master main; do
      git rev-parse --verify --quiet "origin/$base" >/dev/null && break
      base=""
    done
    [[ -z $base ]] && { echo "hD: no origin/master or origin/main" >&2; return 1; }
  fi
  git fetch --quiet origin "$base" || return 1
  hunk diff "$(git merge-base "origin/$base" HEAD)" --web
}
# Review a GitHub PR: current branch's PR, a number, or a URL
hdpr() { GH_TOKEN=$(gh auth token) hunk gh pr "$@" --web; }

# Markdown to rich text (macOS only)
if [[ "$OSTYPE" == "darwin"* ]]; then
  function mdcopy() {
    local tmpfile=$(mktemp /tmp/mdcopy.XXXXXX.rtf)
    pandoc -f markdown -t html --wrap=none "${1:--}" | textutil -stdin -format html -convert rtf -stdout -inputencoding UTF-8 -encoding UTF-8 > "$tmpfile"
    osascript -e "set the clipboard to (read POSIX file \"$tmpfile\" as «class RTF »)"
    rm -f "$tmpfile"
  }
fi

# Disable rm security
setopt rm_star_silent
unalias rm 2>/dev/null

# Notification functions (macOS only)
if [[ "$OSTYPE" == "darwin"* ]]; then
  function dialog() {
    local title="${1:-Notification}"
    local message="${2:-Your message here}"
    osascript -e "display dialog \"$message\" with title \"$title\" buttons {\"OK\"} default button 1" > /dev/null
  }
  function notify() {
    local cmdstatus=$?
    local title message
    local last_cmd="${LAST_CMD:-Unknown command}"

    if [[ $cmdstatus -eq 0 ]]; then
      title="✓ Success"
      message="${1:-$last_cmd}"
    else
      title="✗ Failed (exit $cmdstatus)"
      message="${1:-$last_cmd}"
    fi

    dialog "$title" "$message"
    return $cmdstatus
  }
fi

# Yazi explorer
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# fpp-like picker: file → editor, directory → cd
fgo() {
  local l w tmp
  tmp=$(mktemp)
  if [[ -t 0 ]]; then
    [[ -n "$PREV_CMD" && "$PREV_CMD" != fgo* ]] || { rm -f "$tmp"; return 1; }
    eval "$PREV_CMD" > "$tmp" 2>/dev/null
  else
    cat > "$tmp" || { rm -f "$tmp"; return; }
  fi
  [[ -s "$tmp" ]] || { rm -f "$tmp"; return; }
  l=$(fzf < "$tmp") || { rm -f "$tmp"; return; }
  rm -f "$tmp"
  for w in ${=l}; do
    w=${w//\"/}
    w=${w%%[:|]*}
    [[ -e $w ]] || continue
    if [[ -d $w ]]; then
      cd -- "$w"
    else
      "$EDITOR" "$w"
    fi
    return
  done
}

# Find process listening on a port
function whoseport() { lsof -i :$1 -sTCP:LISTEN -t | xargs -r ps -o pid=,comm= -p; }

# Docker custom commands
function docker() {
  if [[ "$1" == "stop" && "$2" == "all" ]]; then
    command docker stop $(command docker ps -a -q)
  elif [[ "$1" == "rm" && "$2" == "all" ]]; then
    command docker rm $(command docker ps -a -q)
  else
    command docker "$@"
  fi
}

# I want clear to also clear the scrollback in nvim
if [[ -n "$NVIM" ]]; then
  alias clear='command clear && nvim --server "$NVIM" --remote-send "<Cmd>set scrollback=1 | sleep 100m | set scrollback=-1<CR>"'
fi

# Bind keys
bindkey "^[e" redo

# Home/End keys (Command+Left/Right, sent by the Rex config)
bindkey "^[OH" beginning-of-line
bindkey "^[OF" end-of-line

# Word navigation (Alt+Left/Right)
bindkey "^[[1;3D" backward-word
bindkey "^[[1;3C" forward-word

# Prompt
autoload -Uz vcs_info

zstyle ':vcs_info:git:*' formats 'on %B%F{5}%b%f '

preexec() {
  local action="$1"

  # Set window title (command name only — full $1 can contain OSC/CSI and break the terminal)
  echo -ne "\033]0;${action%% *} - ${PWD##*/}\a"

  # Capture command for notify
  PREV_CMD="$LAST_CMD"
  LAST_CMD="$1"

  # Only set timer if the command is not empty or just whitespace
  if [[ -n ${1//[[:space:]]/} ]]; then
    CMD_TIMER=$EPOCHREALTIME
  else
    unset CMD_TIMER
  fi
}

precmd() {
  vcs_info
  local elapsed=""
  if [[ -n $CMD_TIMER ]]; then
    local now=$EPOCHREALTIME
    local diff=$(( now - CMD_TIMER ))
    if (( diff > 1 )); then
      local fmt total=${${diff%.*}:-0}
      if (( total >= 3600 )); then
        printf -v fmt "%dh%02dm%02ds" $((total/3600)) $(( (total%3600)/60 )) $((total%60))
      elif (( total >= 60 )); then
        printf -v fmt "%dm%02ds" $((total/60)) $((total%60))
      else
        printf -v fmt "%.2fs" "$diff"
      fi
      printf -v elapsed "(%s%s%s) " "%F{yellow}" "$fmt" "%f"
    fi
    unset CMD_TIMER
  fi
  PROMPT="%F{cyan}%B%~%b%f ${vcs_info_msg_0_}${elapsed}%F{2}%B❯%f%b "
}

# Load zoxide
_cached_init zoxide init zsh --cmd cd

# Atuin
_cached_init atuin init zsh

# FZF: terminal palette, so it follows the light/dark theme
export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS \
  --info=inline-right \
  --bind alt-up:preview-up,alt-down:preview-down \
  --bind alt-shift-up:preview-page-up,alt-shift-down:preview-page-down \
  --ansi \
  --layout=reverse \
  --border=none \
  --color=16 \
"

# Load zfunc and compinit (optimized: only once per day)
autoload -Uz compinit
_stale_zcompdump=(${ZDOTDIR:-$HOME}/.zcompdump(N.mh+24))
if (( $#_stale_zcompdump )); then
  compinit
else
  compinit -C
fi
unset _stale_zcompdump

# Completions
# kubectl, gh, mise, k9s: provided by Homebrew in site-functions
command -v docker >/dev/null 2>&1 && compdef _docker docker

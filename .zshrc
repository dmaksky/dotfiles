# Environment
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export EDITOR=nvim
export VISUAL=nvim

if [[ $OSTYPE == darwin* ]]; then
  # ZSH Auto suggestions
  source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
  # ZSH Completions
  FPATH=$(brew --prefix)/share/zsh-completions:$FPATH
  # ZSH FZF-TAB
  source "/opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh"
fi

# Homebrew
if [[ $OSTYPE == darwin* ]] && (( ! $+commands[brew] )); then
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x $brew ]]; then
      eval "$("$brew" shellenv)"
      break
    fi
  done
  unset brew
fi

# PATH
typeset -U path PATH
path=("$HOME/.local/share/mise/shims" "$HOME/.local/bin" $path)

# Colors
if [[ $OSTYPE == darwin* ]]; then
  alias ls='ls -G'
else
  alias ls='ls --color=auto'
  alias grep='grep --color=auto'
fi

export LESS='-R'

# History
mkdir -p "$XDG_STATE_HOME/zsh" "$XDG_CACHE_HOME/zsh"
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=100000
SAVEHIST=100000

setopt inc_append_history
setopt hist_ignore_dups
setopt hist_save_no_dups
setopt hist_reduce_blanks

# Completion
autoload -Uz compinit
zmodload zsh/complist

zstyle ':completion:*' menu select

if [[ -n ${LS_COLORS:-} ]]; then
  zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
else
  zstyle ':completion:*' list-colors ''
fi

compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"
_comp_options+=(globdots)

# Vi mode
bindkey -v
KEYTIMEOUT=10

# Completion navigation
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -v '^?' backward-delete-char

# Editing cmd by Ctrl-e
autoload edit-command-line; zle -N edit-command-line
bindkey '^e' edit-command-line
bindkey -M vicmd '^[[P' vi-delete-char
bindkey -M vicmd '^e' edit-command-line
bindkey -M visual '^[[P' vi-delete

# Change cursor shape for different vi modes.
function zle-keymap-select () {
    case $KEYMAP in
        vicmd) echo -ne '\e[1 q';;      # block
        viins|main) echo -ne '\e[5 q';; # beam
    esac
}
zle -N zle-keymap-select
zle-line-init() {
    zle -K viins # initiate `vi insert` as keymap (can be removed if `bindkey -V` has been set elsewhere)
    echo -ne "\e[5 q"
}
zle -N zle-line-init
echo -ne '\e[5 q' # Use beam shape cursor on startup.
preexec() { echo -ne '\e[5 q' ;} # Use beam shape cursor for each new prompt.

# FZF
if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

# Zoxide
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

alias cd="z"

# Pass / GnuPG
if [[ -z $GNUPGHOME && -d $XDG_DATA_HOME/gnupg ]]; then
  export GNUPGHOME="$XDG_DATA_HOME/gnupg"
fi

if [[ -z $PASSWORD_STORE_DIR && -d $XDG_DATA_HOME/pass ]]; then
  export PASSWORD_STORE_DIR="$XDG_DATA_HOME/pass"
fi

# Starship
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# Normal TERM env in ssh sessions
ssh() {
  TERM=xterm-256color command ssh "$@"
}

# Mise: lazy via shims in PATH (no activate on startup)

# k8s
alias kssh='LC_DP_TOKEN=`dp auth login &>/dev/null && sleep 5 && cat ~/.dp/access_token.json | base64` && export LC_DP_TOKEN && ssh kterm'

# Nessy PATH block begin
export PATH='/Users/d.akshevskiy/.local/bin':$PATH
# Nessy PATH block end

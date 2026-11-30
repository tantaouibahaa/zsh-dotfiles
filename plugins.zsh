# plugins, sourced directly from homebrew (no framework): suggestions, fzf, zoxide, then syntax highlighting last
local hb=/opt/homebrew/share

# suggestions from history, dim; → or ctrl+e accepts, alt+→ accepts one word
if [[ -o zle && -r $hb/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
  ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=80
  source $hb/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# fzf: ctrl+r history, ctrl+t files, alt+c directories, in the terminal's colours
if [[ -o zle && -t 0 && -t 1 ]] && (( $+commands[fzf] )); then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
  export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
  export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
  export FZF_DEFAULT_OPTS='--height 45% --layout reverse --info inline-right --pointer › --marker + --color fg:-1,bg:-1,hl:3,fg+:-1,bg+:-1,hl+:3,pointer:3,marker:3,prompt:8,info:8,spinner:8,header:8,border:8,gutter:-1'
  export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range :300 {}'"
  export FZF_ALT_C_OPTS="--preview 'eza --tree --level 2 --icons {}'"
  source <(fzf --zsh)
fi

# bat and friends use the terminal palette, so they switch with it
export BAT_THEME=ansi

# z <part of a path> jumps, zi picks with fzf
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# completion: a menu you can move through with arrows, matching case-insensitively
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:descriptions' format '%F{8}%d%f'
zstyle ':completion:*' group-name ''

# syntax highlighting, last: commands in ink, errors in coral, strings in green, paths underlined
if [[ -o zle && -r $hb/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source $hb/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
  ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=1'
  ZSH_HIGHLIGHT_STYLES[command]='fg=default'
  ZSH_HIGHLIGHT_STYLES[builtin]='fg=default'
  ZSH_HIGHLIGHT_STYLES[alias]='fg=default'
  ZSH_HIGHLIGHT_STYLES[function]='fg=default'
  ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=3'
  ZSH_HIGHLIGHT_STYLES[precommand]='fg=3'
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=2'
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=2'
  ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=2'
  ZSH_HIGHLIGHT_STYLES[path]='underline'
  ZSH_HIGHLIGHT_STYLES[comment]='fg=8'
  ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=8'
  ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=8'
fi

# the prompt, by hand, in the terminal's own colours (so it follows sky by day, computah by night):
#   ~/ryver  latest-branch*  learn  4s
#   ›
# directory in ink, branch dim, a dirty tree marked in amber, the mode in amber, the last command's time when it took
# 3 s or more, and its exit code in coral when it failed
autoload -Uz vcs_info add-zsh-hook
setopt prompt_subst

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr '*'
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' formats '%b%F{3}%u%c%f'
zstyle ':vcs_info:git:*' actionformats '%b|%a%F{3}%u%c%f'

typeset -g _p_start=0 _p_took=""
_p_preexec() { _p_start=$EPOCHREALTIME }
_p_precmd() {
  local code=$?
  _p_took=""
  if (( _p_start > 0 )); then
    local s=$(( EPOCHREALTIME - _p_start ))
    if (( s >= 60 )); then _p_took="$(( ${s%.*} / 60 ))m$(( ${s%.*} % 60 ))s"
    elif (( s >= 3 )); then _p_took="${s%.*}s"; fi
  fi
  _p_start=0
  vcs_info
  local line="%F{default}%~%f"
  [[ -n $vcs_info_msg_0_ ]] && line+="  %F{8}${vcs_info_msg_0_}%f"
  [[ -n $MODE ]] && line+="  %F{3}${MODE}%f"
  [[ -n $VIRTUAL_ENV ]] && line+="  %F{8}(${VIRTUAL_ENV:t})%f"
  [[ -n $_p_took ]] && line+="  %F{8}${_p_took}%f"
  (( code != 0 )) && line+="  %F{1}${code}%f"
  PROMPT=$'\n'"${line}"$'\n'"%F{3}›%f "
}
zmodload zsh/datetime
add-zsh-hook preexec _p_preexec
add-zsh-hook precmd _p_precmd
RPROMPT=""
export VIRTUAL_ENV_DISABLE_PROMPT=1

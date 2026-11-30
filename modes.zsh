# two modes. learn: pi is a tutor that never writes your code. work: claude does the work, many at once if you like.
# the mode is remembered, so new tabs and splits open in the last one you chose. ctrl+cmd+l / ctrl+cmd+w in ghostty.
typeset -g _mode_file=${XDG_STATE_HOME:-$HOME/.local/state}/mode
[[ -r $_mode_file ]] && export MODE=$(<$_mode_file)

_mode_set() {
  export MODE=$1
  mkdir -p ${_mode_file:h} && print -r -- $1 >| $_mode_file
}

learn() {
  _mode_set learn
  if [[ -n $1 && -d ~/learn/exercises/$1 ]]; then cd ~/learn/exercises/$1
  elif [[ $PWD != $HOME/learn* ]]; then cd ~/learn; fi
  print -P "%F{3}learn%f  %F{8}ai%f tutor (pi: hints, never your code)  %F{8}paper%f <arxiv>  %F{8}notes%f <topic>  %F{8}ex%f exercises  %F{8}keys%f all"
}

work() {
  _mode_set work
  [[ $PWD == $HOME/learn* ]] && cd ~
  print -P "%F{3}work%f  %F{8}ai%f claude  %F{8}cw%f <name> <task> in the background  %F{8}cs%f list  %F{8}cj%f join  %F{8}keys%f all"
}

# the agent for the mode you're in
ai() {
  if [[ $MODE == learn ]]; then command pi "$@"; else command claude "$@"; fi
}

# in learn mode, claude asks first: it writes code, and you're here to write it yourself
claude() {
  if [[ $MODE == learn && -t 0 && $# -eq 0 ]]; then
    print -nP "%F{3}learn mode%f: claude writes code for you. %F{8}ai%f opens the tutor. start claude anyway? [y/N] "
    read -q || { print; return 1; }
    print
  fi
  command claude "$@"
}

# ── crew: several claudes in the background, each in its own git worktree ──
# cw fix-auth "make the login tests pass"   start one (inside a git repo)
# crew tasks.txt                            start one per line, "name: task" (3 at most; 16 GB)
# cs                                        list them (the full-screen agent view)
# cj [name]                                 join one (fzf picker without a name)
# clog <name> / cstop <name> / crm <name>    last output / stop it / remove it and its worktree
cw() {
  (( $# >= 2 )) || { print "usage: cw <name> \"<task>\""; return 1; }
  git rev-parse --is-inside-work-tree &>/dev/null || { print "cw: run it inside a git repo (each agent gets a worktree)"; return 1; }
  command claude --bg -w "$1" -n "$1" "${@:2}"
}

crew() {
  local file=${1:-tasks.txt}
  [[ -r $file ]] || { print "usage: crew <file>   (one task per line: name: what to do)"; return 1; }
  local -a lines=("${(@f)$(grep -vE '^\s*(#|$)' $file)}")
  (( ${#lines} > 3 )) && { print "crew: ${#lines} tasks; at most 3 at once on this machine. split the file."; return 1; }
  local l
  for l in $lines; do cw "${l%%:*}" "${${l#*:}# }"; done
}

cs() { command claude agents "$@"; }

_cs_pick() {
  command claude agents --json 2>/dev/null |
    jq -r '.[] | select(.kind=="background") | "\(.name)\t\(.status)\t\(.cwd)"' |
    fzf --delimiter '\t' --with-nth 1,2,3 --prompt 'join › ' | cut -f1
}
cj() {
  local n=${1:-$(_cs_pick)}
  [[ -n $n ]] && command claude attach "$n"
}
# names → session ids (stop and rm want the id)
_cs_id() {
  command claude agents --json --all 2>/dev/null |
    jq -r --arg n "$1" '[.[] | select(.kind=="background" and (.name==$n or (.sessionId|startswith($n))))][0].sessionId // empty' | cut -c1-8
}
clog() {
  [[ -z $1 ]] && { print "usage: clog <name>"; return 1; }
  command claude logs "$1" | sed -E 's/\x1b\[[0-9;?]*[A-Za-z]//g' | tr -s '\n' | tail -n ${2:-30}
}
cstop() {
  [[ -z $1 ]] && { print "usage: cstop <name>"; return 1; }
  local id=$(_cs_id "$1"); [[ -z $id ]] && { print "cstop: no background session called $1"; return 1; }
  command claude stop "$id"
}
# crm <name>: remove a finished one and its worktree (merge its branch first if you want the work)
crm() {
  [[ -z $1 ]] && { print "usage: crm <name>"; return 1; }
  local id=$(_cs_id "$1"); [[ -z $id ]] && { print "crm: no background session called $1"; return 1; }
  command claude rm "$id"
}

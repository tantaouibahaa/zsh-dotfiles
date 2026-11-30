# keys: everything on one screen
keys() {
  local a='%F{3}' d='%F{8}' e='%f'
  print -P "
${a}modes${e}            ${d}(ghostty: ctrl+cmd+l / ctrl+cmd+w)${e}
  learn [topic]    tutor mode: ${d}ai${e} opens pi, which gives hints and exercises, never your code
  work             work mode: ${d}ai${e} opens claude
  ai               the agent for the current mode      ${d}nvim: space a${e}

${a}work: several claudes${e}  ${d}(each in its own git worktree, in the background)${e}
  cw <name> \"<task>\"   start one             crew tasks.txt   one per line, name: task (≤3)
  cs                   see them all          cj [name]        join one
  clog <name>          its last output       cstop <name>     stop it (the conversation is kept)
  crm <name>           remove it and its worktree (merge its branch first to keep the work)

${a}learn: study${e}
  paper <arxiv>      fetch, notes, open      papers           your library
  notes [topic]      typst notebook          ex [topic]       exercises
  proofs             lean 4 + mathlib        ${d}in pi:${e} /hint /explain /exercise /check /paper /quiz /prove

${a}shell${e}
  z <dir>  zi        jump / pick a dir       ctrl+r ctrl+t alt+c   history / files / dirs
  →                  accept the suggestion   lg   lazygit        top   btop

${a}ghostty${e}
  cmd+d / cmd+shift+d    split right / down   cmd+alt+arrows   move between splits
  cmd+shift+enter        zoom a split         ctrl+\`           quick terminal from anywhere

${a}nvim${e}  space and wait: everything is listed

${d}the full manual:${e} manual   ${d}·${e}  manual <word>   ${d}·${e}  manual pdf
"
}

# manual: the full guide (~/dotfiles/GUIDE.md, and GUIDE.pdf built from it)
#   manual           read it here (q to quit, / to search)
#   manual <word>    just the lines about <word>, with their section
#   manual pdf       open the PDF
#   manual build     rebuild the PDF after editing GUIDE.md
manual() {
  local md=$HOME/dotfiles/GUIDE.md pdf=$HOME/dotfiles/GUIDE.pdf
  case $1 in
    "") bat --style=plain --paging=always --language=md $md ;;
    pdf) open -a Skim $pdf 2>/dev/null || open $pdf ;;
    build) (cd $HOME/dotfiles && typst compile guide.typ GUIDE.pdf) && print -P "%F{8}built%f $pdf" ;;
    *)
      local hits
      hits=$(awk -v q="${(L)*}" '
        /^## / { sec = substr($0, 4); sub(/,.*/, "", sec); sec = substr(sec, 1, 14); next }
        /^\|[ -]*\|/ && /---/ { next }
        tolower($0) ~ q {
          line = $0
          if (line ~ /^\|/) {
            n = split(line, c, /\|/); left = c[2]; right = c[3]
            for (i = 4; i < n; i++) right = right "|" c[i]
            gsub(/^ +| +$/, "", left); gsub(/^ +| +$/, "", right); gsub(/`/, "", left); gsub(/`/, "", right)
            if (left == "command" || left == "key" || left == "in pi") next
            printf "\033[90m%-14s\033[0m \033[33m%-34s\033[0m %s\n", sec, left, right
          } else if (line !~ /^#/) {
            gsub(/`/, "", line); printf "\033[90m%-14s\033[0m %s\n", sec, line
          }
        }' $md)
      [[ -n $hits ]] && print -r -- "$hits" || print "nothing about \"$*\" in the manual. try a shorter word, or: manual"
      ;;
  esac
}

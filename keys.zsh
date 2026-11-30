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
"
}

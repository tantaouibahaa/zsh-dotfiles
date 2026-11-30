# studying: papers, a maths notebook in typst, exercises, proofs. everything lives in ~/learn.
#   paper 1706.03762      fetch an arxiv paper (id or url), make a notes file, open both
#   papers                pick from your library with fzf
#   notes [topic]         open (or start) a typst note; :TypstPreview in nvim shows it live
#   ex [topic]            go to an exercise (pi's /exercise writes them)
#   proofs                the lean 4 + mathlib project
typeset -g LEARN=$HOME/learn

paper() {
  local in=$1
  [[ -z $in ]] && { print "usage: paper <arxiv id | arxiv url | file.pdf>"; return 1; }
  mkdir -p $LEARN/papers
  local pdf notes
  if [[ -f $in ]]; then
    pdf=$LEARN/papers/${in:t}
    [[ ${in:A} != $pdf ]] && command cp -n $in $pdf
  else
    local id=$in
    id=${id##*arxiv.org/abs/}; id=${id##*arxiv.org/pdf/}; id=${id%.pdf}
    id=$(print -r -- $id | sed -E 's/v[0-9]+$//')
    local meta title
    meta=$(curl -fsSL "https://export.arxiv.org/api/query?id_list=$id") || { print "paper: arxiv didn't answer"; return 1; }
    title=$(print -r -- $meta | python3 -c 'import sys,re,html
t=re.findall(r"<title>(.*?)</title>",sys.stdin.read(),re.S)
print(html.unescape(" ".join(t[1].split())) if len(t)>1 else "")')
    [[ -z $title ]] && { print "paper: no paper with id $id"; return 1; }
    local slug=$(print -r -- $title | tr 'A-Z' 'a-z' | sed -E 's/[^a-z0-9]+/-/g; s/^-|-$//g' | cut -d- -f1-6)
    pdf=$LEARN/papers/${id//\//_}-$slug.pdf
    [[ -f $pdf ]] || curl -fsSL -o $pdf "https://arxiv.org/pdf/$id" || { print "paper: download failed"; return 1; }
    notes=${pdf%.pdf}.md
    [[ -f $notes ]] || cat > $notes <<NOTES
# $title
arxiv $id · started $(date +%Y-%m-%d)

## pass 1: five minutes (title, abstract, intro, headings, conclusion)
- what kind of paper is it?
- what problem, and why does it matter?
- the main claim, in one sentence of my own:

## pass 2: an hour (figures, the argument, skip the proofs)
- the key idea:
- what I didn't follow:

## pass 3: rebuild it (could I derive it myself?)
- assumptions it makes:
- where it could be wrong:

## in plain words (explain it to someone who knows nothing)
NOTES
  fi
  notes=${pdf%.pdf}.md
  open -a Skim $pdf 2>/dev/null || open $pdf
  print -P "%F{8}pdf%f   $pdf"
  [[ -f $notes ]] && print -P "%F{8}notes%f $notes   (pi: /paper $notes)"
}

papers() {
  local pick
  pick=$(cd $LEARN/papers 2>/dev/null && ls -t *.pdf 2>/dev/null |
    fzf --prompt 'paper › ' --preview 'bat --color=always --style=plain {.}.md 2>/dev/null || echo no notes yet') || return
  open -a Skim $LEARN/papers/$pick 2>/dev/null || open $LEARN/papers/$pick
  local n=$LEARN/papers/${pick%.pdf}.md
  [[ -f $n ]] && ${EDITOR:-nvim} $n
}

notes() {
  mkdir -p $LEARN/notes
  [[ -f $LEARN/notes/_template.typ ]] || ln -sf $HOME/dotfiles/learn/template.typ $LEARN/notes/_template.typ
  local t=$1
  if [[ -z $t ]]; then
    t=$(cd $LEARN/notes && ls -t *.typ 2>/dev/null | grep -v '^_' | sed 's/\.typ$//' | fzf --prompt 'note › ' --print-query | tail -1)
    [[ -z $t ]] && return
  fi
  local f=$LEARN/notes/$t.typ
  [[ -f $f ]] || print -r -- "#import \"_template.typ\": *
#show: note.with(title: \"${t//-/ }\")

= the question

#q[what am I trying to understand?]

= the idea

#plain[]
" > $f
  ${EDITOR:-nvim} $f
}

ex() {
  mkdir -p $LEARN/exercises
  local d=$1
  [[ -z $d ]] && d=$(cd $LEARN/exercises && ls -t 2>/dev/null | fzf --prompt 'exercise › ' --preview 'bat --color=always --style=plain {}/README.md 2>/dev/null')
  [[ -n $d ]] && cd $LEARN/exercises/$d && { [[ -r README.md ]] && bat --style=plain README.md; true; }
}

proofs() { cd $LEARN/proofs && ${EDITOR:-nvim} Proofs/Basic.lean; }

# My zsh configuration

Optimized for speed and simplicity: plain zsh, no framework, starts in about 0.1 s. Most aliases are for productivity, some are purely for fun.

| file | what |
|---|---|
| `aliases.zsh`, `functions.zsh` | aliases and small functions |
| `prompt.zsh` | the prompt: directory, git branch, mode, slow-command time, failed exit code. Uses the terminal's own colours |
| `plugins.zsh` | autosuggestions, syntax highlighting, fzf (ctrl+r / ctrl+t / alt+c), zoxide, completion menu |
| `modes.zsh` | `learn` / `work`, `ai`, and running several claude sessions in the background (`cw`, `crew`, `cs`, `cj`, `clog`, `cstop`, `crm`) |
| `study.zsh` | `paper`, `papers`, `notes`, `ex`, `proofs` |
| `keys.zsh` | `keys`: everything on one screen |

## Installation

`brew install zsh-autosuggestions zsh-syntax-highlighting fzf zoxide fd bat eza jq`, put the files in `~/.config/zsh`, and source them from `.zshrc`:

```zsh
for f in aliases functions plugins prompt modes study keys; do
  [[ -r ~/.config/zsh/$f.zsh ]] && source ~/.config/zsh/$f.zsh
done
```

# FS FUNCTIONS 
#
#

mkcd() {
    mkdir -p "$@" && cd "$_"
}

extract() {
    if [ -f $1 ]; then
        case $1 in
            *.tar.bz2)   tar xjf $1     ;;
            *.tar.gz)    tar xzf $1     ;;
            *.bz2)       bunzip2 $1     ;;
            *.rar)       unrar e $1     ;;
            *.gz)        gunzip $1      ;;
            *.tar)       tar xf $1      ;;
            *.tbz2)      tar xjf $1     ;;
            *.tgz)       tar xzf $1     ;;
            *.zip)       unzip $1       ;;
            *.Z)         uncompress $1  ;;
            *.7z)        7z x $1        ;;
            *)     echo "'$1' cannot be extracted via extract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

backup() {
    cp "$1" "$1.backup-$(date +%Y%m%d-%H%M%S)"
}

ff() {
    find . -type f -iname "*$1*"
}

# directories by name (named fdir so the real fd still works)
fdir() {
    find . -type d -iname "*$1*"
}

csv() {
    column -t -s, "$@" | less -S
}

count() {
    ls -1 "${1:-.}" | wc -l
}

sizeof() {
    if du -b /dev/null > /dev/null 2>&1; then
        local arg=-sbh
    else
        local arg=-sh
    fi
    if [[ -n "$@" ]]; then
        du $arg -- "$@"
    else
        du $arg .[^.]* ./*
    fi
}

# ===============================================================
# GIT FUNCTIONS

gcoe() {
    local prefix=""
    case "$1" in
        feat)    prefix="feat: " ;;
        fix)     prefix="fix: " ;;
        docs)    prefix="docs: " ;;
        style)   prefix="style: " ;;
        refactor) prefix="refactor: " ;;
        test)    prefix="test: " ;;
        chore)   prefix="chore: " ;;
        perf)    prefix="perf: " ;;
        *)       prefix="misc: " ;;
    esac
    shift
    git commit -m "$prefix$*"
}

fbr() {
    local branches branch
    branches=$(git branch --all | grep -v HEAD) &&
    branch=$(echo "$branches" |
             fzf-tmux -d $(( 2 + $(wc -l <<< "$branches") )) +m) &&
    git checkout $(echo "$branch" | sed "s/.* //" | sed "s#remotes/[^/]*/##")
}

gll() {
    git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --all
}


gclone() {
    git clone "$1" && cd "$(basename "$1" .git)"
}

# ===============================================================
# DOCKER FUNCTIONS

dsh() {
    docker exec -it "$1" /bin/bash || docker exec -it "$1" /bin/sh
}

dstopall() {
    docker stop $(docker ps -aq)
}

drmall() {
    docker rm $(docker ps -aq)
}

drmiall() {
    docker rmi $(docker images -q)
}

dclean() {
    docker system prune -af --volumes
}

# ===============================================================
# DEVELOPMENT FUNCTIONS


haskell-project() {
    stack new "$1"
    cd "$1"
}

rust-project() {
    cargo new "$1"
    cd "$1"
}
next-app() {
    npx create-next-app "$1" && cd "$1" && code .
}

pyproject() {
    mkdir -p "$1" && cd "$1"
    python3 -m venv venv
    source venv/bin/activate
    pip install "fastapi[standard]"
    touch main.py requirements.txt README.md .gitignore
    echo "venv/\n__pycache__/\n*.pyc\n.env" > .gitignore
    echo "# $1\n\nProject's readme here" > README.md
    echo "Python project '$1' created and virtual environment activated!"
}

killport() {
    lsof -ti :$1 | xargs kill -9
}

# ===============================================================
# SYSTEM FUNCTIONS

sysinfo() {
    echo "System Information:"
    echo "==================="
    echo "Hostname: $(hostname)"
    echo "OS: $(uname -s) $(uname -r)"
    echo "Kernel: $(uname -v)"
    echo "Architecture: $(uname -m)"
    echo "CPU: $(sysctl -n machdep.cpu.brand_string 2>/dev/null || lscpu | grep 'Model name' | cut -d ':' -f2 | xargs)"
    echo "Memory: $(free -h 2>/dev/null | awk '/^Mem:/ {print $2}' || sysctl -n hw.memsize | awk '{print $0/1073741824" GB"}')"
    echo "Uptime: $(uptime | cut -d ',' -f1)"
    echo "Load Average: $(uptime | grep -o 'load average.*')"
    echo "Disk Usage:"
    df -h | grep -E '^/dev/'
}

wttr() {
    local location="${1:-}"
    curl -H "Accept-Language: en" "wttr.in/${location}?m"
  } # this is mostly useless, but I'm a weather enthusiast

# ===============================================================
# NETWORK FUNCTIONS

testport() {
    nc -zv "$1" "$2"
}

allips() {
    ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}'
}

dnsinfo() {
    dig +short "$1"
    echo "---"
    nslookup "$1"
}

# ===============================================================
# PRODUCTIVITY FUNCTIONS

note() {
    local notes_dir="$HOME/notes"
    mkdir -p "$notes_dir"
    
    if [ $# -eq 0 ]; then
        ls -la "$notes_dir"
    else
        local note_file="$notes_dir/$(date +%Y%m%d)-$1.md"
        echo "# $1" > "$note_file"
        echo "Date: $(date)" >> "$note_file"
        echo "---" >> "$note_file"
        echo "" >> "$note_file"
        ${EDITOR:-vim} "$note_file"
    fi
}

todo() {
    local todo_file="$HOME/.todo.txt"
    
    case "$1" in
        add)
            shift
            echo "[ ] $*" >> "$todo_file"
            echo "Added: $*"
            ;;
        list|ls)
            if [ -f "$todo_file" ]; then
                cat -n "$todo_file"
            else
                echo "No todos found."
            fi
            ;;
        done)
            if [ -f "$todo_file" ]; then
                sed -i "" "${2}s/\[ \]/[x]/" "$todo_file"
                echo "Marked todo $2 as done"
            fi
            ;;
        clear)
            > "$todo_file"
            echo "All todos cleared"
            ;;
        *)
            echo "Usage: todo [add|list|done|clear]"
            ;;
    esac
}


# ===============================================================
# FZF POWERED FUNCTIONS

fzfp() {
    fzf --preview 'bat --style=numbers --color=always --line-range :500 {}'
}

fo() {
    local file
    file=$(fzf --preview 'bat --style=numbers --color=always {}' --preview-window=right:60%)
    [ -n "$file" ] && ${EDITOR:-vim} "$file"
}

fcd() {
    local dir
    dir=$(find ${1:-.} -path '*/\.*' -prune -o -type d -print 2> /dev/null | fzf +m)
    [ -n "$dir" ] && cd "$dir"
}

fkill() {
    local pid
    pid=$(ps -ef | sed 1d | fzf -m | awk '{print $2}')
    
    if [ "x$pid" != "x" ]; then
        echo $pid | xargs kill -${1:-9}
    fi
}

# ===============================================================
# HELPER FUNCTIONS

calc() {
    echo "$*" | bc -l
}

genpass() {
    local length="${1:-16}"
    openssl rand -base64 "$length" | tr -d '\n' | head -c "$length"
    echo
}

short() {
    curl -s "http://tinyurl.com/api-create.php?url=$1"
}


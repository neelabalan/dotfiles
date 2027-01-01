# environment and PATH setup (moved from .bash_profile)
# macOS-specific configuration
if [[ "$OSTYPE" == "darwin"* ]]; then
    PATH="/usr/local/bin:$PATH"
    export PATH=/opt/homebrew/bin:/usr/local/bin:/System/Cryptexes/App/usr/bin:/usr/bin:/bin:/usr/sbin:/sbin:/var/run/com.apple.security.cryptexd/codex.system/bootstrap/usr/local/bin:/var/run/com.apple.security.cryptexd/codex.system/bootstrap/usr/bin:/var/run/com.apple.security.cryptexd/codex.system/bootstrap/usr/appleinternal/bin:/Applications/kitty.app/Contents/MacOS
    export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
    export PATH=$HOME/.opencode/bin:$PATH

    # pnpm
    export PNPM_HOME="$HOME/Library/pnpm"
    case ":$PATH:" in
      *":$PNPM_HOME/bin:"*) ;;
      *) export PATH="$PNPM_HOME/bin:$PATH" ;;
    esac

    # eval "$(/opt/homebrew/bin/brew shellenv)"
fi

TOOLS_DIR="$HOME/code/neelabalan/tools"
for tool in qn gb px dnv pynb cleanup vivaldi_export; do
    [ -d "$TOOLS_DIR/$tool" ] && PATH="$PATH:$TOOLS_DIR/$tool"
done
[ -d "$TOOLS_DIR/sysprobe/target/release" ] && PATH="$PATH:$TOOLS_DIR/sysprobe/target/release"

export PATH="$PATH:$HOME/.local/bin:$HOME/.cargo/bin"

export BASH_SILENCE_DEPRECATION_WARNING=1
export CHEATCOLORS=true
export LIBVA_DRIVER_NAME=i965
export LS_COLORS="*.*=0:di=34"
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'
export VISUAL=vim
export EDITOR=vim

# secrets and tokens
if [ -f "$HOME/.secrets/gh_token" ]; then
    export GH_TOKEN=$(cat "$HOME/.secrets/gh_token")
fi

export NVM_DIR="$HOME/.nvm"

# lazy load NVM - only load when node/npm/nvm is actually used
lazyload_nvm() {
    unset -f node npm npx nvm
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
}

node() { lazyload_nvm; node "$@"; }
npm() { lazyload_nvm; npm "$@"; }
npx() { lazyload_nvm; npx "$@"; }
nvm() { lazyload_nvm; nvm "$@"; }

# set python path using uv if available (cached to avoid repeated calls)
if command -v uv &> /dev/null; then
    # cache the result to avoid running this expensive command every time
    if [ -z "$UV_PYTHON_PATHS_LOADED" ]; then
        for dir in $(uv python dir 2>/dev/null)/*/bin; do
            if [ -d "$dir" ]; then
                export PATH="$dir:$PATH"
            fi
        done
        export UV_PYTHON_PATHS_LOADED=1
    fi
fi

eval "$(starship init bash)"

set -o vi
set show-mode-in-prompt on
set editing-mode vi

bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'
bind '"\e[C": forward-char'
bind '"\e[D": backward-char'

complete -d cd
bind TAB:menu-complete

HISTCONTROL=ignoreboth
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=10000
HISTFILESIZE=5000

if [ -d ~/.bash_completion.d ]; then
  for file in ~/.bash_completion.d/*; do
    . $file
  done
fi

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

alias gc='git clone'
alias cls='printf "\033[2J\033[H\033[3J"'
alias r='ranger'
# alias pi='ipython3'
if command -v batcat &>/dev/null; then
    alias bat='batcat --theme TwoDark'
fi
if command -v fdfind &>/dev/null; then
    alias fd='fdfind'
fi
alias ll='eza -alF'
alias ls='eza'
alias svim='sudo vim'
alias clk='kitty -o font_size=20 -e tty-clock -s -c -C 4 -t -f %d-%m-%Y &'
alias pn='pnpm'
alias k='kubectl'
alias yz='yazi'
alias sbrc='source ~/.bashrc'
alias vbrc='vi ~/.bashrc'
if ! command -v open &>/dev/null; then
    open() { xdg-open "$@" 2>/dev/null || start "$@"; }
fi

# Function to search GitHub for a commit hash or pull requests
searchcommit() {
    local SEARCH_TYPE="commits"

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --pr)
                SEARCH_TYPE="pullrequests"
                shift
                ;;
            --cm)
                SEARCH_TYPE="commits"
                shift
                ;;
            *)
                COMMIT_HASH="$1"
                shift
                ;;
        esac
    done

    if [ -z "$COMMIT_HASH" ]; then
        echo "Usage: searchcommit [--pr|--cm] <commit-hash>"
        return 1
    fi

    local SEARCH_URL="https://github.com/search?q=${COMMIT_HASH}&type=${SEARCH_TYPE}"

    if command -v xdg-open > /dev/null; then
        # Linux
        xdg-open "$SEARCH_URL"
    elif command -v open > /dev/null; then
        # macOS
        open "$SEARCH_URL"
    else
        echo "Could not detect the command to open a browser."
        echo "Please copy and paste this URL into your browser: $SEARCH_URL"
        return 2
    fi
}
vman()
{
    if [ $# -eq 0 ]; then
        /usr/bin/man
    elif whatis $* ; then
        /usr/bin/man $* | col -b | vim -c 'set ft=man nomod nolist' -
    fi
}
alias man='vman'


if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

printcolor ()
{
	for i in {0..255}; do
   		printf "\x1b[38;5;${i}mcolour${i}\x1b[0m\n"
	done
}

unmapkey()
{
	xmodmap -e "keycode 23 = Tab"
	xmodmap -e "keycode 64 = Alt_L"
	xmodmap -e "keycode 37 = Control_L"
	xmodmap -e "keycode 66 = Caps_Lock"
}

title()
{
    ORIG=$PS1
    TITLE="\e]2;$@\a"
    PS1=${ORIG}${TITLE}
}

eval "$(fzf --bash)"

code () {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        VSCODE_CWD="$PWD" command open -n -b "com.microsoft.VSCode" --args $*
    else
        # Linux and other systems
        command code $*
    fi
}

pxcd() { cd "$(px ls | fzf)"; }

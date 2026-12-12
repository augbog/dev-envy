# Loaded from ~/.zshrc by dev-envy. Machine-specific settings belong in ~/.zshrc.

# Homebrew, if it isn't on PATH already
if (( ! $+commands[brew] )); then
  for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    [[ -x $_brew ]] && eval "$($_brew shellenv)" && break
  done
  unset _brew
fi

typeset -U path
path=("$HOME/.local/bin" $path)

# oh-my-zsh, if ~/.zshrc hasn't loaded it already
if (( ! $+functions[omz] )) && [[ -r $HOME/.oh-my-zsh/oh-my-zsh.sh ]]; then
  export ZSH="$HOME/.oh-my-zsh"
  ZSH_THEME="${ZSH_THEME:-robbyrussell}"
  (( $#plugins )) || plugins=(git)
  source "$ZSH/oh-my-zsh.sh"
fi

(( $+commands[mise] )) && eval "$(mise activate zsh)"
(( $+commands[pyenv] && ! $+functions[pyenv] )) && eval "$(pyenv init - zsh)"
(( $+commands[pyenv-virtualenv-init] )) && eval "$(pyenv virtualenv-init - zsh)"
(( $+commands[fzf] )) && [[ -t 0 ]] && source <(fzf --zsh)

# --- Git ---
# These replace some oh-my-zsh git aliases (gl, gd, gbd, grh, ...).
unalias gbd upm 2>/dev/null

alias gs='git status'
alias gb='git branch'
alias gcb='git checkout -b'
alias gcp='git cherry-pick'
alias gsl='git stash list'
alias gsa='git stash apply'
alias grh='git reset --hard'
alias grs='git reset --soft'
alias gd="git diff --color-words='[^[:space:]]|([[:alnum:]]|UTF_8_GUARD)+'"
alias gl="git log --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"
alias glola='git log --graph --decorate --pretty=oneline --abbrev-commit --all'
alias lg='git log --graph --full-history --all --color --pretty=format:"%x1b[31m%h%x09%x1b[32m%d%x1b[0m%x20%s"'
alias ghs='git rev-list --all | xargs git grep -F' # find a string in all history
alias git-fame='git shortlog -sne --all'
alias commit-files='git diff-tree --no-commit-id --name-status -r'
alias unapply-stash='git stash show -p "stash@{0}" | git apply -R'

# The repo's default branch: main, master, ...
default-branch() {
  local ref
  ref=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null) && { echo "${ref#origin/}"; return }
  git show-ref --verify --quiet refs/heads/main && echo main || echo master
}

# Rebase the current branch on the latest default branch
alias grom='git fetch origin && git rebase "origin/$(default-branch)"'

# Update the local default branch without leaving the current one
upm() {
  local main=$(default-branch)
  if [[ $(git branch --show-current) == $main ]]; then
    git pull --rebase origin "$main"
  else
    git fetch origin "$main:$main"
  fi
}

# Commits on a branch (default: current) that aren't on the default branch
gbd() { git log --oneline "$(default-branch)..${1:-HEAD}" }

# --- Directories ---
alias cd..='cd ..'
alias ..='cd ..'
alias .2='cd ../..'
alias .3='cd ../../..'
alias .4='cd ../../../..'
alias .5='cd ../../../../..'
alias .6='cd ../../../../../..'
alias .7='cd ../../../../../../..'
alias .8='cd ../../../../../../../..'

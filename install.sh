#!/usr/bin/env bash
# Sets up a Mac or Debian/Ubuntu machine. Safe to re-run.
#   curl -fsSL https://raw.githubusercontent.com/augbog/dev-envy/master/install.sh | bash
set -euo pipefail

REPO_URL="${DEV_ENVY_REPO:-https://github.com/augbog/dev-envy.git}"
REPO_DIR="${DEV_ENVY_DIR:-$HOME/.dev-envy}"
PYTHON_VERSION=3.14
WARNINGS=""

log()  { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; WARNINGS="$WARNINGS  - $*"$'\n'; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# Download fully before running, so a dropped connection can't run half a script.
# Usage: run_installer <url> <shell> [args...]
run_installer() {
  local url="$1" shell="$2" script
  shift 2
  script="$(curl -fsSL "$url")" || die "could not download $url"
  "$shell" -c "$script" "$shell" "$@" </dev/null
}

load_brew() {
  local brew
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    if [ -x "$brew" ]; then
      eval "$("$brew" shellenv)"
      return
    fi
  done
  return 1
}

# What has to exist before Homebrew does. On a Mac, Homebrew's installer handles it.
install_apt_packages() {
  local packages=(
    build-essential ca-certificates curl file git pkg-config procps zsh
    libatomic1 # Node
    # Building Python: https://github.com/pyenv/pyenv/wiki#suggested-build-environment
    libbz2-dev libffi-dev liblzma-dev libncurses-dev libreadline-dev
    libsqlite3-dev libssl-dev libzstd-dev tk-dev xz-utils zlib1g-dev
  )
  have apt-get || die "only Debian/Ubuntu (apt) is supported on Linux for now"
  if ! dpkg -s "${packages[@]}" >/dev/null 2>&1; then
    log "Installing system packages"
    sudo apt-get update -qq
    sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${packages[@]}"
  fi
}

install_homebrew() {
  if ! load_brew; then
    log "Installing Homebrew"
    sudo -v || die "Homebrew needs an administrator account"
    NONINTERACTIVE=1 run_installer https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh /bin/bash
    load_brew || die "Homebrew did not install correctly"
  fi
}

# Use the checkout this script lives in, or clone one when piped from curl.
fetch_repo() {
  local here
  if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    if [ -f "$here/Brewfile" ]; then
      REPO_DIR="$here"
      return
    fi
  fi
  if [ -d "$REPO_DIR/.git" ]; then
    log "Updating $REPO_DIR"
    git -C "$REPO_DIR" pull --ff-only --quiet || warn "could not update $REPO_DIR; using it as it is"
  else
    log "Cloning dev-envy to $REPO_DIR"
    git clone --quiet "$REPO_URL" "$REPO_DIR"
  fi
}

install_shell() {
  local zshrc="${ZDOTDIR:-$HOME}/.zshrc" line login_shell user
  if [ ! -d "$HOME/.oh-my-zsh" ]; then
    log "Installing oh-my-zsh"
    KEEP_ZSHRC=yes run_installer https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh sh --unattended
  fi

  line="source \"$REPO_DIR/config/zshrc.zsh\" # dev-envy"
  if ! grep -qF "$line" "$zshrc" 2>/dev/null; then
    log "Loading dev-envy from $zshrc"
    printf '\n%s\n' "$line" >>"$zshrc"
  fi

  if [ "$(uname -s)" = Linux ]; then
    user="$(id -un)"
    login_shell="$(getent passwd "$user" | cut -d: -f7)"
    if [ "${login_shell##*/}" != zsh ]; then
      log "Making zsh the default shell"
      sudo chsh -s "$(command -v zsh)" "$user" || warn "could not change your default shell; run: chsh -s $(command -v zsh)"
    fi
  fi
}

install_brewfile() {
  log "Installing everything in the Brewfile"
  brew bundle install --no-upgrade --file="$REPO_DIR/Brewfile" </dev/null
}

install_node() {
  local conf="${XDG_CONFIG_HOME:-$HOME/.config}/mise/conf.d"
  mkdir -p "$conf"
  ln -sfn "$REPO_DIR/config/mise.toml" "$conf/dev-envy.toml"
  log "Installing Node"
  mise install --yes
}

install_python() {
  # Leave an existing pyenv setup alone
  [ "$(pyenv global)" = system ] || return 0
  log "Building Python $PYTHON_VERSION (takes a few minutes)"
  if [ "$(uname -s)" = Linux ]; then
    # Hide Homebrew, or the build mixes its OpenSSL with the system's and fails
    PATH=/usr/bin:/bin "$(command -v pyenv)" install --skip-existing "$PYTHON_VERSION"
  else
    pyenv install --skip-existing "$PYTHON_VERSION"
  fi
  pyenv global "$PYTHON_VERSION"
}

# Usage: add_plugin <agent> <install verb> <plugin@marketplace> <git url>
# HTTPS URLs, because a new machine has no GitHub SSH key yet.
add_plugin() {
  local agent="$1" verb="$2" plugin="$3" url="$4"
  "$agent" plugin marketplace add "$url" </dev/null || true # may already be added
  "$agent" plugin "$verb" "$plugin" </dev/null || warn "could not install $plugin for $agent"
}

install_skills() {
  local addy=https://github.com/addyosmani/agent-skills.git
  local ponytail=https://github.com/DietrichGebert/ponytail.git
  log "Installing agent skills"
  add_plugin claude install agent-skills@addy-agent-skills "$addy"
  add_plugin claude install ponytail@ponytail "$ponytail"
  add_plugin codex add agent-skills@agent-skills "$addy"
  add_plugin codex add ponytail@ponytail "$ponytail"
}

main() {
  [ "$(id -u)" -ne 0 ] || die "run this as your normal user, without sudo; it asks for your password if it needs it"
  export PATH="$HOME/.local/bin:$PATH"
  case "$(uname -s)" in
    Darwin) ;;
    Linux) install_apt_packages ;;
    *) die "unsupported OS: $(uname -s)" ;;
  esac
  install_homebrew
  fetch_repo
  cd "$HOME" # so a project's own version files aren't picked up
  install_shell
  install_brewfile
  install_node
  install_python
  install_skills

  if [ -n "$WARNINGS" ]; then
    printf '\nFinished with warnings:\n%s' "$WARNINGS" >&2
    exit 1
  fi
  log "Done. Open a new terminal, then:"
  cat <<'NEXT'
  gh auth login     sign in to GitHub
  claude            sign in to Claude Code
  codex             sign in to Codex, then run /hooks and trust Ponytail's hooks
NEXT
}

main "$@"

# Everything Homebrew can install, on Mac and Linux.

# CLI tools
brew "fd"
brew "fzf"
brew "gh"
brew "jq" if OS.linux? # macOS ships with jq
brew "ripgrep"

# Node versions (see config/mise.toml)
brew "mise"

# Python versions and virtualenvs
brew "pyenv"
brew "pyenv-virtualenv"
if OS.mac? # libraries pyenv needs to build Python; install.sh uses apt for these on Linux
  brew "tcl-tk"
  brew "xz"
  brew "zstd"
end

# Keeps agent terminals running in the background, and shows which need you
brew "herdr"

# AI agents, unless their own installers already put them in ~/.local/bin
cask "claude-code" unless File.exist?(File.expand_path("~/.local/bin/claude"))
cask "codex" unless File.exist?(File.expand_path("~/.local/bin/codex"))

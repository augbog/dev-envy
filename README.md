# dev-envy

Sets up a Mac or Debian/Ubuntu machine for development with one command:

```bash
curl -fsSL https://raw.githubusercontent.com/augbog/dev-envy/master/install.sh | bash
```

Nearly everything comes from [Homebrew](https://brew.sh), on both systems. It's safe to re-run, and skips what's already installed. Don't run it with `sudo`; it asks for your password if it needs it.

## What you get

| | |
|---|---|
| Shell | zsh, [oh-my-zsh](https://ohmyz.sh), git and directory aliases |
| Node | Node LTS with npm, switched per project by [mise](https://mise.jdx.dev) |
| Python | Python 3.14 with pip, with versions and virtualenvs managed by [pyenv](https://github.com/pyenv/pyenv) |
| CLI tools | `gh`, `jq`, `rg`, `fd`, `fzf` |
| AI agents | [Claude Code](https://code.claude.com/docs), [Codex](https://github.com/openai/codex) |
| Agent terminals | [herdr](https://herdr.dev) |
| Skills, for both agents | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills), [ponytail](https://github.com/DietrichGebert/ponytail) |

## Afterwards

Open a new terminal, then:

1. `gh auth login`
2. `claude`, and sign in
3. `codex`, and sign in. Then run `/hooks` and trust Ponytail's hooks.

## Changing things

The script clones this repo to `~/.dev-envy` and links to the files there.

- **Tools:** [`Brewfile`](Brewfile). Update them all with `brew upgrade`, including Claude Code and Codex.
- **Default Node version:** [`config/mise.toml`](config/mise.toml)
- **Shell and aliases:** [`config/zshrc.zsh`](config/zshrc.zsh), loaded by one line at the end of `~/.zshrc`
- **Default Python version and agent skills:** [`install.sh`](install.sh)

## Per project

```bash
mise use node@24                  # pin Node; existing .nvmrc files work too
pyenv virtualenv 3.14 my-project  # create a virtualenv
pyenv local my-project            # activate it whenever you're in this folder
```

Only actively maintained tools belong here. Volta, for example, is [unmaintained](https://github.com/volta-cli/volta/issues/2080), so this uses mise.

## Testing

`test/verify.zsh` checks an installed machine. CI runs the install twice on Ubuntu and macOS, then verifies it.

## Roadmap

- [x] CLI setup
- [ ] Git config and other dotfiles
- [ ] Editor setup
- [ ] React app template

`.bash_profile`, `.gitconfig`, `.vimrc` and `vscode-settings.json` are from the old setup. The script doesn't use them.

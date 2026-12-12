#!/usr/bin/env -S zsh -i
# Run after install.sh. Checks what a new interactive shell sees.
fail=0
brewfile=${0:A:h:h}/Brewfile
check() { if eval "$2" >/dev/null 2>&1; then echo "ok    $1"; else echo "FAIL  $1"; fail=1; fi }

for c in git brew mise node npm pyenv python3 pip3 gh jq rg fd fzf claude codex herdr; do
  check "$c runs" "$c --version"
done
check "node comes from mise"   '[[ $(whence -p node) == *mise* ]]'
check "python comes from pyenv" '[[ $(whence -p python3) == *pyenv* ]]'
check "python was built with all its modules" 'python3 -c "import bz2, ctypes, lzma, readline, sqlite3, ssl, tkinter, zlib"'
check "pyenv can create a virtualenv" 'pyenv virtualenv dev-envy-test && pyenv virtualenv-delete -f dev-envy-test'
check "everything in the Brewfile is installed" 'brew bundle check --no-upgrade --file=$brewfile'
check "oh-my-zsh is loaded"    '(( $+functions[omz] ))'
check "git aliases are loaded" '[[ $(whence gl) == "git log"* ]] && (( $+functions[gbd] ))'
check "zshrc has one dev-envy line" '[[ $(grep -c "# dev-envy" ~/.zshrc) == 1 ]]'
for a in claude codex; do
  for p in agent-skills ponytail; do
    check "$a has $p" "$a plugin list | grep -q $p@"
  done
done
exit $fail

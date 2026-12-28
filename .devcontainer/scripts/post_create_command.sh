#!/bin/bash
scripts_path="$(dirname "$(readlink -f "$0")")"

# asdf shims (python, pip, npm): ~/.zshrc is not read by these scripts
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"

"$scripts_path/config_ssh_key.sh"
"$scripts_path/install_terminal_theme.sh"

./Taskfile setup

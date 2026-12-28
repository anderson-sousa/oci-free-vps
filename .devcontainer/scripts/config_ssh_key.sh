# #!/bin/bash

echo "Configuring SSH key..."
sudo install -d -m 700 -o "$(id -u)" -g "$(id -g)" "$HOME/.ssh"
if [ -e "$HOME/.ssh/known_hosts" ]; then
  sudo chown "$(id -u):$(id -g)" "$HOME/.ssh/known_hosts"
  chmod 600 "$HOME/.ssh/known_hosts"
fi
echo $'\neval "$(ssh-agent -s)" &>/dev/null' >>~/.zshrc
echo $'\nssh-add -q ~/.ssh/github' >>~/.zshrc
# sudo ln -snf "/workspaces/homelab/src/v2/.ssh/known_hosts" "$HOME/.ssh/known_hosts"
echo "SSH key configured."

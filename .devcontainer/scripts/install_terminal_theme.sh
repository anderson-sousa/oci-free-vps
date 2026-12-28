#!/bin/bash

FONT_NAME="JetBrainsMono"

echo "Instalando fontes..."
mkdir -p ~/.local/share/fonts &&
  curl -fLo "${HOME}/.local/share/fonts/${FONT_NAME}.zip" "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/${FONT_NAME}.zip" &&
  unzip -oq $HOME/.local/share/fonts/$FONT_NAME.zip -d $HOME/.local/share/fonts &&
  find $HOME/.local/share/fonts/* -not -name "*.ttf" -delete

echo "Instalando temas..."
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k

cp "$(dirname "$(readlink -f "$0")")/../.p10k.zsh" "$HOME/.p10k.zsh"

{
  printf '%s\n' '# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.' '# Initialization code that may require console input (password prompts, [y/n]' '# confirmations, etc.) must go above this block; everything else may go below.' 'if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then' '  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"' 'fi' ''
  cat ~/.zshrc
} >~/.zshrc.new && mv ~/.zshrc.new ~/.zshrc

sed -i '/^ZSH_THEME/c\ZSH_THEME="powerlevel10k/powerlevel10k"' ~/.zshrc

echo '' >>~/.zshrc
echo '# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.' >>~/.zshrc
echo '[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh' >>~/.zshrc

echo '' >>~/.zshrc
echo 'export EDITOR="nvim"' >>~/.zshrc
echo 'export VISUAL="nvim"' >>~/.zshrc

# Ripgrep for FZF
if type rg &> /dev/null
then
  export FZF_DEFAULT_COMMAND='rg --files --hidden --smart-case --glob "!.git/*"'
else
  echo "You might want to install rg for quick search"
  echo "$ brew install ripgrep"
fi

# Zoxide for fast-jump to directories
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
else
  echo "zoxide manquant (quick-jump) :"
  if (( $+commands[port] )); then
    echo "$ sudo port install zoxide"
  else
    echo "$ brew install zoxide"
  fi
fi

# ASDF
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"

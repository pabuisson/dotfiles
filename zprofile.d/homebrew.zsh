# PATH: changes specific to my homebrew-powered machines
# Mostly my daily work machine

# brew shellenv sets PATH, MANPATH, HOMEBREW_PREFIX etc. to the correct value
# which avoids manually adding these paths to $PATH
for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [[ -x $brew ]] && { eval "$($brew shellenv)"; break }
done

# postgresql@xx is keg-only:
# Homebrew does not automatically link postgresql@18 in bin
[[ -d $HOMEBREW_PREFIX/opt/postgresql@18/bin ]] && path=($HOMEBREW_PREFIX/opt/postgresql@18/bin $path)#

# ---- PATH ----

# Removes duplicates from PATH. Avoids accumulating identical
# entries when starting sub-shells, for instance.
typeset -U path

# Reel repository directory, by resolving the zprofile symbolic link
_zp=${${(%):-%x}:A:h}/zprofile.d

source $_zp/common.zsh

case $OSTYPE in
  darwin*)
    [[ -x /opt/homebrew/bin/brew ]] && source $_zp/homebrew.zsh
    [[ -x /opt/local/bin/port ]]    && source $_zp/macports.zsh
    ;;
  linux*)
    source $_zp/linux.zsh
    ;;
esac

# NOTE: not used for now, but may be useful, same logic as not-commited .workrc
# [[ -r ~/.zprofile.local ]] && source ~/.zprofile.local

# ASDF
_asdf_data=${ASDF_DATA_DIR:-$HOME/.asdf}
[[ -d $_asdf_data/shims ]] && path=($_asdf_data/shims $path)
unset _asdf_data


unset _zp

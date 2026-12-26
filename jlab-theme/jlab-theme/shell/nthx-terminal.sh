# Everforest Dark Medium ANSI palette for JupyterLab's terminal (OSC 4).
#
# JupyterLab's terminal theme only follows the page for foreground, background,
# cursor and selection; the 16 ANSI colours cannot be changed from CSS or settings.
# This snippet sets them through xterm.js's escape-sequence interface instead.
#
# Add to ~/.zshrc or ~/.bashrc (it only runs inside JupyterLab terminals):
#     source ~/.jupyter/nthx-terminal.sh

if [ -n "${PYXTERM_DIMENSIONS-}" ]; then
  _nthx_palette() {
    # index:colour — matches winThemeEverForest.json
    printf '\033]4;0;#475258\033\\\033]4;1;#E67E80\033\\\033]4;2;#A7C080\033\\\033]4;3;#DBBC7F\033\\'
    printf '\033]4;4;#7FBBB3\033\\\033]4;5;#D699B6\033\\\033]4;6;#83C092\033\\\033]4;7;#D3C6AA\033\\'
    printf '\033]4;8;#56635F\033\\\033]4;9;#E67E80\033\\\033]4;10;#A7C080\033\\\033]4;11;#DBBC7F\033\\'
    printf '\033]4;12;#7FBBB3\033\\\033]4;13;#D699B6\033\\\033]4;14;#83C092\033\\\033]4;15;#E0D2B2\033\\'
  }
  _nthx_palette
  # Re-apply on every prompt so the palette survives page reloads / buffer replay.
  if [ -n "${ZSH_VERSION-}" ]; then
    autoload -Uz add-zsh-hook 2>/dev/null && add-zsh-hook precmd _nthx_palette
  elif [ -n "${BASH_VERSION-}" ]; then
    PROMPT_COMMAND="_nthx_palette${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
  fi
fi

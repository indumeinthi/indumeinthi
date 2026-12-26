#!/usr/bin/env bash
# WSL Ubuntu dev setup. Run as your normal user: bash setup.sh
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
  echo "Run as your normal user, not root." >&2
  exit 1
fi

# --- System packages (C, C++) ---
sudo apt update && sudo apt upgrade -y
sudo apt install -y build-essential clang clangd cmake gdb git curl wget unzip zip file procps pkg-config zsh

# --- Homebrew (fresh tool versions) ---
if [ ! -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

brew install neovim tree-sitter-cli go zig zls fnm uv \
  starship zellij yazi lazygit git-delta gh \
  eza bat fd ripgrep fzf zoxide btop fastfetch jq tldr \
  zsh-autosuggestions zsh-syntax-highlighting

# --- Rust ---
if [ ! -x "$HOME/.cargo/bin/rustup" ]; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
fi
"$HOME/.cargo/bin/rustup" component add rust-analyzer clippy rustfmt rust-src

# --- Node + TypeScript ---
eval "$(fnm env --shell bash)"
fnm install --lts
fnm default lts-latest
fnm use lts-latest
npm install -g typescript tsx

# --- Neovim (LazyVim) ---
if [ ! -d "$HOME/.config/nvim" ]; then
  git clone https://github.com/LazyVim/starter "$HOME/.config/nvim"
  rm -rf "$HOME/.config/nvim/.git"
  for lang in rust go typescript clangd zig python; do
    sed -i "/import = \"lazyvim.plugins\" },/a\\    { import = \"lazyvim.plugins.extras.lang.$lang\" }," \
      "$HOME/.config/nvim/lua/config/lazy.lua"
  done
fi

# --- Shell ---
if ! grep -q "# >>> dev-setup" "$HOME/.zshrc" 2>/dev/null; then
cat >> "$HOME/.zshrc" <<'EOF'
# >>> dev-setup
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
export PATH="$HOME/.cargo/bin:$HOME/go/bin:$PATH"
export EDITOR=nvim

HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_dups
autoload -Uz compinit && compinit

eval "$(fnm env --use-on-cd --shell zsh)"
eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
source <(fzf --zsh)
source "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --git'
alias cat='bat --paging=never'
alias v='nvim'
alias lg='lazygit'
alias lab='cd ~/ai && uv run jupyter lab --no-browser'

source "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
# <<< dev-setup
EOF
fi

mkdir -p "$HOME/.config"
[ -f "$HOME/.config/starship.toml" ] || starship preset catppuccin-powerline -o "$HOME/.config/starship.toml"

# --- Local AI/ML (several GB download) ---
if [ ! -d "$HOME/ai" ]; then
  uv init "$HOME/ai"
fi
(cd "$HOME/ai" && uv add jupyterlab numpy pandas matplotlib scikit-learn torch torchvision)
(cd "$HOME/ai" && uv run python -c "import torch; print('GPU available:', torch.cuda.is_available())")

sudo chsh -s "$(command -v zsh)" "$USER"
echo "Done. Close the terminal and reopen it."

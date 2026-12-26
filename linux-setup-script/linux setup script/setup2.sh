#!/usr/bin/env bash
# Repair the WSL Ubuntu development environment from the supplied setup.
# Run as your normal user: bash repair-dev-setup.sh
# Safe to re-run: installed packages are skipped and existing user configs are preserved.

set -uo pipefail

if [[ "$(id -u)" -eq 0 ]]; then
  echo "ERROR: Run this script as your normal user, not root." >&2
  exit 1
fi

USER_NAME="$(id -un)"
HOME_DIR="$HOME"
FAILURES=0
WARNINGS=0
SUCCESSES=0

mkdir -p "$HOME_DIR/.cache"
LOG_FILE="$HOME_DIR/.cache/dev-setup-repair-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$LOG_FILE") 2>&1

ok() {
  printf '\033[0;32m[OK]\033[0m %s\n' "$1"
  SUCCESSES=$((SUCCESSES + 1))
}

fail() {
  printf '\033[0;31m[FAIL]\033[0m %s\n' "$1"
  FAILURES=$((FAILURES + 1))
}

warn() {
  printf '\033[0;33m[WARN]\033[0m %s\n' "$1"
  WARNINGS=$((WARNINGS + 1))
}

section() {
  printf '\n\033[1;34m========== %s ==========\033[0m\n' "$1"
}

run_step() {
  local description="$1"
  shift
  printf '\n-- %s\n' "$description"
  if "$@"; then
    ok "$description"
    return 0
  else
    fail "$description"
    return 1
  fi
}

ensure_line() {
  local file="$1"
  local line="$2"
  mkdir -p "$(dirname "$file")"
  touch "$file"
  if ! grep -Fqx -- "$line" "$file"; then
    printf '\n%s\n' "$line" >> "$file"
  fi
}

printf 'WSL Ubuntu Development Environment Repair\n'
printf 'User: %s\nHome: %s\nDate: %s\nLog: %s\n' \
  "$USER_NAME" "$HOME_DIR" "$(date)" "$LOG_FILE"
printf '\nThis script installs missing tools and configures the environment.\n'
printf 'It does not remove existing projects or overwrite an existing Neovim config.\n'

# Ask for sudo once up front. Homebrew itself must NOT be run with sudo.
if ! command -v sudo >/dev/null 2>&1; then
  echo "ERROR: sudo is required to install Ubuntu packages and change the login shell." >&2
  exit 1
fi
if ! sudo -v; then
  echo "ERROR: Could not obtain sudo access. Nothing else was changed." >&2
  exit 1
fi

# -----------------------------------------------------------------------------
# 1. Ubuntu dependencies required by Homebrew and Python tooling
# -----------------------------------------------------------------------------
section "UBUNTU DEPENDENCIES"

if run_step "Refresh APT package indexes" sudo apt-get update; then :; fi
APT_DEPS=(
  build-essential ca-certificates curl file git procps zsh unzip zip pkg-config
  passwd xz-utils python3 python3-venv python3-dev
  libffi-dev libssl-dev libbz2-dev libreadline-dev libsqlite3-dev liblzma-dev tk-dev
)
if run_step "Install Ubuntu build and runtime dependencies" sudo apt-get install -y --no-install-recommends "${APT_DEPS[@]}"; then :; fi

# -----------------------------------------------------------------------------
# 2. Homebrew
# -----------------------------------------------------------------------------
section "HOMEBREW"

BREW_BIN=""
for candidate in \
  "/home/linuxbrew/.linuxbrew/bin/brew" \
  "$HOME_DIR/.linuxbrew/bin/brew" \
  "/linuxbrew/.linuxbrew/bin/brew"; do
  if [[ -x "$candidate" ]]; then
    BREW_BIN="$candidate"
    break
  fi
done

if [[ -z "$BREW_BIN" ]]; then
  printf '%s\n' "Homebrew was not found; running its official Linux installer."
  if curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh | NONINTERACTIVE=1 /bin/bash; then
    for candidate in \
      "/home/linuxbrew/.linuxbrew/bin/brew" \
      "$HOME_DIR/.linuxbrew/bin/brew"; do
      if [[ -x "$candidate" ]]; then
        BREW_BIN="$candidate"
        break
      fi
    done
  fi
fi

if [[ -n "$BREW_BIN" ]]; then
  if eval "$("$BREW_BIN" shellenv bash)"; then
    BREW_PREFIX="$("$BREW_BIN" --prefix 2>/dev/null || true)"
    ok "Homebrew available at $BREW_BIN (prefix: $BREW_PREFIX)"
    if [[ ! -w "$BREW_PREFIX" ]]; then
      warn "Homebrew prefix is not writable by $USER_NAME. Do not run brew with sudo; fix prefix ownership before continuing."
    fi
    if run_step "Update Homebrew metadata" "$BREW_BIN" update; then :; fi

    # Install one formula at a time so one failed formula does not stop the rest.
    BREW_FORMULAE=(
      neovim tree-sitter-cli go zig zls fnm uv
      starship zellij yazi lazygit git-delta gh
      eza bat fd ripgrep fzf zoxide btop fastfetch jq tldr
      zsh-autosuggestions zsh-syntax-highlighting
    )

    for formula in "${BREW_FORMULAE[@]}"; do
      if "$BREW_BIN" list --formula --versions "$formula" >/dev/null 2>&1; then
        ok "Homebrew already installed: $formula"
      else
        printf '\n-- Installing Homebrew formula: %s\n' "$formula"
        if "$BREW_BIN" install "$formula"; then
          ok "Installed Homebrew formula: $formula"
        else
          fail "Could not install Homebrew formula: $formula"
        fi
      fi
    done
  else
    fail "Could not initialize Homebrew shell environment"
    BREW_PREFIX=""
  fi
else
  fail "Homebrew could not be installed or located"
  BREW_PREFIX=""
fi

# Refresh PATH for this process after installing Homebrew.
if [[ -n "${BREW_BIN:-}" && -x "$BREW_BIN" ]]; then
  eval "$("$BREW_BIN" shellenv bash)" || true
fi
export PATH="$HOME_DIR/.cargo/bin:$HOME_DIR/.local/bin:$HOME_DIR/go/bin:$PATH"

# -----------------------------------------------------------------------------
# 3. Rust toolchain and components
# -----------------------------------------------------------------------------
section "RUST TOOLCHAIN"

if [[ ! -x "$HOME_DIR/.cargo/bin/rustup" ]]; then
  printf '%s\n' "Installing Rust using the official rustup installer."
  if curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y; then
    ok "Rustup installer completed"
  else
    fail "Rustup installation failed"
  fi
else
  ok "Rustup is already installed"
fi

if [[ -x "$HOME_DIR/.cargo/bin/rustup" ]]; then
  # shellcheck disable=SC1091
  [[ -f "$HOME_DIR/.cargo/env" ]] && source "$HOME_DIR/.cargo/env"
  if run_step "Select the stable Rust toolchain" "$HOME_DIR/.cargo/bin/rustup" default stable; then :; fi
  if run_step "Install Rust components (rust-analyzer, clippy, rustfmt, rust-src)" \
    "$HOME_DIR/.cargo/bin/rustup" component add rust-analyzer clippy rustfmt rust-src; then :; fi
else
  fail "Rustup executable is still missing"
fi

# -----------------------------------------------------------------------------
# 4. Node.js through fnm, plus global TypeScript tools
# -----------------------------------------------------------------------------
section "NODE.JS AND TYPESCRIPT"

if command -v fnm >/dev/null 2>&1; then
  eval "$(fnm env --shell bash 2>/dev/null)" || true
  if run_step "Install the latest Node.js LTS using fnm" fnm install --lts; then
    if run_step "Set Node.js LTS as fnm default" fnm default lts-latest; then :; fi
    eval "$(fnm env --shell bash 2>/dev/null)" || true
    if run_step "Activate Node.js LTS in this session" fnm use lts-latest; then :; fi
    if command -v npm >/dev/null 2>&1; then
      if run_step "Install global TypeScript and tsx" npm install --global typescript tsx; then :; fi
    else
      fail "npm is not available after installing Node.js LTS"
    fi
  fi
else
  fail "fnm is not available; check the Homebrew installation above"
fi

# -----------------------------------------------------------------------------
# 5. LazyVim starter and language extras
# -----------------------------------------------------------------------------
section "NEOVIM AND LAZYVIM"

NVIM_DIR="$HOME_DIR/.config/nvim"
LAZY_CONFIG="$NVIM_DIR/lua/config/lazy.lua"

if [[ ! -d "$NVIM_DIR" ]]; then
  mkdir -p "$(dirname "$NVIM_DIR")"
  if run_step "Clone the official LazyVim starter" git clone --filter=blob:none https://github.com/LazyVim/starter "$NVIM_DIR"; then
    # The starter is intended to become the user's own config, not a fork of its template repo.
    rm -rf "$NVIM_DIR/.git"
  fi
elif [[ -f "$NVIM_DIR/init.lua" && -f "$LAZY_CONFIG" ]]; then
  ok "Existing Neovim configuration found; preserving it"
else
  warn "A Neovim config directory already exists but does not look like the LazyVim starter. It was not overwritten."
fi

if [[ -f "$LAZY_CONFIG" ]]; then
  if python3 - "$LAZY_CONFIG" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
text = path.read_text()
needle = '{ "LazyVim/LazyVim", import = "lazyvim.plugins" },'
extras = ["rust", "go", "typescript", "clangd", "zig", "python"]
missing = [name for name in extras if f'lazyvim.plugins.extras.lang.{name}' not in text]
if missing:
    if needle not in text:
        print("Could not find the LazyVim import line; leaving the config unchanged.")
        sys.exit(1)
    additions = "\n".join(
        f'    {{ import = "lazyvim.plugins.extras.lang.{name}" }},'
        for name in missing
    )
    text = text.replace(needle, needle + "\n" + additions, 1)
    path.write_text(text)
print("LazyVim language extras are configured.")
PY
  then
    ok "Configured LazyVim language extras"
  else
    fail "Could not configure LazyVim language extras"
  fi
else
  warn "LazyVim lazy.lua is absent; language extras were not configured"
fi

if command -v nvim >/dev/null 2>&1 && [[ -f "$LAZY_CONFIG" ]]; then
  if command -v timeout >/dev/null 2>&1; then
    if run_step "Download/synchronize LazyVim plugins (up to 20 minutes)" timeout 20m nvim --headless '+Lazy! sync' +qa; then :; fi
  else
    if run_step "Download/synchronize LazyVim plugins" nvim --headless '+Lazy! sync' +qa; then :; fi
  fi
else
  warn "Neovim is not installed or LazyVim config is missing; plugin synchronization was skipped"
fi

# -----------------------------------------------------------------------------
# 6. Starship prompt configuration
# -----------------------------------------------------------------------------
section "STARSHIP"

if command -v starship >/dev/null 2>&1; then
  mkdir -p "$HOME_DIR/.config"
  STARSHIP_CONFIG="$HOME_DIR/.config/starship.toml"
  if [[ ! -f "$STARSHIP_CONFIG" ]]; then
    if starship preset catppuccin-powerline -o "$STARSHIP_CONFIG"; then
      ok "Created Catppuccin Powerline Starship preset"
    else
      printf '# Starship configuration; defaults are active.\n' > "$STARSHIP_CONFIG"
      warn "Could not generate the Catppuccin preset; wrote a minimal valid config instead"
    fi
  else
    ok "Existing Starship config preserved"
  fi
else
  fail "Starship command is not available"
fi

# -----------------------------------------------------------------------------
# 7. Shell startup configuration
# -----------------------------------------------------------------------------
section "SHELL CONFIGURATION"

# Ensure Homebrew and Rust are also available in future Bash sessions.
if [[ -n "${BREW_BIN:-}" ]]; then
  ensure_line "$HOME_DIR/.bashrc" "eval \"\$(\"$BREW_BIN\" shellenv bash)\""
  ensure_line "$HOME_DIR/.profile" "eval \"\$(\"$BREW_BIN\" shellenv bash)\""
fi
ensure_line "$HOME_DIR/.bashrc" 'export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$HOME/go/bin:$PATH"'
ensure_line "$HOME_DIR/.bashrc" 'if command -v fnm >/dev/null 2>&1; then eval "$(fnm env --use-on-cd --shell bash)"; fi'
ensure_line "$HOME_DIR/.profile" 'export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$HOME/go/bin:$PATH"'

mkdir -p "$HOME_DIR/.config/zsh"
ZSH_SETUP="$HOME_DIR/.config/zsh/dev-setup.zsh"
cat > "$ZSH_SETUP" <<'ZSH_CONFIG'
# Managed development environment configuration.
if [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh)"
elif [[ -x "$HOME/.linuxbrew/bin/brew" ]]; then
  eval "$("$HOME/.linuxbrew/bin/brew" shellenv zsh)"
fi

export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$HOME/go/bin:$PATH"
export EDITOR=nvim
export VISUAL=nvim

HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_dups
autoload -Uz compinit && compinit

if command -v fnm >/dev/null 2>&1; then
  eval "$(fnm env --use-on-cd --shell zsh)"
fi
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi

if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -la --icons --git'
fi
if command -v bat >/dev/null 2>&1; then
  alias cat='bat --paging=never'
fi
alias v='nvim'
alias lg='lazygit'
alias lab='cd ~/ai && uv run jupyter lab --no-browser'

if command -v brew >/dev/null 2>&1; then
  ZSH_BREW_PREFIX="$(brew --prefix)"
  [[ -r "$ZSH_BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
    source "$ZSH_BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
  # Load syntax highlighting last so it can highlight commands/widgets from other plugins.
  [[ -r "$ZSH_BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && \
    source "$ZSH_BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
ZSH_CONFIG
ok "Wrote managed Zsh configuration: $ZSH_SETUP"

ZSHRC="$HOME_DIR/.zshrc"
touch "$ZSHRC"
ZSH_SOURCE_LINE='source "$HOME/.config/zsh/dev-setup.zsh"'
if ! grep -Fqx -- "$ZSH_SOURCE_LINE" "$ZSHRC"; then
  printf '\n# Load managed development environment settings\n%s\n' "$ZSH_SOURCE_LINE" >> "$ZSHRC"
fi
ok "Connected managed config from ~/.zshrc"

if command -v zsh >/dev/null 2>&1; then
  if zsh -n "$ZSH_SETUP" && zsh -n "$ZSHRC"; then
    ok "Zsh configuration syntax check passed"
  else
    fail "Zsh configuration syntax check failed"
  fi

  ZSH_PATH="$(command -v zsh)"
  CURRENT_LOGIN_SHELL="$(getent passwd "$USER_NAME" | cut -d: -f7 || true)"
  if [[ "$CURRENT_LOGIN_SHELL" == "$ZSH_PATH" ]]; then
    ok "Zsh is already the default login shell"
  else
    if run_step "Set Zsh as the default login shell" sudo chsh -s "$ZSH_PATH" "$USER_NAME"; then :; fi
  fi
else
  fail "Zsh executable is missing; default shell was not changed"
fi

# -----------------------------------------------------------------------------
# 8. Python AI/ML project via uv
# -----------------------------------------------------------------------------
section "PYTHON AI/ML ENVIRONMENT"

AI_DIR="$HOME_DIR/ai"
mkdir -p "$AI_DIR"

if command -v uv >/dev/null 2>&1; then
  if [[ ! -f "$AI_DIR/pyproject.toml" ]]; then
    if (cd "$AI_DIR" && uv init --bare --allow-existing); then
      ok "Initialized Python project in $AI_DIR"
    else
      fail "Could not initialize Python project in $AI_DIR"
    fi
  else
    ok "Existing Python project found; preserving pyproject.toml"
  fi

  if run_step "Install managed Python 3.12" uv python install 3.12; then :; fi
  if [[ -f "$AI_DIR/pyproject.toml" ]]; then
    if (cd "$AI_DIR" && uv python pin 3.12); then
      ok "Pinned the AI project to Python 3.12"
    else
      warn "Could not pin Python 3.12; uv will use the project's available interpreter"
    fi

    PY_PACKAGES=(jupyterlab numpy pandas matplotlib scikit-learn torch torchvision)
    if (cd "$AI_DIR" && uv add "${PY_PACKAGES[@]}"); then
      ok "Installed Python AI/ML packages"
    else
      fail "Combined uv add failed; trying each Python package separately"
      for package in "${PY_PACKAGES[@]}"; do
        if (cd "$AI_DIR" && uv add "$package"); then
          ok "Installed Python package: $package"
        else
          fail "Could not install Python package: $package"
        fi
      done
    fi

    if (cd "$AI_DIR" && uv sync); then
      ok "Synchronized the AI project virtual environment"
    else
      fail "uv sync failed for $AI_DIR"
    fi

    if (cd "$AI_DIR" && uv run python - <<'PY'
import importlib
import sys

modules = ["jupyterlab", "numpy", "pandas", "matplotlib", "sklearn", "torch", "torchvision"]
failed = []
for name in modules:
    try:
        module = importlib.import_module(name)
        print(f"[PASS] {name}: {getattr(module, '__version__', 'installed')}")
    except Exception as exc:
        print(f"[FAIL] {name}: {type(exc).__name__}: {exc}")
        failed.append(name)

try:
    import torch
    print(f"[INFO] PyTorch CUDA available: {torch.cuda.is_available()}")
    if torch.cuda.is_available():
        print(f"[INFO] GPU: {torch.cuda.get_device_name(0)}")
    else:
        print("[INFO] PyTorch can still run on CPU; CUDA is optional.")
except Exception as exc:
    print(f"[INFO] CUDA check unavailable: {exc}")

sys.exit(1 if failed else 0)
PY
    ); then
      ok "Python AI/ML imports verified"
    else
      fail "One or more Python AI/ML imports failed"
    fi
  else
    fail "Python project file is missing; package installation skipped"
  fi
else
  fail "uv is not available; Python AI/ML project was not installed"
fi

# -----------------------------------------------------------------------------
# 9. Final summary
# -----------------------------------------------------------------------------
section "REPAIR SUMMARY"
printf 'Successful steps: %s\n' "$SUCCESSES"
printf 'Failed steps:     %s\n' "$FAILURES"
printf 'Warnings:         %s\n' "$WARNINGS"
printf 'Log file:         %s\n' "$LOG_FILE"

if [[ "$FAILURES" -eq 0 ]]; then
  printf '\n\033[0;32mRepair completed without reported failures.\033[0m\n'
  printf 'Close and reopen your WSL terminal, then run your verify.sh again.\n'
  exit 0
else
  printf '\n\033[0;31mRepair finished with %s failed step(s).\033[0m\n' "$FAILURES"
  printf 'Review the FAIL lines and the log file, then rerun this script after fixing any network/permission issue.\n'
  exit 1
fi

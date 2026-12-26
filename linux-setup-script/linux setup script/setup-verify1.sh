#!/usr/bin/env bash
# Verify WSL Ubuntu development environment.
# Run as your normal user: bash verify.sh

set -uo pipefail

PASS=0
FAIL=0
WARN=0

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
RESET='\033[0m'

pass() {
    echo -e "${GREEN}[PASS]${RESET} $1"
    ((PASS+=1))
}

fail() {
    echo -e "${RED}[FAIL]${RESET} $1"
    ((FAIL+=1))
}

warn() {
    echo -e "${YELLOW}[WARN]${RESET} $1"
    ((WARN+=1))
}

section() {
    echo
    echo -e "${BLUE}========== $1 ==========${RESET}"
}

check_command() {
    if command -v "$1" >/dev/null 2>&1; then
        pass "Command available: $1"
    else
        fail "Command missing: $1"
    fi
}

check_file() {
    if [[ -f "$1" ]]; then
        pass "File exists: $1"
    else
        fail "File missing: $1"
    fi
}

check_directory() {
    if [[ -d "$1" ]]; then
        pass "Directory exists: $1"
    else
        fail "Directory missing: $1"
    fi
}

check_apt_package() {
    local package="$1"
    local status

    status="$(dpkg-query -W -f='${db:Status-Status}' "$package" 2>/dev/null || true)"

    if [[ "$status" == "installed" ]]; then
        pass "APT package installed: $package"
    else
        fail "APT package missing: $package"
    fi
}

check_brew_package() {
    local package="$1"

    if "$BREW_BIN" list --formula --versions "$package" >/dev/null 2>&1; then
        pass "Homebrew package installed: $package"
    else
        fail "Homebrew package missing: $package"
    fi
}

check_text() {
    local file="$1"
    local pattern="$2"
    local description="$3"

    if [[ -f "$file" ]] && grep -Fq "$pattern" "$file"; then
        pass "$description"
    else
        fail "$description"
    fi
}

echo "WSL Ubuntu Development Environment Verification"
echo "User: $USER"
echo "Home: $HOME"
echo "Date: $(date)"
echo

if [[ "$(id -u)" -eq 0 ]]; then
    echo "Please run this script as your normal user, not root."
    exit 1
fi

# --------------------------------------------------
# 1. APT SYSTEM PACKAGES
# --------------------------------------------------

section "APT SYSTEM PACKAGES"

APT_PACKAGES=(
    build-essential
    clang
    clangd
    cmake
    gdb
    git
    curl
    wget
    unzip
    zip
    file
    procps
    pkg-config
    zsh
)

for package in "${APT_PACKAGES[@]}"; do
    check_apt_package "$package"
done

# --------------------------------------------------
# 2. SYSTEM COMMANDS
# --------------------------------------------------

section "SYSTEM COMMANDS"

SYSTEM_COMMANDS=(
    gcc
    g++
    clang
    clangd
    cmake
    gdb
    git
    curl
    wget
    unzip
    zip
    file
    ps
    pkg-config
    zsh
)

for command_name in "${SYSTEM_COMMANDS[@]}"; do
    check_command "$command_name"
done

# --------------------------------------------------
# 3. HOMEBREW
# --------------------------------------------------

section "HOMEBREW"

BREW_BIN=""

if [[ -x "/home/linuxbrew/.linuxbrew/bin/brew" ]]; then
    BREW_BIN="/home/linuxbrew/.linuxbrew/bin/brew"
elif [[ -x "$HOME/.linuxbrew/bin/brew" ]]; then
    BREW_BIN="$HOME/.linuxbrew/bin/brew"
elif command -v brew >/dev/null 2>&1; then
    BREW_BIN="$(command -v brew)"
fi

if [[ -n "$BREW_BIN" ]]; then
    pass "Homebrew executable found: $BREW_BIN"

    eval "$("$BREW_BIN" shellenv)"

    BREW_PREFIX="$("$BREW_BIN" --prefix)"
    pass "Homebrew prefix: $BREW_PREFIX"

    BREW_PACKAGES=(
        neovim
        tree-sitter-cli
        go
        zig
        zls
        fnm
        uv
        starship
        zellij
        yazi
        lazygit
        git-delta
        gh
        eza
        bat
        fd
        ripgrep
        fzf
        zoxide
        btop
        fastfetch
        jq
        tldr
        zsh-autosuggestions
        zsh-syntax-highlighting
    )

    for package in "${BREW_PACKAGES[@]}"; do
        check_brew_package "$package"
    done
else
    fail "Homebrew not found"
    BREW_PREFIX=""
fi

# --------------------------------------------------
# 4. HOMEBREW COMMANDS
# --------------------------------------------------

section "DEVELOPMENT TOOL COMMANDS"

DEV_COMMANDS=(
    nvim
    tree-sitter
    go
    zig
    zls
    fnm
    uv
    starship
    zellij
    yazi
    lazygit
    delta
    gh
    eza
    bat
    fd
    rg
    fzf
    zoxide
    btop
    fastfetch
    jq
    tldr
)

for command_name in "${DEV_COMMANDS[@]}"; do
    check_command "$command_name"
done

# --------------------------------------------------
# 5. RUST
# --------------------------------------------------

section "RUST"

RUSTUP="$HOME/.cargo/bin/rustup"

if [[ -x "$RUSTUP" ]]; then
    pass "Rustup installed"

    "$RUSTUP" --version
    "$HOME/.cargo/bin/rustc" --version 2>/dev/null || true
    "$HOME/.cargo/bin/cargo" --version 2>/dev/null || true

    COMPONENTS="$("$RUSTUP" component list --installed 2>/dev/null || true)"

    for component in rust-analyzer clippy rustfmt rust-src; do
        if grep -Eq "^${component}(-|$)" <<< "$COMPONENTS"; then
            pass "Rust component installed: $component"
        else
            fail "Rust component missing: $component"
        fi
    done
else
    fail "Rustup missing"
fi

check_command rustc
check_command cargo
check_command rust-analyzer

# --------------------------------------------------
# 6. NODE.JS AND TYPESCRIPT
# --------------------------------------------------

section "NODE.JS AND TYPESCRIPT"

if command -v fnm >/dev/null 2>&1; then
    eval "$(fnm env --shell bash 2>/dev/null)" || true
    pass "fnm environment loaded"
else
    fail "fnm not installed"
fi

check_command node
check_command npm
check_command tsc
check_command tsx

if command -v node >/dev/null 2>&1; then
    echo "Node version: $(node --version)"
fi

if command -v npm >/dev/null 2>&1; then
    echo "npm version: $(npm --version)"

    if npm ls -g --depth=0 typescript >/dev/null 2>&1; then
        pass "Global TypeScript package installed"
    else
        fail "Global TypeScript package missing"
    fi

    if npm ls -g --depth=0 tsx >/dev/null 2>&1; then
        pass "Global tsx package installed"
    else
        fail "Global tsx package missing"
    fi
fi

# --------------------------------------------------
# 7. NEOVIM AND LAZYVIM
# --------------------------------------------------

section "NEOVIM AND LAZYVIM"

NVIM_CONFIG="$HOME/.config/nvim"
LAZY_CONFIG="$NVIM_CONFIG/lua/config/lazy.lua"

check_command nvim
check_directory "$NVIM_CONFIG"
check_file "$NVIM_CONFIG/init.lua"
check_file "$LAZY_CONFIG"

if [[ -f "$LAZY_CONFIG" ]]; then
    for lang in rust go typescript clangd zig python; do
        check_text \
            "$LAZY_CONFIG" \
            "lazyvim.plugins.extras.lang.$lang" \
            "LazyVim language extra configured: $lang"
    done
fi

LAZY_DIR="$HOME/.local/share/nvim/lazy/lazy.nvim"

if [[ -d "$LAZY_DIR" ]]; then
    pass "Lazy.nvim plugin manager installed"
else
    warn "Lazy.nvim has not been bootstrapped yet. Open Neovim to install plugins."
fi

# --------------------------------------------------
# 8. ZSH CONFIGURATION
# --------------------------------------------------

section "ZSH CONFIGURATION"

ZSHRC="$HOME/.zshrc"

check_command zsh
check_file "$ZSHRC"

check_text "$ZSHRC" "# >>> dev-setup" "Development configuration block exists"
check_text "$ZSHRC" "EDITOR=nvim" "Neovim configured as editor"
check_text "$ZSHRC" "fnm env" "fnm shell integration configured"
check_text "$ZSHRC" "starship init zsh" "Starship configured"
check_text "$ZSHRC" "zoxide init zsh" "Zoxide configured"
check_text "$ZSHRC" "fzf --zsh" "fzf shell integration configured"
check_text "$ZSHRC" "zsh-autosuggestions.zsh" "Zsh autosuggestions configured"
check_text "$ZSHRC" "zsh-syntax-highlighting.zsh" "Zsh syntax highlighting configured"

if [[ -f "$ZSHRC" ]] && command -v zsh >/dev/null 2>&1; then
    if zsh -n "$ZSHRC" >/dev/null 2>&1; then
        pass "Zsh configuration syntax is valid"
    else
        fail "Zsh configuration has syntax errors"
    fi
fi

if [[ -n "$BREW_PREFIX" ]]; then
    check_file "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
    check_file "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# Check configured login shell
if command -v zsh >/dev/null 2>&1 && command -v getent >/dev/null 2>&1; then
    ZSH_PATH="$(command -v zsh)"
    LOGIN_SHELL="$(getent passwd "$USER" | cut -d: -f7)"

    if [[ "$LOGIN_SHELL" == "$ZSH_PATH" ]]; then
        pass "Default login shell is Zsh"
    else
        warn "Default login shell is '$LOGIN_SHELL', expected '$ZSH_PATH'"
    fi
fi

# --------------------------------------------------
# 9. STARSHIP CONFIGURATION
# --------------------------------------------------

section "STARSHIP"

check_command starship
check_file "$HOME/.config/starship.toml"

# --------------------------------------------------
# 10. UV AND PYTHON AI/ML ENVIRONMENT
# --------------------------------------------------

section "PYTHON AND AI/ML"

check_command uv

AI_DIR="$HOME/ai"
PYTHON="$AI_DIR/.venv/bin/python"

check_directory "$AI_DIR"
check_file "$AI_DIR/pyproject.toml"

if [[ -f "$AI_DIR/uv.lock" ]]; then
    pass "uv.lock exists"
else
    warn "uv.lock not found"
fi

if [[ -x "$PYTHON" ]]; then
    pass "AI project virtual environment exists"

    if "$PYTHON" - <<'PYTHON_CHECK'
import importlib
import sys

packages = {
    "jupyterlab": "jupyterlab",
    "numpy": "numpy",
    "pandas": "pandas",
    "matplotlib": "matplotlib",
    "sklearn": "scikit-learn",
    "torch": "torch",
    "torchvision": "torchvision",
}

failed = []

for module, package in packages.items():
    try:
        imported = importlib.import_module(module)
        version = getattr(imported, "__version__", "version unavailable")
        print(f"[PASS] {package}: {version}")
    except Exception as exc:
        print(f"[FAIL] {package}: {exc}")
        failed.append(package)

try:
    import torch
    print(f"[INFO] PyTorch CUDA available: {torch.cuda.is_available()}")
    if torch.cuda.is_available():
        print(f"[INFO] GPU: {torch.cuda.get_device_name(0)}")
    else:
        print("[INFO] GPU unavailable. CPU-only execution may still work.")
except Exception as exc:
    print(f"[INFO] Could not check CUDA: {exc}")

sys.exit(1 if failed else 0)
PYTHON_CHECK
    then
        pass "Python AI/ML package imports succeeded"
    else
        fail "One or more Python AI/ML package imports failed"
    fi
else
    fail "Python virtual environment missing: $PYTHON"
fi

# --------------------------------------------------
# 11. FINAL SUMMARY
# --------------------------------------------------

section "VERIFICATION SUMMARY"

TOTAL=$((PASS + FAIL + WARN))

echo -e "${GREEN}PASS: $PASS${RESET}"
echo -e "${RED}FAIL: $FAIL${RESET}"
echo -e "${YELLOW}WARN: $WARN${RESET}"
echo "TOTAL CHECKS: $TOTAL"

echo

if [[ "$FAIL" -eq 0 ]]; then
    echo -e "${GREEN}All required checks passed!${RESET}"
    echo "Your development environment looks good."
    exit 0
else
    echo -e "${RED}Some checks failed.${RESET}"
    echo "Review the FAIL messages above and fix the missing components."
    exit 1
fi

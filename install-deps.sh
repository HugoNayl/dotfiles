
#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/scripts/detect-os.sh"

echo "→ Installing required tools for $PLATFORM"

# ──────────────────────────────────────
# System packages
# ──────────────────────────────────────

if [ "$PLATFORM" = "linux" ]; then
  if ! command -v apt >/dev/null 2>&1; then
    echo "apt not found. Only Debian/Ubuntu are supported."
    exit 1
  fi

  sudo apt update
  sudo apt install -y \
    git curl ca-certificates \
    tmux fzf ripgrep fd-find bat eza \
    build-essential make \
    libssl-dev zlib1g-dev libbz2-dev \
    libreadline-dev libsqlite3-dev \
    libncurses-dev xz-utils tk-dev \
    libffi-dev liblzma-dev

elif [ "$PLATFORM" = "macos" ]; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew is required: https://brew.sh"
    exit 1
  fi

  brew install \
    git curl tmux neovim fzf ripgrep \
    fd bat eza \
    openssl@3 readline sqlite3 xz zlib tcl-tk
else
  echo "Unsupported platform: $PLATFORM"
  exit 1
fi

# ──────────────────────────────────────
# Neovim (latest stable)
# ──────────────────────────────────────

echo "→ Installing Neovim"

if [ "$PLATFORM" = "linux" ]; then
  ARCH="$(uname -m)"

  case "$ARCH" in
    x86_64) ARCH="x86_64" ;;
    aarch64|arm64) ARCH="arm64" ;;
    *) echo "Unsupported architecture: $ARCH"; exit 1 ;;
  esac

  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT

  curl -fL \
    "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${ARCH}.tar.gz" \
    -o "$TMP_DIR/nvim.tar.gz"

  tar -xzf "$TMP_DIR/nvim.tar.gz" -C "$TMP_DIR"

  sudo rm -rf /opt/nvim
  sudo mv "$TMP_DIR/nvim-linux-${ARCH}" /opt/nvim
  sudo ln -sfn /opt/nvim/bin/nvim /usr/local/bin/nvim

elif [ "$PLATFORM" = "macos" ]; then
  brew install neovim
fi

echo "✓ Neovim installed"
nvim --version | head -n 1


# ──────────────────────────────────────
# Lazygit
# ──────────────────────────────────────

if ! command -v lazygit >/dev/null 2>&1; then
  echo "→ Installing lazygit"

  if [ "$PLATFORM" = "macos" ]; then
    brew install lazygit
  elif apt-cache show lazygit >/dev/null 2>&1; then
    sudo apt install -y lazygit
  else
    ARCH="$(uname -m)"
    case "$ARCH" in
      x86_64) ARCH="x86_64" ;;
      aarch64|arm64) ARCH="arm64" ;;
      *) echo "Unsupported architecture: $ARCH"; exit 1 ;;
    esac

    VERSION="$(
      curl -fsSL \
        https://api.github.com/repos/jesseduffield/lazygit/releases/latest |
        sed -n 's/.*"tag_name": "v\([^"]*\)".*/\1/p' |
        head -n 1
    )"

    [ -n "$VERSION" ] || {
      echo "Failed to detect Lazygit version"
      exit 1
    }

    TMP_DIR="$(mktemp -d)"
    curl -fL \
      "https://github.com/jesseduffield/lazygit/releases/download/v${VERSION}/lazygit_${VERSION}_Linux_${ARCH}.tar.gz" \
      -o "$TMP_DIR/lazygit.tar.gz"

    tar -xzf "$TMP_DIR/lazygit.tar.gz" -C "$TMP_DIR" lazygit
    sudo install "$TMP_DIR/lazygit" /usr/local/bin/lazygit
    rm -rf "$TMP_DIR"
  fi
fi

# ──────────────────────────────────────
# pyenv
# ──────────────────────────────────────

export PYENV_ROOT="$HOME/.pyenv"

if [ "$PLATFORM" = "macos" ]; then
  if ! command -v pyenv >/dev/null 2>&1; then
    echo "→ Installing pyenv"
    brew install pyenv
  fi
else
  if [ ! -x "$PYENV_ROOT/bin/pyenv" ]; then
    echo "→ Installing pyenv"
    curl -fsSL https://pyenv.run | bash
  fi
  export PATH="$PYENV_ROOT/bin:$PATH"
fi

# ──────────────────────────────────────
# nvm + Node.js LTS
# ──────────────────────────────────────

export NVM_DIR="$HOME/.nvm"

if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  echo "→ Installing nvm"
  curl -fsSL \
    https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh |
    PROFILE=/dev/null bash
fi

# Load nvm in this script
. "$NVM_DIR/nvm.sh"

echo "→ Ensuring Node.js LTS is installed"

nvm install --lts
nvm alias default 'lts/*'
nvm use default

# ──────────────────────────────────────
# Starship
# ──────────────────────────────────────

if ! command -v starship >/dev/null 2>&1; then
  echo "→ Installing starship"

  TMP_INSTALLER="$(mktemp)"
  curl -fsSL https://starship.rs/install.sh -o "$TMP_INSTALLER"
  env -u PLATFORM sh "$TMP_INSTALLER" -y
  rm -f "$TMP_INSTALLER"
fi

# ──────────────────────────────────────
# fzf-tab (Zsh)
# ──────────────────────────────────────

echo "→ Installing fzf-tab"

mkdir -p "$HOME/.zsh/plugins"

if [ ! -d "$HOME/.zsh/plugins/fzf-tab" ]; then
  git clone \
    https://github.com/Aloxaf/fzf-tab \
    "$HOME/.zsh/plugins/fzf-tab"
fi

echo "✓ All required tools installed"


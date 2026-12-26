#!/bin/bash
# ========================================
# Script to Install Applications on Linux (Debian/Ubuntu)
# ========================================

source "$(dirname "$0")/../utils.sh"

# System update 
print_step "Updating apt..."
sudo apt update -y && sudo apt upgrade -y

# Locale
print_step "Configuring locale (en_US.UTF-8) to avoid potential issues with non-ASCII characters..."
sudo apt install -y locales
sudo locale-gen en_US.UTF-8
sudo update-locale LANG=en_US.UTF-8
print_ok "Locale configured."

# Shell tools 
print_step "Installing shell tools..."
sudo apt install -y \
  bat \
  curl \
  eza \
  fastfetch \
  fzf \
  git \
  htop \
  imagemagick \
  lsof \
  neovim \
  net-tools \
  openjdk-21-jdk \
  python3 \
  python3-pip \
  ripgrep \
  shellcheck \
  stow \
  tealdeer \
  tmux \
  tree \
  zoxide \
  zsh

# GUI applications
# Only installed when GNOME is both installed and the desktop of the current session, so servers, WSL and SSH sessions are skipped.
# XDG_CURRENT_DESKTOP can hold several values (Ubuntu sets it to "ubuntu:GNOME"), hence the partial match.
is_using_gnome() {
  command -v gnome-shell &>/dev/null && [[ "${XDG_CURRENT_DESKTOP:-}" == *GNOME* ]]
}

# Download a .deb and install it with apt, unless its command already exists.
# Usage: install_deb <name> <command> <url>
install_deb() {
  local name="$1" cmd="$2" url="$3" deb
  if command -v "$cmd" &>/dev/null; then
    print_ok "$name already installed, skipping."
    return
  fi
  print_step "Installing $name..."
  deb="$(mktemp --suffix=.deb)"
  curl -fsSL "$url" -o "$deb"
  sudo apt install -y "$deb"
  rm -f "$deb"
  print_ok "$name installed."
}

if is_using_gnome; then
  print_step "Installing GUI applications..."
  # These packages live in the "universe" component, which is not enabled on every install.
  sudo apt install -y software-properties-common
  sudo add-apt-repository -y universe
  sudo apt update
  sudo apt install -y \
    fontconfig \
    trimage \
    vlc \
    xz-utils
  print_ok "GUI applications installed."

  # The .deb packages below are not in the Ubuntu repositories. Except for Discord, each one also adds its vendor's apt repository, so later updates come through apt upgrade.
  install_deb "Microsoft Edge" microsoft-edge-stable "https://go.microsoft.com/fwlink?linkid=2149051"
  install_deb "1Password" 1password "https://downloads.1password.com/linux/debian/amd64/stable/1password-latest.deb"

  # Answer the package's "add Microsoft's apt repository?" question in advance, so the install does not stop to ask.
  echo "code code/add-microsoft-repo boolean true" | sudo debconf-set-selections
  install_deb "Visual Studio Code" code "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64"

  # Discord has no apt repository, so apt upgrade does not update it.
  install_deb "Discord" discord "https://discord.com/api/download?platform=linux&format=deb"

  # Spotify
  # Spotify replaces its signing key from time to time. If apt update reports a missing key, get the new URL from https://www.spotify.com/download/linux/
  if ! command -v spotify &>/dev/null; then
    print_step "Installing Spotify..."
    sudo curl -fsSL "https://download.spotify.com/debian/pubkey_5384CE82BA52C83A.asc" -o /usr/share/keyrings/spotify.asc
    sudo chmod 644 /usr/share/keyrings/spotify.asc
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/spotify.asc] https://repository.spotify.com stable non-free" | sudo tee /etc/apt/sources.list.d/spotify.list >/dev/null
    sudo apt update
    sudo apt install -y spotify-client
    print_ok "Spotify installed."
  else
    print_ok "Spotify already installed, skipping."
  fi

  # Spotifast
  # The official installer adds a signed apt repository, so later updates come through apt upgrade.
  if ! command -v spotifast &>/dev/null; then
    print_step "Installing Spotifast..."
    curl -fsSL https://spotifast.rocks/install | sh
    print_ok "Spotifast installed."
  else
    print_ok "Spotifast already installed, skipping."
  fi

  # Claude Desktop
  # The app does not update itself on Linux, so later updates come through apt upgrade.
  if ! command -v claude-desktop &>/dev/null; then
    print_step "Installing Claude Desktop..."
    sudo curl -fsSL "https://downloads.claude.ai/claude-desktop/key.asc" -o /usr/share/keyrings/claude-desktop-archive-keyring.asc
    sudo chmod 644 /usr/share/keyrings/claude-desktop-archive-keyring.asc
    echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] https://downloads.claude.ai/claude-desktop/apt/stable stable main" | sudo tee /etc/apt/sources.list.d/claude-desktop.list >/dev/null
    sudo apt update
    sudo apt install -y claude-desktop
    print_ok "Claude Desktop installed."
  else
    print_ok "Claude Desktop already installed, skipping."
  fi

  # Hack Nerd Font
  # The fonts-hack package in apt does not include the Nerd Font icons, so the font comes from the Nerd Fonts releases.
  if ! fc-list | grep -q "HackNerdFont"; then
    print_step "Installing Hack Nerd Font..."
    FONT_DIR="$HOME/.local/share/fonts/HackNerdFont"
    FONT_ARCHIVE="$(mktemp --suffix=.tar.xz)"
    curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Hack.tar.xz" -o "$FONT_ARCHIVE"
    mkdir -p "$FONT_DIR"
    tar -xJf "$FONT_ARCHIVE" -C "$FONT_DIR"
    rm -f "$FONT_ARCHIVE"
    fc-cache -f
    print_ok "Hack Nerd Font installed."
  else
    print_ok "Hack Nerd Font already installed, skipping."
  fi
else
  print_info "GNOME desktop session not detected, skipping GUI applications."
fi

# Opencode CLI
print_step "Installing Opencode CLI..."
if ! command -v opencode &>/dev/null; then
  curl -fsSL https://opencode.ai/install | bash
  print_ok "Opencode CLI installed."
else
  print_ok "Opencode CLI already installed, skipping."
fi

# Docker
# Skipped on WSL, where Rancher Desktop handles the installation and updates.
# Installed from Docker's own apt repository, so later updates come through apt upgrade.
if grep -qi microsoft /proc/version; then
  print_info "WSL detected, skipping Docker (provided by Rancher Desktop)."
elif ! command -v docker &>/dev/null; then
  print_step "Installing Docker..."
  sudo curl -fsSL "https://download.docker.com/linux/ubuntu/gpg" -o /usr/share/keyrings/docker.asc
  sudo chmod 644 /usr/share/keyrings/docker.asc
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt update
  if sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin; then
    # Start on boot, and allow running docker without sudo. Members of the docker group effectively have root access.
    sudo systemctl enable --now docker
    sudo usermod -aG docker "$USER"
    print_ok "Docker installed. Re-login required to use without sudo."
  else
    print_error "Docker installation failed, see the apt output above."
  fi
else
  print_ok "Docker already installed, skipping."
fi

# kubectl
# I'm skipping kubectl for now since I primarily use it through WSL and Rancher Desktop, which provides its own kubectl. If I were to install it directly on Linux, I'd want to ensure it's the latest version and properly configured with my kubeconfig file.
# if ! command -v kubectl &>/dev/null; then
#   print_step "Installing kubectl..."
#   KUBECTL_VERSION=$(curl -sL https://dl.k8s.io/release/stable.txt)
#   curl -sLo /tmp/kubectl "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl"
#   sudo install -o root -g root -m 0755 /tmp/kubectl /usr/local/bin/kubectl
#   rm /tmp/kubectl
#   print_ok "kubectl installed: $(kubectl version --client --short 2>/dev/null)"
# else
#   print_ok "kubectl already installed, skipping."
# fi

# pnpm
if ! command -v pnpm &>/dev/null; then
  print_step "Installing pnpm..."
  curl -fsSL https://get.pnpm.io/install.sh | sh -
  pnpm setup
  print_ok "pnpm installed. Restart shell or source your profile to use it."
else
  print_ok "pnpm already installed, skipping."
fi

# Ensure pnpm and its global bin dir are in PATH for this session.
export PNPM_HOME="${PNPM_HOME:-$HOME/.local/share/pnpm}"
export PATH="$PNPM_HOME:$PNPM_HOME/bin:$PATH"

# commitizen
if command -v pnpm &>/dev/null && ! command -v cz &>/dev/null; then
  print_step "Installing commitizen..."
  pnpm add -g commitizen cz-conventional-changelog
  print_ok "commitizen installed."
fi

# jenv (Java version manager)
# The check uses the folder rather than command -v jenv because .zshrc adds jenv to PATH, and this bash script does not load .zshrc.
if [ ! -d "$HOME/.jenv" ]; then
  print_step "Installing jenv..."
  git clone https://github.com/jenv/jenv.git "$HOME/.jenv"
  export PATH="$HOME/.jenv/bin:$PATH"
  print_ok "jenv installed."
else
  print_ok "jenv already installed, skipping."
fi

# nvm (Node version manager)
# The check uses $HOME/.nvm/nvm.sh rather than command -v nvm because nvm is a shell function loaded at runtime, not a binary in PATH. If nvm is installed but not yet loaded in the current shell session, command -v nvm would return nothing, which could lead to a false negative. By checking for the existence of the nvm.sh script, we can more reliably determine if nvm is installed, regardless of whether it's currently active in the shell.
if [ ! -s "$HOME/.nvm/nvm.sh" ]; then
  print_step "Installing nvm..."
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/HEAD/install.sh | bash
  print_ok "nvm installed."
else
  print_ok "nvm already installed, skipping."
fi

# Load nvm and install Node LTS
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
# nvm ls always lists lts/* aliases in output even when nothing is installed, so we check
# whether the alias resolves to a real version number (vX.Y.Z) rather than "N/A".
if command -v nvm &>/dev/null && ! nvm ls --no-colors lts/* 2>/dev/null | grep -qE "v[0-9]+\.[0-9]+\.[0-9]+"; then
  print_step "Installing Node LTS..."
  nvm install --lts
  nvm alias default lts/*
  print_ok "Node LTS installed: $(node -v)"
else
  print_ok "Node LTS already installed, skipping."
fi

# pyenv (Python version manager)
# Same as jenv: check the folder, because pyenv is not in PATH here. Its installer also refuses to run if the folder exists.
if [ ! -d "$HOME/.pyenv" ]; then
  print_step "Installing pyenv..."
  curl -fsSL https://pyenv.run | bash
  print_ok "pyenv installed."
else
  print_ok "pyenv already installed, skipping."
fi

# systemd-resolved (flushdns) 
# It's what powers the flushdns alias on Linux, so we want to make sure it's installed and active.
if ! systemctl is-active --quiet systemd-resolved; then
  print_step "Enabling systemd-resolved..."
  sudo systemctl enable --now systemd-resolved
  print_ok "systemd-resolved enabled."
else
  print_ok "systemd-resolved already active."
fi

echo ""
echo "Done installing applications. Some changes (Docker group, pnpm PATH) require a shell restart or re-login."
echo "Please restart your terminal or log out and back in to ensure all tools are available in your PATH."

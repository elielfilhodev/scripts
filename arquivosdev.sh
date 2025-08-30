#!/usr/bin/env bash
set -euo pipefail

# ------------------------------------------------------------
# Pós-instalação Arch KDE – Stack de desenvolvimento + AUR
# Autor: você :)
# ------------------------------------------------------------

# --- Função de banner simples
banner() { echo -e "\n\033[1;96m==> $1\033[0m\n"; }

# --- 0) Update geral e pacotes essenciais
banner "Atualizando sistema e instalando base de ferramentas"
sudo pacman -Syu --noconfirm

sudo pacman -S --noconfirm --needed \
  base-devel git curl wget unzip zip tar \
  vim nano htop btop neofetch \
  openssh gnupg ca-certificates \
  cmake make gcc gdb \
  python python-pip python-virtualenv python-pipx \
  nodejs npm \
  docker docker-compose-plugin \
  jdk-openjdk jre-openjdk \
  gradle maven \
  openjdk-src \
  kotlin \
  qt6-base qt6-tools \
  networkmanager-openvpn \
  flameshot \
  chromium  # navegador extra (Chrome virá do AUR)

# Ajusta Java default (se quiser escolher JDK específico, altere aqui)
sudo archlinux-java set java-$(javac -version 2>&1 | awk '{print $2}' | cut -d. -f1)-openjdk || true

# --- 1) YAY (AUR helper)
if ! command -v yay >/dev/null 2>&1; then
  banner "Instalando yay (AUR helper)"
  tmpdir=$(mktemp -d)
  pushd "$tmpdir"
  git clone https://aur.archlinux.org/yay.git
  cd yay
  makepkg -si --noconfirm
  popd
  rm -rf "$tmpdir"
else
  banner "yay já encontrado, atualizando..."
  yay -Syu --noconfirm || true
fi

# --- 2) Apps de DEV dos repositórios oficiais
banner "Instalando apps de desenvolvimento (repositórios oficiais)"
sudo pacman -S --noconfirm --needed \
  code \                     # VS Code (versão repositório: open source build)
  eclipse-java \
  dbeaver \
  pycharm-community-edition \
  intellij-idea-community-edition \
  kdevelop \
  postgresql-libs \
  sqlite \
  redis \
  git-lfs

# Se preferir o VS Code oficial da Microsoft, com telemetria e branding:
# yay -S --noconfirm visual-studio-code-bin

# --- 3) Apps do AUR
banner "Instalando apps do AUR (Chrome, Spotify, GitHub Desktop, etc.)"
yay -S --noconfirm --needed \
  google-chrome \
  spotify \
  github-desktop-bin

# --- 4) Docker
banner "Habilitando Docker"
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER" || true

# --- 5) Git LFS
banner "Habilitando Git LFS"
git lfs install

# --- 6) Ajustes úteis no KDE (opcionais)
banner "Aplicando alguns ajustes úteis (opcionais)"
# Ex.: tema ícones, fontes, etc. (comentado – personalize se quiser)
# sudo pacman -S --noconfirm --needed ttf-jetbrains-mono ttf-fira-code

# --- 7) Limpeza
banner "Limpando caches"
yay -Sc --noconfirm || true
sudo pacman -Sc --noconfirm || true

banner "Concluído! Faça logout/login para aplicar grupo docker. Bom código! \xF0\x9F\x92\xBB"

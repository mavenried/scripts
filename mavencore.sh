#! /bin/bash

# List of packages to install
packages=(
  "bat"
  "bc"
  "brightnessctl"
  "clang"
  "cliphist"
  "cloudflared"
  "cmake"
  "dysk"
  "eza"
  "freedownloadmanager"
  "fzf"
  "fprintd"
  "gcc"
  "getnf"
  "ghostty"
  "git"
  "github-cli"
  "gum"
  "helix"
  "hypridle"
  "hyprland"
  "jdk-openjdk"
  "kitty"
  "libfprint"
  "libfprint-2-tod1-goodix"
  "libqalculate"
  "love"
  "macchina"
  "mpvpaper"
  "nautilus"
  "neovim"
  "niri"
  "nodejs"
  "npm"
  "pamixer"
  "papers"
  "pavucontrol"
  "perl"
  "polkit-gnome"
  "quickshell"
  "rofi-wayland"
  "rsync"
  "rustup"
  "sshpass"
  "starship"
  "swayosd"
  "swww"
  "trash-cli"
  "unzip"
  "waybar"
  "wine"
  "wl-clipboard"
  "xwayland-satellite"
  "zed"
  "zellij"
  "zen-browser"
  "zip"
  "zoxide"
  "zsh"
  "zsh-autosuggestions"
  "zsh-completions"
  "zsh-syntax-highlighting"

  # Lsp
  "bash-language-server"
  "hyprls-git"
  "vscode-json-languageserver"
  "taplo"
  "ty"
)

rust_packages=(
  "colorctl"
  "dvault"
  'lsr-nf'
  "musicman"
  "proj-cmd"
  'slint-lsp'
  "kdlfmt"
)

flatpak_apps=(
  "com.discordapp.Discord"
  "com.github.johnfactotum.Foliate"
  "com.heroicgameslauncher.hgl"
  "info.febvre.Komikku"
  "io.github.realmazharhussain.GdmSettings"
)

links=(
  ".config"
  "Anime"
  "Documents"
  "Pictures"
  "Music"
  "Games"
  "Books"
  "Projects"
  "College"
  "DVault"
  ".zshrc"
)

removeonly=(
  "Templates"
  "Videos"
  "Public"
  "Desktop"
)

RED='\x1b[31m'
YELLOW='\x1b[33m'
BLUE='\x1b[34m'
RESET='\x1b[0m'

add_blackarch=0
change_shell=0
install_fonts=0
install_packages=0
install_yay=0
create_symlinks=0
dry_run=0
help=0

for char in $(echo "$1" | fold -w1); do
  case $char in
  y) install_yay=1 ;;
  b) add_blackarch=1 ;;
  s) change_shell=1 ;;
  f) install_fonts=1 ;;
  i) install_packages=1 ;;
  l) create_symlinks=1 ;;
  d) dry_run=1 ;;
  h) help=1 ;;
  *)
    printf "${RED}mavencore.sh::error:${RESET} invalid option: $char\n"
    exit 1
    ;;
  esac
done

# question: why does this block not work? it should check if all options are 0 and if help is 1, but he empty command does not print
# answer: The issue lies in the logical grouping and precedence of the conditions in your `if` statement. The way you have structured it, the `|| help == 1` part is not grouped correctly with the other conditions. This means that if `help` is `1`, it will not necessarily trigger the message if any of the other conditions are also true.
if
  ((install_yay == 0 &&
  install_packages == 0 &&
  create_symlinks == 0 &&
  install_fonts == 0 &&
  change_shell == 0 &&
  add_blackarch == 0 ||
  help == 1))
then

  echo "=> No options selected. Please select at least one option."
  echo "Usage: $0 [options]"
  echo "Options:"
  echo "  y - Install yay"
  echo "  i - Install packages"
  echo "  l - Create symbolic links"
  echo "  f - Install fonts"
  echo "  s - Change default shell to zsh"
  echo "  b - Add BlackArch repo"
  echo "  d - Dry run mode (no changes will be made)"
  exit 1
fi

((dry_run)) && printf "${YELLOW}mavencore.sh::warn :${RESET} Dry run mode enabled. No changes will be made.\n"

echo " __  __                        ____               "
echo "|  \\/  | __ ___   _____ _ __  / ___|___  _ __ ___ "
echo "| |\\/| |/ _\` \\ \\ / / _ \\ '_ \\| |   / _ \\| '__/ _ \\"
echo "| |  | | (_| |\\ V /  __/ | | | |__| (_) | | |  __/"
echo "|_|  |_|\\__,_| \\_/ \\___|_| |_|\\____\\___/|_|  \\___|"
echo "                                                  "
echo "=== MavenCore Installer v1.2 ==="

# install yay

if [[ $install_yay == 1 ]]; then
  printf "${BLUE}mavencore.sh::info :${RESET} starting installation of software packages...\n"
  ((dry_run)) || sudo pacman -Syu git fakeroot debugedit make
  if ! command -v yay &>/dev/null; then
    printf "${BLUE}mavencore.sh::info :${RESET} yay could not be found, installing...\n"
    if [[ $dry_run == "0" ]]; then
      git clone https://aur.archlinux.org/yay.git /tmp/yay
      cd /tmp/yay
      makepkg -si
    fi
  else
    printf "${BLUE}mavencore.sh::info :${RESET} yay is already installed\n"
  fi
fi

## WE NOW USE THE RUSTUP PACKAGE FROM THE ARCH REPO, SO NO NEED TO INSTALL IT MANUALLY

# # Installing the Rust toolchain
# if ! command -v rustc &>/dev/null; then
#   echo "${BLUE}mavencore.sh::info :${RESET} Rust could not be found, installing..."
#   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
# else
#   echo "${BLUE}mavencore.sh::info :${RESET} Rust is already installed"
# fi

# Using yay to install both AUR and official repo packages
if [[ $install_packages == 1 ]]; then
  for package in "${packages[@]}"; do
    if ! yay -Qi "$package" &>/dev/null; then
      printf " ${BLUE}->${RESET} installing arch::$package...\n"
      ((dry_run)) || yay -S --noconfirm "$package"
    else
      printf " ${BLUE}->${RESET} arch::$package is already installed\n"
    fi
  done
  printf "${BLUE}mavencore.sh::info :${RESET} All arch packages installed.\n"

  # Installing Rust packages using cargo
  for package in "${rust_packages[@]}"; do
    if ! command -v "$package" &>/dev/null; then
      printf " ${BLUE}->${RESET} installing cargo::$package...\n"
      ((dry_run)) || cargo install "$package"
    else
      printf " ${BLUE}->${RESET} cargo::$package is already installed\n"
    fi
  done
  printf "${BLUE}mavencore.sh::info :${RESET} All cargo packages installed.\n"

  for app in "${flatpak_apps[@]}"; do
    if ! flatpak list | grep -q "$app"; then
      printf " ${BLUE}->${RESET} installing flatpak::$app...\n"
      ((dry_run)) || flatpak install flathub "$app" -y
    else
      printf " ${BLUE}->${RESET} flatpak::$app is already installed\n"
    fi
  done
fi
# Create Links
if [[ $create_symlinks == 1 ]]; then
  printf "${BLUE}mavencore.sh::info :${RESET} Creating symbolic links...\n"

  for item in "${removeonly[@]}"; do
    if [ -e "$HOME/$item" ]; then
      if gum confirm " ${BLUE}->${RESET} $item exists remove?"; then
        rm -r "${HOME:?}/$item" || printf "\x1b[31mCould not remove %s, exiting\n\x1b[0m" "$item"
      fi
    fi
  done

  for link in "${links[@]}"; do
    printf " ${BLUE}->${RESET} checking $link\n"
    if [ -e "$HOME/$link" ] || [ -L "$HOME/$link" ]; then
      printf " ${BLUE}->${RESET} $link exists, backing up...\n"
      ((dry_run)) || mv "${HOME:?}/$link"{,.bak} || printf "\x1b[31mCould not backup %s, exiting\n\x1b[0m" "$link"
    fi
    printf " ${BLUE}->${RESET} Creating link for $link...\n"
    ((dry_run)) || ln -s "/mnt/DATA/$link" "$HOME/$link"
  done

  printf "${BLUE}mavencore.sh::info :${RESET} All links created.\n"
fi

if [[ $install_fonts == 1 ]]; then
  printf "${BLUE}mavencore.sh::info :${RESET} Downloading Nerd Fonts...\n"
  ((dry_run)) || getnf -i "JetBrainsMono"
  printf "${BLUE}mavencore.sh::info :${RESET} Fonts Downloaded.\n"
fi

if [[ $change_shell == 1 ]]; then
  printf "${BLUE}mavencore.sh::info :${RESET} Changing default shell to zsh...\n"
  ((dry_run)) || sudo chsh -s /bin/zsh
  printf "${BLUE}mavencore.sh::info :${RESET} Shell Change done. \n"
fi

if [[ $add_blackarch == 1 ]]; then
  printf "${BLUE}mavencore.sh::info :${RESET} Adding BlackArch repo.\n"
  ((dry_run)) || curl https://blackarch.org/strap.sh | sudo sh
  printf "${BLUE}mavencore.sh::info :${RESET} BlackArch strapping done.\n"
fi

echo "=== Completed ==="

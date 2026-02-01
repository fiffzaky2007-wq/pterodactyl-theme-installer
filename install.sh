#!/usr/bin/env bash
MODE="$1"

RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"
CYAN="\e[36m"
RESET="\e[0m"
BOLD="\e[1m"

PANEL_DIR="/var/www/pterodactyl"
BACKUP_DIR="/root"
DATE=$(date +"%Y-%m-%d_%H-%M-%S")

banner() {
  echo -e "${CYAN}${BOLD}"
  echo "================================================"
  echo "   Redactyl Theme Installer Unofficial Sir"
  echo "================================================"
  echo -e "${RESET}${YELLOW}Created by AlfiDev${RESET}"
  echo
}

if (( EUID != 0 )); then
  echo -e "${RED}[ERROR] Please run this script as root!${RESET}"
  exit 1
fi

detectOS() {
  if [[ -f /etc/os-release ]]; then
    . /etc/os-release
    OS=$ID
    VER=$VERSION_ID
    echo -e "${GREEN}[INFO] Detected OS: ${OS} ${VER}${RESET}"
  else
    echo -e "${RED}[ERROR] Cannot detect OS!${RESET}"
    exit 1
  fi

  if [[ "$OS" != "ubuntu" && "$OS" != "debian" ]]; then
    echo -e "${RED}[ERROR] Unsupported OS! Use Ubuntu or Debian.${RESET}"
    exit 1
  fi
}

backupPanel() {
  echo -e "${BLUE}[INFO] Creating backup...${RESET}"
  tar -czf "${BACKUP_DIR}/backup-pterodactyl-${DATE}.tar.gz" "$PANEL_DIR"
  echo -e "${GREEN}[SUCCESS] Backup saved!${RESET}"
}

installRedactyl() {
  detectOS
  backupPanel

  cd "$PANEL_DIR" || exit 1
  php artisan down

  curl -fsSL -o panel.tar.gz https://github.com/reviactyl/panel/releases/latest/download/panel.tar.gz
  tar -xzvf panel.tar.gz

  chmod -R 755 storage/* bootstrap/cache/
  composer install --no-dev --optimize-autoloader

  php artisan view:clear
  php artisan config:clear
  php artisan migrate --seed --force

  chown -R www-data:www-data "$PANEL_DIR"
  php artisan queue:restart
  php artisan up

  echo -e "${GREEN}${BOLD}[DONE] Redactyl Theme installed successfully!${RESET}"
  exit 0
}

repairPanel() {
  detectOS
  backupPanel

  cd "$PANEL_DIR" || exit 1
  php artisan down
  rm -rf resources

  curl -fsSL https://github.com/pterodactyl/panel/releases/latest/download/panel.tar.gz | tar -xzv

  chmod -R 755 storage/* bootstrap/cache
  composer install --no-dev --optimize-autoloader

  php artisan view:clear
  php artisan config:clear
  php artisan migrate --seed --force

  chown -R www-data:www-data "$PANEL_DIR"
  php artisan queue:restart
  php artisan up

  echo -e "${GREEN}${BOLD}[DONE] Panel restored to default successfully!${RESET}"
  exit 0
}

if [[ "$MODE" == "install" ]]; then
  banner
  installRedactyl
elif [[ "$MODE" == "fix" ]]; then
  banner
  repairPanel
fi

clear
banner

while true; do
  echo -e "${CYAN}${BOLD}=========== MENU ===========${RESET}"
  echo -e "${GREEN}1) Install Redactyl Theme${RESET}"
  echo -e "${YELLOW}2) Repair / Restore Default Panel${RESET}"
  echo -e "${RED}3) Exit${RESET}"
  echo
  read -p "Choose an option [1-3]: " choice

  case $choice in
    1) installRedactyl ;;
    2) repairPanel ;;
    3) clear; echo -e "${CYAN}Bye 👋${RESET}"; exit 0 ;;
    *) echo -e "${RED}Invalid option!${RESET}" ;;
  esac
done

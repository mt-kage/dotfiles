#!/usr/bin/env bash

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
readonly DOTFILES_DIR
readonly SCRIPT_DIR="${DOTFILES_DIR}/scripts"
readonly HOME_DIR="${DOTFILES_DIR}/home"
readonly CONFIG_DIR="${DOTFILES_DIR}/config"
readonly KARABINER_DIR="${DOTFILES_DIR}/karabiner"
case "${XDG_CONFIG_HOME:-}" in
  /*) XDG_CONFIG_DIR="${XDG_CONFIG_HOME}" ;;
  *) XDG_CONFIG_DIR="${HOME}/.config" ;;
esac
case "${XDG_STATE_HOME:-}" in
  /*) XDG_STATE_DIR="${XDG_STATE_HOME}" ;;
  *) XDG_STATE_DIR="${HOME}/.local/state" ;;
esac
readonly XDG_CONFIG_DIR XDG_STATE_DIR

readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[0;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m' # No Color

log_info()    {
  echo -e "${BLUE}[INFO]${NC} $*";
}
log_success() {
  echo -e "${GREEN}[OK]${NC} $*";
}
log_warn()    {
  echo -e "${YELLOW}[WARN]${NC} $*" >&2;
}
log_error()   {
  echo -e "${RED}[ERROR]${NC} $*" >&2;
}

exists_command() {
  type -a "$1" >/dev/null 2>&1
}

execute() {
  log_info "[${SCRIPT_DIR}/lib/${1}.sh] START"
  /bin/bash "${SCRIPT_DIR}/lib/${1}.sh"
}

is_arm() {
  [[ "$(uname -m)" == "arm64" || "$(uname -m)" == "aarch64" ]]
}

is_macos() {
  [[ "$(uname)" == "Darwin" ]]
}

is_linux() {
  [[ "$(uname)" == "Linux" ]]
}

is_wsl() {
  if is_linux && { [[ -n "${WSL_DISTRO_NAME:-}" ]] || [[ -n "${WSL_INTEROP:-}" ]] || uname -r | grep -qi 'microsoft' || ( [[ -f /proc/version ]] && grep -qi 'microsoft' /proc/version ); }; then
    return 0
  else
    return 1
  fi
}

is_ubuntu() {
  if is_linux && [[ -f /etc/os-release ]] && grep -qiE 'ID(=|=")(ubuntu|debian)' /etc/os-release; then
    return 0
  else
    return 1
  fi
}

# Each script runs in its own process, so a freshly installed brew is not on PATH.
load_brew_env() {
  if is_macos; then
    if is_arm && [ -x "/opt/homebrew/bin/brew" ]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -x "/usr/local/bin/brew" ]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  elif is_linux; then
    if [ -x "/home/linuxbrew/.linuxbrew/bin/brew" ]; then
      eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
    elif [ -x "$HOME/.linuxbrew/bin/brew" ]; then
      eval "$("$HOME/.linuxbrew/bin/brew" shellenv)"
    fi
  fi
}

show_banner() {
  cat <<'EOF'
           _        _                       __  _       _    __ _ _
 _ __ ___ | |_     | | ____ _  __ _  ___   / /_| | ___ | |_ / _(_) | ___  ___
| '_ ` _ \| __|____| |/ / _` |/ _` |/ _ \ / / _` |/ _ \| __| |_| | |/ _ \/ __|
| | | | | | ||_____|   < (_| | (_| |  __// / (_| | (_) | |_|  _| | |  __/\__ \
|_| |_| |_|\__|    |_|\_\__,_|\__, |\___/_/ \__,_|\___/ \__|_| |_|_|\___||___/
                              |___/
EOF
}

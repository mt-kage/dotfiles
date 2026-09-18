#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/lib/common.sh"

readonly GIT_REMOTE_ORIGIN="https://github.com/mt-kage/dotfiles.git"
readonly GIT_DEFAULT_BRANCH="main"

if [[ ! -d "${DOTFILES_DIR}" ]]; then
  echo "[ERROR] dotfiles not found: ${DOTFILES_DIR}" >&2
  exit 1
fi

download() {
  log_info "Download dotfiles start."

  if exists_command "git"; then
    git -C "${DOTFILES_DIR}" pull --ff-only "${GIT_REMOTE_ORIGIN}" "${GIT_DEFAULT_BRANCH}"
  else
    log_error "git required."
    exit 1
  fi

  log_success "Download dotfiles"
}

update() {
  show_banner

  download

  execute deploy

  log_success "Update dotfiles complete!"
}

update

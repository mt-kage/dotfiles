#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/common.sh"

readonly DRY_RUN="${1:-}"
BACKUP_DIR="${XDG_STATE_DIR}/dotfiles/backups/$(date '+%Y%m%d-%H%M%S')"
readonly BACKUP_DIR

backup_existing() {
  local target="$1"
  [[ ! -e "${target}" && ! -L "${target}" ]] && return

  local relative_path backup_path
  relative_path="${target#"${HOME}/"}"
  backup_path="${BACKUP_DIR}/${relative_path}"

  if [[ "${DRY_RUN}" == "--dry-run" ]]; then
    echo "  (dry-run) backup \"${target}\" to \"${backup_path}\""
    return
  fi

  mkdir -p "$(dirname "${backup_path}")"
  mv "${target}" "${backup_path}"
  log_warn "backed up existing path: ${target} -> ${backup_path}"
}

link_managed() {
  local source_path="$1"
  local target_path="$2"

  if [[ -L "${target_path}" && "$(readlink "${target_path}")" == "${source_path}" ]]; then
    log_info "already linked: ${target_path}"
    return
  fi

  backup_existing "${target_path}"

  if [[ "${DRY_RUN}" == "--dry-run" ]]; then
    echo "  (dry-run) mkdir -p \"$(dirname "${target_path}")\""
    echo "  (dry-run) ln -s \"${source_path}\" \"${target_path}\""
  else
    mkdir -p "$(dirname "${target_path}")"
    ln -s "${source_path}" "${target_path}"
  fi
}

cleanup_old_configs() {
  log_info "cleanup old configs start..."

  local -a search_dirs=("${HOME}" "${XDG_CONFIG_DIR}")
  local removed=0

  for search_dir in "${search_dirs[@]}"; do
    [[ ! -d "${search_dir}" ]] && continue

    while IFS= read -r -d '' link; do
      local target
      target="$(readlink "${link}")"
      # Only remove symlinks pointing to the dotfiles repository
      if [[ "${target}" == "${DOTFILES_DIR}/"* ]]; then
        if [[ "${DRY_RUN}" == "--dry-run" ]]; then
          echo "  (dry-run) rm -f \"${link}\""
        else
          rm -f "${link}"
          log_info "removed symlink: ${link} -> ${target}"
          (( removed++ )) || true
        fi
      fi
    done < <(find "${search_dir}" -maxdepth 1 -type l -print0)
  done

  log_success "cleanup old configs (${removed} removed)"
}

deploy_home() {
  log_info "deploy home configs start..."
  cd "${HOME_DIR}" || exit 1
  for file in .??*; do
    [[ "$file" = ".git" ]] && continue
    [[ "$file" = ".DS_Store" ]] && continue
    link_managed "${HOME_DIR}/${file}" "${HOME}/${file}"
  done
  log_success "deploy home configs"
}

deploy_config() {
  log_info "deploy XDG configs start..."
  
  local xdg_config_dir="${XDG_CONFIG_DIR}"
  if [[ "${DRY_RUN}" != "--dry-run" ]]; then
    mkdir -p "${xdg_config_dir}"
  else
    echo "  (dry-run) mkdir -p \"${xdg_config_dir}\""
  fi

  cd "${CONFIG_DIR}" || exit 1
  for dir in *; do
    [[ ! -d "${dir}" ]] && continue
    link_managed "${CONFIG_DIR}/${dir}" "${xdg_config_dir}/${dir}"
  done
  log_success "deploy XDG configs"
}

deploy_karabiner() {
  if ! is_macos; then
    log_info "skip deploy karabiner (not macOS)"
    return
  fi

  log_info "deploy karabiner start..."
  link_managed "${KARABINER_DIR}/karabiner.json" "${XDG_CONFIG_DIR}/karabiner/karabiner.json"
  log_success "deploy karabiner"
}

deploy_mise() {
  log_info "deploy mise start..."
  if [[ "${DRY_RUN}" == "--dry-run" ]]; then
    echo "  (dry-run) mise -C \"${HOME}\" install --locked"
  else
    mise -C "${HOME}" install --locked
  fi
  log_success "deploy mise"
}

deploy_iterm() {
  if ! is_macos; then
    log_info "skip deploy iTerm2 (not macOS)"
    return
  fi

  log_info "deploy iTerm2 start..."
  local domain="com.googlecode.iterm2"
  local prefs_dir="${DOTFILES_DIR}/iTerm"

  if [[ "$(defaults read "${domain}" PrefsCustomFolder 2>/dev/null || true)" == "${prefs_dir}" \
    && "$(defaults read "${domain}" LoadPrefsFromCustomFolder 2>/dev/null || true)" == "1" ]]; then
    log_info "iTerm2 already loads settings from ${prefs_dir}"
    return
  fi

  if [[ "${DRY_RUN}" == "--dry-run" ]]; then
    echo "  (dry-run) defaults write ${domain} PrefsCustomFolder -string \"${prefs_dir}\""
    echo "  (dry-run) defaults write ${domain} LoadPrefsFromCustomFolder -bool true"
    return
  fi

  defaults write "${domain}" PrefsCustomFolder -string "${prefs_dir}"
  defaults write "${domain}" LoadPrefsFromCustomFolder -bool true
  if pgrep -x iTerm2 >/dev/null; then
    log_warn "restart iTerm2 to load the settings."
  fi
  log_success "deploy iTerm2"
}

deploy_dock() {
  if ! is_macos; then
    log_info "skip deploy dock (not macOS)"
    return
  fi

  log_info "deploy dock start..."
  local -a args=(--if-changed)
  [[ "${DRY_RUN}" == "--dry-run" ]] && args+=(--dry-run)
  /bin/bash "${SCRIPT_DIR}/dock.sh" "${args[@]}" || log_warn "failed to configure dock. continue."
}

deploy() {
  log_info "deploy start."
  [[ "${DRY_RUN}" == "--dry-run" ]] && log_warn "DRY-RUN mode: no changes will be made"

  load_brew_env
  cleanup_old_configs
  deploy_home
  deploy_config
  deploy_karabiner
  deploy_iterm
  deploy_mise
  deploy_dock

  if [[ "${DRY_RUN}" != "--dry-run" ]]; then
    # Reload shell config in a login shell subprocess.
    # Cannot source zsh configs from bash (or vice versa), so spawn the
    # user's login shell instead.
    log_info "reloading shell config..."
    "$SHELL" -l -c 'echo "shell config loaded successfully"'
  fi

  log_success "deploy complete!"
}

deploy

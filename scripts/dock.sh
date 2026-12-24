#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# Apps in Dock order. Apps that are not installed are skipped.
readonly DOCK_APPS=(
  "/System/Applications/Apps.app"
  "/Applications/Safari.app"
  "/Applications/Firefox.app"
  "/Applications/Google Chrome.app"
  "/Applications/Microsoft Word.app"
  "/Applications/Microsoft Excel.app"
  "/Applications/Microsoft PowerPoint.app"
  "/System/Applications/App Store.app"
  "/System/Applications/System Settings.app"
  "/Applications/Insta360 Link Controller.app"
  "/Applications/1Password.app"
  "/Applications/ChatGPT.app"
  "/Applications/Claude.app"
  "/Applications/Gemini.app"
  "/Applications/Antigravity.app"
  "/Applications/Slack.app"
  "/Applications/Gather.app"
  "/Applications/iTerm.app"
  "/Applications/IntelliJ IDEA.app"
  "/Applications/Grok Build.app"
  "/Applications/Antigravity IDE.app"
  "/Applications/Visual Studio Code.app"
  "/Applications/Obsidian.app"
  "/Applications/Azure Data Studio.app"
  "/Applications/Parallels Client.app"
)

# Folders on the right side of the Dock.
readonly DOCK_FOLDERS=(
  "${HOME}/Downloads"
  "${HOME}/Pictures/Screenshots"
)

DRY_RUN=false

run() {
  if [[ "${DRY_RUN}" == true ]]; then
    printf '[DRY-RUN]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

add_item() {
  local path="$1"
  shift

  if [[ ! -d "${path}" ]]; then
    log_warn "${path} not found. skipped."
    return
  fi
  run dockutil --no-restart --add "${path}" "$@" || log_warn "failed to add ${path}."
}

backup_dock() {
  local backup_dir backup_file
  backup_dir="${XDG_STATE_DIR}/dotfiles/backups"
  backup_file="${backup_dir}/dock-$(date +%Y%m%d%H%M%S).plist"

  run mkdir -p "${backup_dir}"
  run defaults export com.apple.dock "${backup_file}"
  log_info "backup: ${backup_file}"
  log_info "restore: defaults import com.apple.dock '${backup_file}' && killall Dock"
}

configure_dock() {
  run defaults write com.apple.dock tilesize -int 29
  run defaults write com.apple.dock show-recents -bool false
  run defaults write com.apple.dock mru-spaces -bool false
  # bottom right hot corner: Quick Note
  run defaults write com.apple.dock wvous-br-corner -int 14
}

rebuild_dock() {
  local path

  run dockutil --no-restart --remove all
  for path in "${DOCK_APPS[@]}"; do
    add_item "${path}"
  done
  for path in "${DOCK_FOLDERS[@]}"; do
    add_item "${path}" --section others --view auto --display stack --sort name
  done
}

main() {
  case "${1:-}" in
    "") ;;
    --dry-run) DRY_RUN=true ;;
    *)
      log_error "usage: $0 [--dry-run]"
      exit 1
      ;;
  esac

  if ! is_macos; then
    log_warn "not macOS. skipped."
    return
  fi

  if [[ "${DRY_RUN}" == false ]] && ! exists_command "dockutil"; then
    log_error "dockutil required. run: brew install dockutil"
    exit 1
  fi

  backup_dock
  configure_dock
  rebuild_dock
  run killall Dock

  log_success "configure dock"
}

main "$@"

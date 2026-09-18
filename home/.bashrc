# shellcheck shell=bash
# Configure interactive Bash shells that are not login shells.
[[ $- == *i* ]] || return

# XDG variables may not be inherited when Bash is launched directly.
case "${XDG_CONFIG_HOME:-}" in
	/*) _xdg_config_home="${XDG_CONFIG_HOME}" ;;
	*) _xdg_config_home="${HOME}/.config" ;;
esac
[ -r "${_xdg_config_home}/shared/.xdg" ] && source "${_xdg_config_home}/shared/.xdg"
unset _xdg_config_home

# Login shells load these from .bash_profile. Load them here when needed.
if [ -z "${BASH_PROFILE_LOADED:-}" ]; then
	for file in "${XDG_SHARED_CONFIG_HOME}"/.{path,exports}; do
		[ -r "$file" ] && source "$file"
	done
	unset file
fi

[ -r "${XDG_CONFIG_HOME}/bash/.bashrc" ] && source "${XDG_CONFIG_HOME}/bash/.bashrc"

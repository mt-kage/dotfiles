# Source shared XDG configuration from an absolute XDG path or its default.
case "${XDG_CONFIG_HOME:-}" in
	/*) _xdg_config_home="${XDG_CONFIG_HOME}" ;;
	*) _xdg_config_home="${HOME}/.config" ;;
esac
source "${_xdg_config_home}/shared/.xdg"
unset _xdg_config_home

# Zsh dotfile dir
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

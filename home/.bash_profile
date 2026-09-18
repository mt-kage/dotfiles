# shellcheck shell=bash
# Source shared XDG configuration from an absolute XDG path or its default.
case "${XDG_CONFIG_HOME:-}" in
	/*) _xdg_config_home="${XDG_CONFIG_HOME}" ;;
	*) _xdg_config_home="${HOME}/.config" ;;
esac
source "${_xdg_config_home}/shared/.xdg"
unset _xdg_config_home

if [ -x "/opt/homebrew/bin/brew" ]; then
	eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x "/home/linuxbrew/.linuxbrew/bin/brew" ]; then
	eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
elif [ -x "$HOME/.linuxbrew/bin/brew" ]; then
	eval "$("$HOME/.linuxbrew/bin/brew" shellenv)"
elif [ -x "/usr/local/bin/brew" ]; then
	eval "$(/usr/local/bin/brew shellenv)"
fi

# Load the shell dotfiles, and then some:
# * ~/.path can be used to extend `$PATH`.
# aliases and prompts are loaded in .bashrc
for file in "${XDG_SHARED_CONFIG_HOME}"/.{path,exports}; do
	[ -r "$file" ] && [ -f "$file" ] && source "$file";
done;
unset file;

export BASH_PROFILE_LOADED=true
if [ -r "$HOME/.bashrc" ]; then
	source "$HOME/.bashrc"
else
	# Keep existing installations working until the new ~/.bashrc link is deployed.
	source "${XDG_CONFIG_HOME}/bash/.bashrc"
fi

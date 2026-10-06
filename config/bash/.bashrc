# shellcheck shell=bash
# This file only configures interactive shells.
[[ $- == *i* ]] || return

# Load shared aliases.
if [[ -r "${XDG_SHARED_CONFIG_HOME}/.aliases" ]]; then
	source "${XDG_SHARED_CONFIG_HOME}/.aliases"
fi

# Case-insensitive globbing (used in pathname expansion)
shopt -s nocaseglob;

# Append to the Bash history file, rather than overwriting it
shopt -s histappend;
export HISTFILE="$XDG_STATE_HOME/bash/history"
mkdir -p "$XDG_STATE_HOME/bash"
chmod 700 "$XDG_STATE_HOME/bash"

# Autocorrect typos in path names when using `cd`
shopt -s cdspell;

# Enable some Bash 4 features when possible:
# * `autocd`, e.g. `**/qux` will enter `./foo/bar/baz/qux`
# * Recursive globbing, e.g. `echo **/*.txt`
for option in autocd globstar; do
	shopt -s "$option" 2> /dev/null;
done;

# Add tab completion for many Bash commands
if which brew &> /dev/null && [ -f "$(brew --prefix)/etc/bash_completion" ]; then
	source "$(brew --prefix)/etc/bash_completion";
fi;

if which brew &> /dev/null && [ -f "$(brew --prefix)/etc/bash_completion.d/git-prompt.sh" ]; then
	source "$(brew --prefix)/etc/bash_completion.d/git-prompt.sh";
fi;

if which brew &> /dev/null && [ -f "$(brew --prefix)/etc/bash_completion.d/git-completion.bash" ]; then
	source "$(brew --prefix)/etc/bash_completion.d/git-completion.bash";
fi;

if which brew &> /dev/null && [ -f "$(brew --prefix)/etc/bash_completion.d/gibo-completion.bash" ]; then
	source "$(brew --prefix)/etc/bash_completion.d/gibo-completion.bash";
fi;

# Add tab completion for SSH hostnames based on ~/.ssh/config, ignoring wildcards
[ -e "$HOME/.ssh/config" ] && complete -o "default" -o "nospace" -W "$(grep "^Host" ~/.ssh/config | grep -v "[?*]" | cut -d " " -f2- | tr ' ' '\n')" scp sftp ssh;

# Add tab completion for `defaults read|write NSGlobalDomain`
# You could just use `-g` instead, but I like being explicit
complete -W "NSGlobalDomain" defaults;

# Add `killall` tab completion for common apps
complete -o "nospace" -W "Contacts Calendar Dock Finder Mail Safari iTunes SystemUIServer Terminal Twitter" killall;

# mise
if which mise &> /dev/null; then
	eval "$(mise activate bash)";
fi;

# direnv
if command -v direnv >/dev/null 2>&1; then
	eval "$(direnv hook bash)"
fi

# sdkman
[[ -n "${SDKMAN_DIR:-}" && -s "${SDKMAN_DIR}/bin/sdkman-init.sh" ]] && source "${SDKMAN_DIR}/bin/sdkman-init.sh"

# Initialize the prompt after tools that modify PATH or install shell hooks.
# Keep the existing prompt until Starship and its configuration are deployed.
if command -v starship >/dev/null 2>&1 && [[ -r "${STARSHIP_CONFIG:-}" ]]; then
	eval "$(starship init bash)"
else
	source "${XDG_CONFIG_HOME}/bash/.bash_prompt"
fi

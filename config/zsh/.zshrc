# Load zprofile if not already loaded (for non-login shells)
if [ -z "$ZPROFILE_LOADED" ]; then
    [ -n "$PS1" ] && [ -f $ZDOTDIR/.zprofile ] && source $ZDOTDIR/.zprofile;
fi

# Load shared aliases.
if [[ -r "${XDG_SHARED_CONFIG_HOME}/.aliases" ]]; then
	source "${XDG_SHARED_CONFIG_HOME}/.aliases"
fi

# Case-insensitive globbing (used in pathname expansion)
setopt NO_CASE_GLOB;

# Append to the zsh history file, rather than overwriting it
setopt APPEND_HISTORY;
export HISTFILE="$XDG_STATE_HOME/zsh/history"
export HISTSIZE=65536
export SAVEHIST=32768
mkdir -p -m 700 "$XDG_STATE_HOME/zsh"
touch "$HISTFILE"
chmod 600 "$HISTFILE"

# Share history between sessions
setopt SHARE_HISTORY;
setopt HIST_IGNORE_SPACE HIST_IGNORE_DUPS;
setopt HIST_FIND_NO_DUPS HIST_EXPIRE_DUPS_FIRST;

# Enable Emacs keybind
bindkey -e

# Use the text that has already been typed as the prefix for searching through
# commands (i.e. more intelligent Up/Down behavior)
if [[ "${TERM}" != "dumb" ]]; then
	bindkey '^[[A' history-beginning-search-backward
	bindkey '^[[B' history-beginning-search-forward
	bindkey '^[OA' history-beginning-search-backward
	bindkey '^[OB' history-beginning-search-forward

	# Option + Delete / Option + Backspace for word deletion
	bindkey '^[[3;3~' kill-word
	bindkey '^[^?' backward-kill-word
fi

# Enable extended globbing, e.g. `echo **/*.txt`
setopt EXTENDED_GLOB;

# Allow `cd` without typing `cd`
setopt AUTO_CD;

# Initialize completion system
mkdir -p "$XDG_CACHE_HOME/zsh"
autoload -Uz compinit && compinit -d "$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"

# Case-insensitive completion
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}';

# Tab menu selection (Enhancement over bash's show-all-if-ambiguous)
zstyle ':completion:*' menu select

# If there are more than 200 possible completions for a word, ask to show them all (Same as completion-query-items 200)
export LISTMAX=200

# Immediately add a trailing slash to directory paths (Same as mark-symlinked-directories on)
setopt MARK_DIRS

# Add tab completion for SSH hostnames based on ~/.ssh/config, ignoring wildcards
if [ -e "$HOME/.ssh/config" ]; then
	h=()
	if [[ -r ~/.ssh/config ]]; then
		h=($h ${${${(@M)${(f)"$(cat ~/.ssh/config)"}:#Host *}#Host }:#*[*?]*})
	fi
	if (( ${#h} > 0 )); then
		zstyle ':completion:*:ssh:*' hosts $h
		zstyle ':completion:*:scp:*' hosts $h
		zstyle ':completion:*:sftp:*' hosts $h
	fi
fi

# mise
if which mise &> /dev/null; then
	eval "$(mise activate zsh)";
fi;

# direnv
if command -v direnv >/dev/null 2>&1; then
	eval "$(direnv hook zsh)"
fi

# sdkman
[[ -n "${SDKMAN_DIR:-}" && -s "${SDKMAN_DIR}/bin/sdkman-init.sh" ]] && source "${SDKMAN_DIR}/bin/sdkman-init.sh"

# Initialize the prompt after tools that modify PATH or install shell hooks.
# Keep the existing prompt until Starship and its configuration are deployed.
if command -v starship >/dev/null 2>&1 && [[ -r "${STARSHIP_CONFIG:-}" ]]; then
	eval "$(starship init zsh)"
else
	source "${ZDOTDIR}/.zsh_prompt"
fi

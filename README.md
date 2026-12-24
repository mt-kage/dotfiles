# dotfiles
dotfiles for mt-kage.

## Install

### macOS

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/mt-kage/dotfiles/main/scripts/install.sh)"
```

### WSL (Ubuntu)

```bash
# Prerequisites
sudo apt update && sudo apt install -y curl git

# Run installer
bash -c "$(curl -fsSL https://raw.githubusercontent.com/mt-kage/dotfiles/main/scripts/install.sh)"
```

## Update

```bash
dot-update
```

On macOS, both install and update also point iTerm2 at `iTerm/` and build the Dock
from `scripts/dock.sh`. The Dock is rebuilt only when that script or the set of
installed apps changes, so manual changes otherwise survive an update. Rebuild it
at any time with `bash scripts/dock.sh`.

Existing files that conflict with managed links are backed up under
`$XDG_STATE_HOME/dotfiles/backups/` before deployment. Preview deployment
without changing files with:

```bash
bash scripts/lib/deploy.sh --dry-run
```

Tool versions and download checksums are recorded in `config/mise/mise.lock`.
Refresh them intentionally with `mise lock --global --bump`.

## Shell prompt

Bash and Zsh use Starship with a shared two-line Solarized configuration in
`config/starship/starship.toml`. No Nerd Font is required. The prompt shows the
username, full path (with `~` for home), Git branch or detached commit, and Git
status. It also shows a hostname over SSH, Git operations and tracking-branch
distance, an active Python virtual environment, and versions of Python,
Node.js, Go or Java in matching project directories. Commands taking at least
three seconds show their duration. The `$` turns red after a failed command.

For an existing installation, install Starship and deploy its configuration:

```bash
brew install starship
bash scripts/lib/deploy.sh
```

Open a new terminal after deployment. `dot-update` does not install new Brewfile
packages. Shells use the previous prompt if Starship or its configuration is
missing, so other machines can be migrated independently.

`STARSHIP_CONFIG` points to `$XDG_CONFIG_HOME/starship/starship.toml`, and logs go
under `$XDG_CACHE_HOME/starship`. Use `starship timings` in a project directory to
investigate slow rendering. In WSL, Git status can be slow under `/mnt/c/`; prefer
projects in the Linux filesystem or disable `[git_status]` when needed.

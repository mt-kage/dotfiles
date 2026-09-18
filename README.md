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

Existing files that conflict with managed links are backed up under
`$XDG_STATE_HOME/dotfiles/backups/` before deployment. Preview deployment
without changing files with:

```bash
bash scripts/lib/deploy.sh --dry-run
```

Tool versions and download checksums are recorded in `config/mise/mise.lock`.
Refresh them intentionally with `mise lock --global --bump`.

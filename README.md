# dotfiles

Personal dotfiles for macOS development environment.

## Prerequisites

- macOS
- [Homebrew](https://brew.sh/) and packages from [tic40/brewfiles](https://github.com/tic40/brewfiles)
- Git

## What's included

| Tool | Description |
|------|-------------|
| Git | Version control config, aliases and global hooks (gitleaks secret scan) |
| Zsh | Shell config with sheldon plugins |
| Neovim | Editor with built-in `vim.pack`, Treesitter, blink.cmp and fzf-lua |
| Ghostty | Terminal emulator |
| Herdr | Terminal workspace manager for AI coding agents |
| Starship | Shell prompt |
| Mise | Runtime version manager |
| Claude Code | AI assistant config |
| SSH | GitHub SSH config |
| macOS | System defaults (keyboard, trackpad, Finder, Dock) |

## Install

```bash
git clone https://github.com/tic40/dotfiles ~/ghq/github.com/tic40/dotfiles
cd ~/ghq/github.com/tic40/dotfiles
make install
```

## Commands

```bash
make help     # Show all commands
make install  # Install all dotfiles
make clean    # Remove installed symlinks
```

## Individual install

```bash
make git       # ~/.gitconfig, ~/.gitignore_global, ~/.config/git/hooks (gitleaks pre-commit)
make zsh       # ~/.zshrc, ~/.config/sheldon/plugins.toml
make neovim    # ~/.config/nvim/
make ssh       # ~/.ssh/config
make ghostty   # ~/.config/ghostty/
make herdr     # ~/.config/herdr/config.toml
make mise      # ~/.config/mise/
make starship  # ~/.config/starship.toml
make macos     # Apply macOS defaults (keyboard, trackpad, Finder, Dock, battery %)
make claude    # ~/.claude/{CLAUDE.md,skills}, seed settings.json from template, register trello MCP
```

## Neovim plugins

Plugins are managed by the built-in `vim.pack` (Neovim 0.12+) and declared in
`neovim/lua/plugins.lua`. Revisions are pinned in `neovim/nvim-pack-lock.json`;
missing plugins are installed at those revisions on first launch.

```vim
:lua vim.pack.update()   " review updates, then :write to apply or :quit to cancel
:lua vim.pack.del({ 'name' })   " remove a plugin after deleting it from plugins.lua
```

Commit `nvim-pack-lock.json` after updating.

## SSH setup

Generate a new key per machine instead of copying one. `make ssh` creates
`~/.ssh/github_tic40` if missing and registers it with `gh ssh-key add`
(requires `gh auth login`; otherwise it prints the command to run later).

When retiring a machine, delete its key at GitHub → Settings → SSH keys.

## Secrets setup

Secrets are not committed to this repository. Machine-specific tokens go in
`~/.zshrc.local` (sourced automatically by `~/.zshrc`, not tracked by git).

## Local overrides

- `~/.zshrc.local` - Machine-specific shell config and secrets (sourced automatically)
- `~/.claude/settings.json` - Machine-local Claude Code settings. Seeded once from `claude/settings.template.json`, then left alone (herdr and Claude Code rewrite it, and it may hold work-specific `autoMode` config that must not be committed)

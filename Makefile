.PHONY: help install all git zsh neovim ssh ghostty herdr mise starship claude macos clean

DOTFILES := $(CURDIR)

# <repo path>:<path under $HOME>
git_LINKS      := git/gitconfig:.gitconfig git/gitignore_global:.gitignore_global git/hooks:.config/git/hooks
zsh_LINKS      := zsh/zshrc:.zshrc sheldon/plugins.toml:.config/sheldon/plugins.toml
neovim_LINKS   := neovim:.config/nvim
ssh_LINKS      := ssh/config:.ssh/config
SSH_KEY        := $(HOME)/.ssh/github_tic40
ghostty_LINKS  := ghostty/config:.config/ghostty/config
herdr_LINKS    := herdr/config.toml:.config/herdr/config.toml
mise_LINKS     := mise/config.toml:.config/mise/config.toml mise/default-gems:.default-gems
starship_LINKS := starship/starship.toml:.config/starship.toml
claude_LINKS   := claude/CLAUDE.md:.claude/CLAUDE.md claude/skills:.claude/skills

GROUPS := git zsh neovim ssh ghostty herdr mise starship claude
ALL_LINKS := $(foreach g,$(GROUPS),$($(g)_LINKS))

# $(call link_group,name): symlink every pair in name_LINKS, backing up real files first
define link_group
	@echo "Installing $(1) config..."
	@for pair in $($(1)_LINKS); do \
	  src="$(DOTFILES)/$${pair%%:*}"; dest="$(HOME)/$${pair#*:}"; \
	  mkdir -p "$$(dirname "$$dest")"; \
	  if [ -e "$$dest" ] && [ ! -L "$$dest" ]; then \
	    bak="$$dest.bak.$$(date +%Y%m%d%H%M%S)"; mv "$$dest" "$$bak"; echo "  backed up $$dest -> $$bak"; \
	  fi; \
	  ln -sfn "$$src" "$$dest"; echo "  $$dest -> $$src"; \
	done
endef

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

install: all ## Install all dotfiles (alias for all)

all: $(GROUPS) ## Install all dotfiles
	@echo "Done!"

git: ## Install git config
	$(call link_group,git)

zsh: ## Install zsh config
	$(call link_group,zsh)

neovim: ## Install neovim config
	$(call link_group,neovim)

ssh: ## Install ssh config
	@mkdir -p ~/.ssh && chmod 700 ~/.ssh
	$(call link_group,ssh)
	@if [ -f "$(SSH_KEY)" ]; then \
	  echo "  $(SSH_KEY) exists, skipped key generation"; \
	else \
	  ssh-keygen -t ed25519 -C "$$(hostname -s)-$$(date +%Y%m)" -f "$(SSH_KEY)" && \
	  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then \
	    gh ssh-key add "$(SSH_KEY).pub" --title "$$(hostname -s)"; \
	  else \
	    echo "  gh not ready. Register later: gh ssh-key add $(SSH_KEY).pub --title $$(hostname -s)"; \
	  fi; \
	fi

ghostty: ## Install ghostty config
	$(call link_group,ghostty)

herdr: ## Install herdr config
	$(call link_group,herdr)

mise: ## Install mise config
	$(call link_group,mise)

starship: ## Install starship config
	$(call link_group,starship)

claude: ## Install Claude Code config
	$(call link_group,claude)
	@if [ -L "$(HOME)/.claude/settings.json" ] || [ ! -e "$(HOME)/.claude/settings.json" ]; then \
	  rm -f "$(HOME)/.claude/settings.json"; \
	  cp "$(DOTFILES)/claude/settings.template.json" "$(HOME)/.claude/settings.json"; \
	  echo "  copied settings.template.json -> ~/.claude/settings.json"; \
	else echo "  kept existing ~/.claude/settings.json (template: claude/settings.template.json)"; fi
	@echo "Registering user-scope MCP servers (tokens read from env at runtime)..."
	@if command -v claude >/dev/null 2>&1; then \
	  claude mcp remove -s user trello >/dev/null 2>&1 || true; \
	  claude mcp add-json -s user trello '{"type":"stdio","command":"pnpm","args":["dlx","@delorenj/mcp-server-trello"],"env":{"TRELLO_API_KEY":"$${TRELLO_API_KEY}","TRELLO_TOKEN":"$${TRELLO_TOKEN}"}}' && \
	  echo "  trello registered (set TRELLO_API_KEY / TRELLO_TOKEN in ~/.zshrc.local)" || \
	  { echo "  trello MCP registration failed" >&2; exit 1; }; \
	else echo "  claude CLI not found, skipped MCP registration"; fi

macos: ## Apply macOS defaults (not included in all)
	@bash $(DOTFILES)/macos/defaults.sh

clean: ## Remove installed symlinks (real files are left untouched)
	@echo "Removing symlinks..."
	@for pair in $(ALL_LINKS); do \
	  f="$(HOME)/$${pair#*:}"; \
	  if [ -L "$$f" ]; then rm "$$f"; elif [ -e "$$f" ]; then echo "  skipped (not a symlink): $$f"; fi; \
	done
	@echo "Clean complete"

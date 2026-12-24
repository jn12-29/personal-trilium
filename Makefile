.PHONY: status install-server start stop serve setup-client install-client configure-client install-skill

COMPOSE := docker compose --env-file "$(HOME)/.config/personal-trilium/server.env"

status:
	$(COMPOSE) ps
	tailscale serve status

install-server:
	$(COMPOSE) pull

start:
	$(COMPOSE) up -d --wait

stop:
	$(COMPOSE) stop

# Enable persistence once, after completing the local setup wizard.
serve:
	@address=$$($(COMPOSE) port trilium 8080) && \
		tailscale serve --bg --tcp=$${address##*:} tcp://$$address

setup-client: install-client install-skill
	@./client/configure --reuse
	@echo 'Trilium is connected. Start a new agent session to load the skill.'
	@command -v trilium >/dev/null || echo 'Add $$HOME/.local/bin to the agent PATH.'

install-client:
	./client/install

configure-client:
	./client/configure

SKILL_DIR := $(or $(CODEX_HOME),$(HOME)/.codex)/skills

install-skill:
	mkdir -p "$(SKILL_DIR)"
	ln -sfn "$(CURDIR)/skills/trilium" "$(SKILL_DIR)/trilium"

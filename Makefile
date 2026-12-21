.PHONY: status install-server start stop serve install-client configure-client install-skill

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

install-client:
	./client/install

configure-client:
	./client/configure

SKILL_DIR := $(or $(CODEX_HOME),$(HOME)/.codex)/skills

install-skill:
	mkdir -p "$(SKILL_DIR)"
	ln -sfn "$(CURDIR)/skills/trilium" "$(SKILL_DIR)/trilium"

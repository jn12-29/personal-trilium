.PHONY: status install-server start stop serve install-client configure-client install-skill

status:
	docker compose ps
	tailscale serve status

install-server:
	docker compose pull

start:
	docker compose up -d --wait

stop:
	docker compose stop

# Enable persistence once, after completing the local setup wizard.
serve:
	@address=$$(docker compose port trilium 8080) && \
		tailscale serve --bg --tcp=$${address##*:} tcp://$$address

install-client:
	./client/install

configure-client:
	./client/configure

SKILL_DIR := $(or $(CODEX_HOME),$(HOME)/.codex)/skills

install-skill:
	mkdir -p "$(SKILL_DIR)"
	ln -sfn "$(CURDIR)/skills/trilium" "$(SKILL_DIR)/trilium"

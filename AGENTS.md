# personal-trilium

This repository manages the official Trilium container, the upstream CLI and the Codex skill. Keep the deployment thin. Use native Trilium features for note organization. A repository edit does not authorize changes to the live library.

For client setup on another device, follow [新设备一键接入](README.md#新设备一键接入). Run `make setup-client </dev/null` as the agent's OS user. If credentials are missing, give the user the local terminal command with the checkout path. Never request a token in chat.

## Public repository, private deployment

- Treat all tracked files, examples and commit messages as public. Use synthetic values. Keep real endpoints, tailnet addresses, hostnames, credentials, private note content, note IDs and backups out of Git. Check the staged diff for these before committing.
- Keep the deployment schema in `compose.yaml` and sample values in `server.env.example`. Make reads the actual `~/.config/personal-trilium/server.env`. Never load the example as a startup default or overwrite an existing configuration with it.
- When changing startup settings, update the example and README together. Preserve the live Compose project name and volume. Compare resolved configurations locally without printing private values. Use `docker compose --env-file server.env.example config --quiet` to validate the example without starting a service.

## Maintaining the skill

- Read the upstream manual and references from the installed CLI package. Keep only the entry point and verified additions in `skills/trilium/SKILL.md`.
- Keep personal workflow choices in the Trilium note linked from `root` by `~personalConventions`. Keep personal setup and usage notes in the library. Document installation and recovery in the repository so they are available offline.
- Separate mechanisms from preferences. Calendar date handling belongs in the skill. Which tasks deserve calendar entries belongs in the personal conventions.
- Record durable guidance that changes future decisions. Update each rule in one place. Omit session history and one-off exceptions.

## Upstream dependencies

- Pin the official image in `compose.yaml` and keep the optional `upstream/Trilium` submodule at the matching release. Pin the CLI in `client/install`. Keep local configuration in the launcher and deployment files.

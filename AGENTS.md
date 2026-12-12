# AGENTS.md

- Edit the chezmoi source under `home/` (see `.chezmoiroot`). Keep changes idempotent and preserve source attributes such as `private_`, `executable_`, and `create_`. Shared template fragments live in `home/.chezmoitemplates/`.
- Keep keys, secrets, and real account details out of Git. Git identities, SSH host fragments, signing principals, and Zsh overrides are machine-local. Keep the tracked `create_` starters for these files and exclude local copies via `.gitignore`. Use `.chezmoiignore` for paths chezmoi should skip entirely.
- Keep Git identity, SSH agent, signing, and package choices independent. An empty `personal_email` means no personal identity. Read persisted `[data]` values with `get` and appropriate defaults. Use one `install_*` flag per bundle and guard its dependent tooling with the same flag. Put constants in plain files.
- Use `.chezmoi.os` to guard platform-specific templates, scripts, and target paths. Write Bash scripts with `#!/bin/bash` and `set -eufo pipefail`, check tool availability, and make unsupported OS branches exit successfully.
- Keep SSH host settings in local fragments and share socket resolution through `ssh_agent_socket.tmpl`. Put shared variables and `PATH` in `env.zsh.tmpl` and interactive settings in `dot_zshrc.tmpl`. Load the shared environment once, after `path_helper` for macOS login shells.

## Validate changes

- Render affected templates with `chezmoi execute-template`. Check rendered shell code with `bash -n`, `sh -n`, or `zsh -n` as appropriate.
- Use `chezmoi status`, `chezmoi apply --dry-run`, and targeted diffs of non-sensitive files. On a fresh macOS destination, pass `--exclude=scripts` until `~/Brewfile` exists. Run a real apply only when the user asks.
- Run `gitleaks dir . --redact` when available. Keep secrets and private diff output out of logs.

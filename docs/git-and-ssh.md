# Git and SSH

Start with the [README](../README.md#connect-git-to-github) for a single GitHub account. Use this guide to change agents, configure work accounts or servers, or migrate an existing machine.

## Switch SSH agents

Set `ssh_agent` under `[data]` in `~/.config/chezmoi/chezmoi.toml`.

| Agent | How SSH finds the key |
| --- | --- |
| `none` | `IdentityFile` points to a private key on disk. |
| `bitwarden` | Bitwarden's desktop agent. The default socket is for the App Store build on macOS and `~/.bitwarden-ssh-agent.sock` on Linux. |
| `1password` | 1Password's desktop agent. The default is its macOS group container socket or `~/.1password/agent.sock` on Linux. |
| `session` | `SSH_AUTH_SOCK` points to an agent already running in your session. |
| `custom` | Set `ssh_agent_socket` to an absolute path to the agent's socket. |

An agent's socket is the local path programs use to contact it. To change the default for Bitwarden or 1Password, set `ssh_agent_socket` to the absolute path for your build. For example, the Bitwarden DMG uses `.bitwarden-ssh-agent.sock` in your home directory. Clear the override to restore the default. [Bitwarden's socket paths](https://bitwarden.com/help/ssh-agent/).

Run `chezmoi apply` to refresh the rendered SSH examples and Zsh environment. Then edit each active `~/.ssh/config.d/*.conf` fragment you want to switch. Chezmoi only creates the personal fragment once, so subsequent changes to `[data]` need this local edit too.

- For a fixed socket, set `IdentityAgent` to its absolute path in the host block. For a session agent, use `IdentityAgent SSH_AUTH_SOCK`. In either case, set `IdentityFile` to the matching public authentication key and keep `IdentitiesOnly yes`.
- For a local private key, remove the host's `IdentityAgent` line so it inherits the shared `IdentityAgent none`, and set `IdentityFile` to the private key's path.
- If you sign commits, update `user.signingkey` in the relevant Git identity. A path to a `.pub` file needs the matching private key in the agent. A private key path lets Git sign directly.

The shared SSH config loads active `.conf` files before its defaults. The `.conf.example` files are templates for local copies. Open a new Zsh terminal after editing the agent settings. `ssh-add -l` checks the agent exposed through `SSH_AUTH_SOCK`, which Git uses for agent-backed signing. Use `ssh -G` to inspect the effective connection settings for a specific host.

```sh
ssh -G github-personal | grep -E '^(hostname|user|port|identityagent|identityfile|identitiesonly) '
```

## Add a work identity

If you use the same GitHub account for work and personal projects, use the same SSH alias. Set up a separate Git identity if you need a work email or signing key. If your organization requires SSO, authorize your authentication key for it in GitHub.

For a separate work account, the following example uses `acme` as a local label and `ACME` as the organization name on GitHub. Replace both when configuring your account.

1. Copy the Git identity and SSH host examples to local files.

   ```sh
   cp -i ~/.config/git/identities/org-slug.example ~/.config/git/identities/acme
   cp -i ~/.ssh/config.d/github-org.conf.example ~/.ssh/config.d/github-acme.conf
   chmod 600 ~/.config/git/identities/acme ~/.ssh/config.d/github-acme.conf
   ```

2. Set your work name, email, and, if enabled, signing key in `~/.config/git/identities/acme`. Edit the SSH fragment to use `Host github-acme` and your work authentication key. Add the public authentication key to the work GitHub account. If you also sign commits, add its separate signing public key to the GitHub account and to `~/.ssh/allowed_signers`, following the [README signing steps](../README.md#verify-a-signed-commit).
3. Add these rules to `~/.config/git/config.local`. Keep the final slash in the directory condition so Git also matches repositories inside that directory.

   ```gitconfig
   [includeIf "gitdir:~/Dev/Projects/acme/"]
       path = identities/acme

   [url "git@github-acme:ACME/"]
       insteadOf = git@github.com:ACME/
       insteadOf = ssh://git@github.com/ACME/
   ```

4. Clone your work repositories under `~/Dev/Projects/acme/`. `includeIf` chooses the author and signing key based on the checkout directory. `insteadOf` rewrites GitHub SSH URLs for the organization to use your work account's SSH alias. If you share a GitHub account, the `includeIf` block is enough. Add a `url` block per organization when a separate work account spans multiple organizations.

Outside work directories, Git falls back to the personal identity included by `config.local`. On a work-only machine, that identity starts as commented examples. Set up the work identity before committing, since the shared Git config requires an explicit name and email.

Run these checks from a work checkout before committing.

```sh
git config --show-origin --get user.name
git config --show-origin --get user.email
git config --show-origin --get user.signingkey
git remote get-url origin
ssh -T github-acme
```

### GitHub Enterprise Server

Copy `github-org.conf.example` to `ghe-acme.conf` in `~/.ssh/config.d/`. Set `Host ghe-acme`, the instance's `HostName` and `User` from its SSH clone URL, and `Port` if needed. Set `IdentityFile` for the intended key and register its public key on the instance. Use the alias in clone URLs, such as `git@ghe-acme:ACME/repository.git`, or add an `insteadOf` rule matching the original URL prefix, including any explicit port. Use the same `includeIf` pattern for the commit identity.

### A server

Copy `ovh.conf.example` to `ovh.conf` in `~/.ssh/config.d/`. Replace the example hosts, login, and identity path with values from your hosting provider. Add the public key to the remote user's `authorized_keys` using your provider or provisioning setup. Test the chosen alias with `ssh -G` before connecting.

### Remove a work identity

Back up local files if you need them later. Remove the work account's `includeIf` and `url` rules, Git identity, SSH fragment, and public-key files. Revoke its GitHub keys when appropriate. Keep its `allowed_signers` entry for as long as you want Git to verify old signatures locally. Update any retained repository that still points to the old SSH alias.

## Backup and migration

Back up local Git identities, SSH fragments, signing principals, and shell overrides in encrypted storage. Keep private keys in the vault or in a separate encrypted backup. On a replacement machine, initialize and apply the dotfiles, restore the local files, then check the selected keys and accounts with the commands above. Keep local SSH fragments and Git identities at mode `600` and their directories at mode `700`.

For older setups, merge `config-local` and any `config-personal`, `config.personal`, or `config.work` settings into `~/.config/git/config.local` and the relevant identity files. Rename `~/.ssh/config.d/personal.conf` to `github-personal.conf` if the new file is absent. If both exist, merge their settings into the new file. Give existing GitHub fragments their own `HostName github.com`, `User git`, and key settings, including an explicit `IdentityAgent` for hosts that use an agent. Verify each alias after applying.

## Keep secrets out of Git

Use `chezmoi add` only for files you intend to track. The generated chezmoi configuration rejects detected secrets, and the repository's [`.gitignore`](../.gitignore) excludes common key files and machine-local configuration. Keep work account details, SSH keys, tokens, and local identity files out of the source tree. Public keys can still reveal which accounts or organizations are associated with a machine.

The global Git pre-commit hook uses `gitleaks git --staged --redact` to scan changes prepared for a commit. It also runs the repository's own executable pre-commit hook if one is present in its Git hooks directory. Projects that set their own `core.hooksPath`, such as some Husky or Lefthook setups, use that path instead. You can scan the dotfiles source directly with `gitleaks dir . --redact`.

If a credential reaches Git, revoke or rotate it immediately. Deleting the file leaves earlier copies in Git history. Check where the credential may have been used or copied, coordinate any history cleanup with collaborators, and re-scan with `gitleaks git --redact`.

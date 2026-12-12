# Dotfiles

This repository sets up a development environment for web, mobile, and software projects. It uses [chezmoi](https://www.chezmoi.io/) to copy and adapt configuration files, often called *dotfiles*, from a Git repository into your home directory.

macOS gets the full setup, including Homebrew packages and optional system preferences. Linux shares the Zsh, Git, SSH, and development tool configuration. You can use this repository as a starting point for your own setup.

## Set up a machine

Run the commands below in your terminal. In a path, `~` means your home directory.

### 1. Prepare the machine

- **macOS.** Run `xcode-select --install` and finish the installer. This provides developer tools such as Git. Sign in to the Mac App Store if you want Homebrew to install the App Store apps listed in the [Brewfile](home/Brewfile.tmpl).
- **Linux.** Install Git, curl, Zsh, and an OpenSSH client with your distribution's package manager. See [Linux](#linux) for development tools and the Git hook.

### 2. Install and initialize chezmoi

If chezmoi is already installed, start at `chezmoi init`. The [official installer](https://www.chezmoi.io/install/) below puts the binary in `~/.local/bin`. The `export` line makes it available in the current terminal.

```sh
sh -c "$(curl -fsLS https://get.chezmoi.io)" -- -b "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

chezmoi init https://github.com/YOUR-USERNAME/dotfiles.git
```

Replace the example URL with the HTTPS clone URL of this repository or your fork (your own copy on GitHub). If the repository is private, [set up GitHub HTTPS credentials](https://docs.github.com/en/get-started/git-basics/caching-your-github-credentials-in-git) before running `init`. This lets you download the dotfiles before configuring SSH.

Chezmoi asks for your personal Git email and name. These appear on your commits. Use an email associated with your GitHub account, including your GitHub-provided private email address if you prefer. Leave the email blank on a work-only machine and [set up a work identity](docs/git-and-ssh.md#add-a-work-identity) before committing.

Use the table to choose your answers for the SSH agent and signing prompts.

| Setup | SSH agent | Sign commits and tags? |
| --- | --- | --- |
| [Bitwarden with SSH signing](#bitwarden-with-ssh-signing) (recommended) | `bitwarden` | Yes |
| [Local SSH key](#local-ssh-key) | `none` | No to start. Signing is optional. |
| [HTTPS without SSH](#https-without-ssh) | `none` | No |

On macOS, you can separately opt in to PHP (Apache, MariaDB, and PHP versions), work apps (Mattermost, Teams, WireGuard), and media apps (such as Transmission and iMovie). The [Brewfile](home/Brewfile.tmpl) lists the base packages and the contents of each bundle.

### 3. Preview and apply

Back up any existing Git, SSH, or shell configurations you want to keep. Then run the preview commands below.

```sh
chezmoi status --exclude=scripts
chezmoi apply --dry-run --exclude=scripts
chezmoi diff ~/.zshrc ~/.config/git/config
```

`status` lists affected files. A dry run simulates the update. A targeted `diff` shows the lines that would change. Keep diffs of files containing credentials or personal data out of shared logs.

On macOS, apply the package list first. The package script reads the copy at `~/Brewfile`, so the preview above excludes scripts while that file may be missing.

```sh
chezmoi apply ~/Brewfile
```

On either system, run the full apply from your terminal.

```sh
chezmoi apply
```

On macOS, the scripts ask before applying system preferences, installing packages, and checking for the Xcode Command Line Tools. You can run, skip, or quit at each prompt. If you skip an install or it ends with missing packages, you can run `brew bundle --file="$HOME/Brewfile"` once Homebrew is available. The [macOS preferences checklist](docs/macos-preferences.md) covers the optional manual settings.

Open a new terminal to load the Zsh environment. If your terminal uses a different shell, start Zsh with `zsh -l`. If you installed mise, run `mise install` to install the development tools listed in the [mise config](home/dot_config/mise/config.toml), such as Node.js and Python.

### Linux

Install [mise](https://mise.jdx.dev/) if you want the project's development tools, and install `gitleaks` separately. The global Git hook uses `gitleaks` to scan changes for secrets before each commit. It blocks the commit if the tool is missing. On macOS, the Brewfile installs it.

## Connect Git to GitHub

**SSH** lets Git authenticate to GitHub with a key pair. Keep the **private key** on your machine or in your vault. Share only the **public key**, usually stored in a file ending in `.pub`.

An **SSH agent** is a program that uses your private keys on behalf of tools like SSH and Git. **Signing** uses a key to put a verifiable signature on a commit or tag. The name and email recorded on a commit, the account used to connect to GitHub, and the signing key are set separately.

### Bitwarden with SSH signing

1. Open the Bitwarden desktop app, sign in, and enable its [SSH agent](https://bitwarden.com/help/ssh-agent/). On macOS, this repository defaults to the App Store version's agent. For the DMG or other distributions, see [agent settings](docs/git-and-ssh.md#switch-ssh-agents).
2. Create two Ed25519 SSH key items in Bitwarden. Use one for GitHub authentication and one for Git signing.
3. Run `install -d -m 700 ~/.ssh/public`. Save each public key as one line in the matching file below. You can use `nano ~/.ssh/public/github-personal.pub` for the first file. Paste the key, press Control+O then Enter to save, and press Control+X to exit. Repeat for the signing key.

   | Purpose | File | Key type on GitHub |
   | --- | --- | --- |
   | Authentication | `~/.ssh/public/github-personal.pub` | Authentication Key |
   | Signing | `~/.ssh/public/github-personal-signing.pub` | Signing Key |

4. In GitHub, open **Settings → SSH and GPG keys → New SSH key**. Add each public key with the type shown above. See [GitHub's key setup guide](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account).
5. In a new Zsh terminal, run `ssh-add -l` to list the keys available from the agent. Then [test your SSH connection](#test-your-ssh-connection) and [verify a signed commit](#verify-a-signed-commit).

### Local SSH key

With `ssh_agent = "none"`, the starter configuration uses a private key at `~/.ssh/id_github-personal`. If you already have a key, set `IdentityFile` in `~/.ssh/config.d/github-personal.conf` to its path. To create a key, run the following and choose a passphrase when prompted. Keep an existing key if asked to overwrite it.

```sh
ssh-keygen -t ed25519 -f ~/.ssh/id_github-personal
cat ~/.ssh/id_github-personal.pub
```

Copy the displayed public key to **Settings → SSH and GPG keys → New SSH key** on GitHub as an **Authentication Key**. Then [test your SSH connection](#test-your-ssh-connection).

If you also want signing, generate a separate key with `ssh-keygen -t ed25519 -f ~/.ssh/id_github-personal-signing` and add its `.pub` file to GitHub as a **Signing Key**. In the `[user]` section of `~/.config/git/identities/personal`, set `signingkey = ~/.ssh/id_github-personal-signing` so Git can sign directly with the private key file. Set `enable_git_signing = true` in the [machine settings](#machine-settings), apply, and [verify a signed commit](#verify-a-signed-commit).

### HTTPS without SSH

Choose `none` for the agent and leave signing off. On GitHub, open the repository's **Code** menu and copy its **HTTPS** URL for `git clone`. If you need to sign in, run `gh auth login`, choose HTTPS, and allow GitHub CLI to configure Git credentials. The Brewfile installs `gh` on macOS. GitHub also documents how to use [Git Credential Manager](https://docs.github.com/en/get-started/git-basics/caching-your-github-credentials-in-git).

For an existing checkout, run `git remote -v` inside it to check how it connects. To switch the `origin` remote to HTTPS, use the command below with the URL from GitHub.

```sh
git remote set-url origin https://github.com/YOUR-USERNAME/YOUR-REPO.git
```

### Test your SSH connection

```sh
ssh -T github-personal
```

On the first connection, compare the displayed fingerprint with [GitHub's published SSH fingerprints](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints) before accepting. A successful response names your GitHub account and says that GitHub doesn't provide shell access. GitHub normally returns exit status 1 for this test. You can now clone with the SSH URL from the repository's **Code** menu. [GitHub's SSH test guide](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/testing-your-ssh-connection).

### Verify a signed commit

For local verification, add the following line to `~/.ssh/allowed_signers`. Replace the email with your Git commit email and replace the example key with the full contents of the **signing** public key file (the file ending in `-signing.pub`). This tells Git which key to trust when it verifies signatures on this machine.

```text
you@example.com namespaces="git" ssh-ed25519 AAAA_REPLACE_WITH_SIGNING_PUBLIC_KEY
```

With `gitleaks` installed, try a commit in a temporary repository. Its signature should show as good when you inspect the log.

```sh
test_repo="$(mktemp -d)"
git -C "$test_repo" init
git -C "$test_repo" commit --allow-empty -m "Test SSH signing"
git -C "$test_repo" log -1 --show-signature
```

GitHub checks signatures separately using the **Signing Key** you uploaded. Look for its **Verified** badge after pushing a signed commit. [GitHub signature verification](https://docs.github.com/en/authentication/managing-commit-signature-verification/about-commit-signature-verification).

## Maintain the setup

### Machine settings

Edit `~/.config/chezmoi/chezmoi.toml` under `[data]` to change the SSH agent, Git signing, or package bundles. Preview and run `chezmoi apply`. The next `chezmoi init` keeps your saved choices.

Chezmoi creates the following files once so you can edit them on each machine.

| Local file | Use it to change |
| --- | --- |
| `~/.config/git/identities/personal` | Your Git name, email, and signing key |
| `~/.config/git/config.local` | Git identity selection and remote URL rules |
| `~/.ssh/config.d/github-personal.conf` | The key and agent SSH uses to connect to GitHub |
| `~/.ssh/allowed_signers` | The public keys Git trusts for local signature verification |
| `~/.config/zsh/env.local.zsh` | Extra environment variables or paths for this machine |

Keep these files, private keys, and work account details out of Git. When you change agents on an existing setup, also [update the local SSH fragment](docs/git-and-ssh.md#switch-ssh-agents).

Zsh loads `env.local.zsh` after the shared `env.zsh`. If you override `DEV` there, also set `SCRIPTS` and update `PATH` since the shared file has already set those values.

### Change or update managed dotfiles

The editable source is in [`home/`](home/). For example, chezmoi turns `home/dot_zshrc.tmpl` into `~/.zshrc`. The `dot_` prefix adds the leading dot, and `.tmpl` marks a template that can adapt to the machine. A `private_` prefix restricts file permissions, `executable_` makes a file runnable, and `create_` creates a file only if it is missing. Scripts in [`home/.chezmoiscripts/`](home/.chezmoiscripts/) run during apply when their rendered content changes.

Use `chezmoi cd` to open a shell in the source repository, or `chezmoi edit ~/.zshrc` to edit the source of a specific file. Review with `chezmoi diff ~/.zshrc` and apply just that file with `chezmoi apply ~/.zshrc`.

To download updates for the whole setup, run `chezmoi update --apply=false`, review the changes, then run `chezmoi apply`.

## More guides

- [Git and SSH](docs/git-and-ssh.md) covers work accounts, GitHub Enterprise, servers, agent changes, migration, and secret scanning.
- [macOS preferences](docs/macos-preferences.md) lists optional system, app, and browser settings.

#!/usr/bin/env zsh

# Generate a git commit message using OpenCode and the commit-message command.
#
# Usage:
#   ai-commit-message.sh [context...]
#
# Example:
#   ai-commit-message.sh
#   ai-commit-message.sh "Refs #42"
#   ai-commit-message.sh "Focus the message on ..."

set -euo pipefail

if ! command -v opencode >/dev/null; then
  echo "opencode not found in PATH" >&2
  exit 1
fi

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Not a git repository" >&2
  exit 1
fi

if [[ -z "$(git status --porcelain)" ]]; then
  echo "Nothing to commit." >&2
  exit 1
fi

if (($#)); then
  command opencode run "/commit-message $*"
else
  command opencode run "/commit-message"
fi

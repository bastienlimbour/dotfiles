#!/bin/bash

# This script compares the installed taps, brews, casks, Mac App Store apps,
# and VS Code extensions with the ones in the Brewfile and prints the differences.
#
# Usage:
#   brew-diff.sh [--file PATH]
#
# Example:
#   brew-diff.sh
#   brew-diff.sh --file ~/Brewfile

set -eufo pipefail

BREWFILE="$HOME/Brewfile"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --file)
            BREWFILE="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: brew-diff.sh [--file PATH]"
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
done

if ! command -v brew >/dev/null; then
    echo "brew is not installed or not in PATH" >&2
    exit 1
fi

if [[ ! -f "$BREWFILE" ]]; then
    echo "Brewfile not found: $BREWFILE" >&2
    exit 1
fi

extract_quoted_name() {
    sed -n 's/^[^"]*"\([^"]*\)".*/\1/p'
}

# Brewfile entries of one type, e.g. brewfile_names brew
brewfile_names() {
    grep -E "^$1 \"" "$BREWFILE" | extract_quoted_name || true
}

# Lines of $1 that are not in $2 (case-insensitive: VS Code IDs vary in case)
missing_from() {
    grep -Fvxif <(printf '%s\n' "$2") <(printf '%s\n' "$1") || true
}

# Same as missing_from, comparing only the first field (Mac App Store ids)
missing_ids_from() {
    awk 'NR == FNR { seen[$1] = 1; next } NF && !($1 in seen)' \
        <(printf '%s\n' "$2") <(printf '%s\n' "$1")
}

print_section() {
    echo "=== $1 ==="
    [[ -n "$2" ]] && echo "$2"
    echo ""
}

# Prints both directions for one category: print_diff LABEL BREWFILE_ITEMS INSTALLED_ITEMS
print_diff() {
    print_section "Missing in local installation - $1" "$(missing_from "$2" "$3")"
    print_section "Missing in Brewfile - $1" "$(missing_from "$3" "$2")"
}

find_vscode_cli() {
    local app_cli="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"

    if command -v code >/dev/null; then
        command -v code
    elif [[ -x "$app_cli" ]]; then
        echo "$app_cli"
    fi
}

skip_notice() {
    print_section "$1" "$2 not found; skipping comparison"
}

BREWFILE_BREWS=$(brewfile_names brew)
BREWFILE_CASKS=$(brewfile_names cask)
BREWFILE_VSCODE=$(brewfile_names vscode)
BREWFILE_MAS=$(sed -n 's/^mas "\(.*\)", id: \([0-9][0-9]*\).*/\2 \1/p' "$BREWFILE")

# Taps are declared explicitly or implied by "user/repo/name" entries
BREWFILE_TAPS=$(
    {
        brewfile_names tap
        printf '%s\n' "$BREWFILE_BREWS" "$BREWFILE_CASKS" | awk -F/ 'NF >= 3 { print $1 "/" $2 }'
    } | sort -u
)

print_diff "Taps" "$BREWFILE_TAPS" "$(brew tap)"
print_diff "Brews" "$BREWFILE_BREWS" "$(brew list --installed-on-request --full-name)"
print_diff "Casks" "$BREWFILE_CASKS" "$(brew list --cask --full-name)"

if VSCODE_CLI=$(find_vscode_cli) && [[ -n "$VSCODE_CLI" ]]; then
    print_diff "VS Code extensions" "$BREWFILE_VSCODE" "$("$VSCODE_CLI" --list-extensions)"
elif [[ -n "$BREWFILE_VSCODE" ]]; then
    skip_notice "VS Code extensions" "VS Code CLI (code)"
fi

if command -v mas >/dev/null; then
    INSTALLED_MAS=$(mas list | sed 's/  *([^)]*)$//')
    print_section "Missing in local installation - Mac App Store apps" "$(missing_ids_from "$BREWFILE_MAS" "$INSTALLED_MAS")"
    print_section "Missing in Brewfile - Mac App Store apps" "$(missing_ids_from "$INSTALLED_MAS" "$BREWFILE_MAS")"
elif [[ -n "$BREWFILE_MAS" ]]; then
    skip_notice "Mac App Store apps" "mas"
fi

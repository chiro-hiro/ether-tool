#!/usr/bin/env bash
set -euo pipefail

# Everything lives in main(), invoked on the last line. If the download is cut
# short, main is never called and a partial script does nothing at all.
main() {
  # Homebrew refuses to run as root, and a root-owned ~/.zshrc would put a
  # user-writable directory at the head of root's PATH.
  if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
    echo "Do not run this as root (Homebrew refuses to run as root). Re-run without sudo." >&2
    exit 1
  fi

  # ── Install Homebrew if missing ────────────────────────────────────────────
  if ! command -v brew &>/dev/null; then
    echo "Installing Homebrew…"
    # Assign first: a failed command substitution in argument position does not
    # trip errexit, so a truncated installer would otherwise run as-is.
    local installer
    installer="$(curl --proto '=https' --proto-redir '=https' -fsSL --retry 3 \
      https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    [[ -n "$installer" ]] || { echo "Empty Homebrew installer; aborting." >&2; exit 1; }
    /bin/bash -c "$installer"

    # Add brew to current session PATH (Apple Silicon vs Intel)
    if [[ -f /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -f /usr/local/bin/brew ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  else
    echo "Homebrew already installed."
  fi

  # ── Install WireGuard ──────────────────────────────────────────────────────
  echo "Installing WireGuard…"
  brew install wireguard-tools

  # ── Install Bash 5 ─────────────────────────────────────────────────────────
  echo "Installing Bash 5…"
  brew install bash

  local brew_bash
  brew_bash="$(brew --prefix)/bin/bash"
  echo "Homebrew Bash installed at: $brew_bash"
  echo "Version: $("$brew_bash" --version | head -1)"

  # ── Configure ~/.zshrc ─────────────────────────────────────────────────────
  ZSHRC="$HOME/.zshrc"
  # touch and >> both follow symlinks; a planted link would redirect these
  # writes to a file of someone else's choosing.
  if [[ -L "$ZSHRC" ]]; then
    echo "$ZSHRC is a symlink; refusing to write through it." >&2
    exit 1
  fi
  touch "$ZSHRC"

  append_if_missing "export PATH=\"$(brew --prefix)/bin:\$PATH\""
  append_if_missing 'alias vpn-on="sudo wg-quick up"'
  append_if_missing 'alias vpn-off="sudo wg-quick down"'

  echo ""
  echo "Done. Run 'source ~/.zshrc' or open a new terminal to apply changes."
  echo "Note: wg-quick still needs a tunnel config in /etc/wireguard — this script does not create one."
}

append_if_missing() {
  local line="$1"
  if ! grep -qxF "$line" "$ZSHRC"; then
    # Ensure existing content ends with a newline before appending
    [[ -s "$ZSHRC" ]] && [[ "$(tail -c 1 "$ZSHRC")" != "" ]] && echo "" >> "$ZSHRC"
    echo "$line" >> "$ZSHRC"
    echo "Added: $line"
  else
    echo "Already present: $line"
  fi
}

main "$@"

#!/usr/bin/env bash
set -euo pipefail

# ── Install Homebrew if missing ──────────────────────────────────────────────
if ! command -v brew &>/dev/null; then
  echo "Installing Homebrew…"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  # Add brew to current session PATH (Apple Silicon vs Intel)
  if [[ -f /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -f /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
else
  echo "Homebrew already installed."
fi

# ── Install WireGuard ────────────────────────────────────────────────────────
echo "Installing WireGuard…"
brew install wireguard-tools

# ── Install Bash 5 ──────────────────────────────────────────────────────────
echo "Installing Bash 5…"
brew install bash

BREW_BASH="$(brew --prefix)/bin/bash"
echo "Homebrew Bash installed at: $BREW_BASH"
echo "Version: $("$BREW_BASH" --version | head -1)"

# ── Configure ~/.zshrc ──────────────────────────────────────────────────────
ZSHRC="$HOME/.zshrc"
touch "$ZSHRC"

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

append_if_missing "export PATH=\"$(brew --prefix)/bin:\$PATH\""
append_if_missing 'alias vpn-on="sudo wg-quick up"'
append_if_missing 'alias vpn-off="sudo wg-quick down"'

echo ""
echo "Done. Run 'source ~/.zshrc' or open a new terminal to apply changes."

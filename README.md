# ether-tool

Small single-file Ethereum tools (wallet validator, vesting dashboard, vault) plus a macOS VPN setup script.

## VPN setup (macOS)

Download over HTTPS, check the digest, then run it. Do not pipe it into a shell,
and do not run it with `sudo` — Homebrew refuses to run as root, and the script
only needs to write to your own `~/.zshrc`.

```bash
curl --proto '=https' --proto-redir '=https' -fsSL \
  https://chiro-hiro.github.io/ether-tool/vpn.sh -o vpn.sh
shasum -a 256 vpn.sh
# expect: ebcaeef352f89db5251c811eb58b51fe3ebe5cb84ba1b341e45786b98d3ee087
bash vpn.sh
```

If the digest does not match, do not run the file.

Why not `curl … | sudo bash`: over plain HTTP any on-path attacker can replace
the script and gets root on the first try, a truncated download executes half a
script, and nothing lets you inspect or pin what actually ran. The digest above
is the only thing tying what you execute to what was reviewed — re-check it
after every update.

The script installs Homebrew (if missing), `wireguard-tools` and `bash`, and
appends a PATH entry plus `vpn-on` / `vpn-off` aliases to `~/.zshrc`. It does
not create a WireGuard tunnel config or any keys — `wg-quick` still needs one.

# desk-bootstrap

**SafeHarbors machine init** — a single idempotent script that sets up a new macOS machine for the SafeHarbors/Shipyard coding desk.

Target: `sustainabilities/desk-bootstrap`

## What it sets up

| Layer | Destination | Source template |
|-------|-------------|-----------------|
| Shell environment | `~/.zshenv` | `templates/zshenv` |
| API keys (template) | `~/.config/shipyard/keys.env` | `templates/keys.env.example` |
| Zed editor | `~/.config/zed/settings.json` | `templates/zed-settings.json` |
| OpenCode (AI coding agent) | `~/.config/opencode/opencode.json` | `templates/opencode.json` |
| OpenCode auth | `~/.local/share/opencode/auth.json` | `templates/opencode-auth.json` |
| NetBird | `/Applications/NetBird.app` | Manual install (documented) |
| CLI tools check | rustup, uv, wasmedge, gh, jq, git, curl | Reports missing |

## New machine checklist

```bash
# 1. Install Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 2. Install core CLI tools
brew install rustup-init uv wasmedge gh jq git curl
rustup-init && rustup default stable

# 3. Clone desk-bootstrap
cd ~/SHAI
git clone git@github.com:sustainabilities/desk-bootstrap.git
cd desk-bootstrap

# 4. Run the bootstrap
chmod +x bootstrap.sh
./bootstrap.sh

# 5. Add your API keys
vim ~/.config/shipyard/keys.env
source ~/.zshenv

# 6. Install NetBird (macOS client)
# Download from: https://github.com/netbirdio/netbird/releases
# Or: brew install --cask netbird

# 7. Verify
# Open Zed (Cmd+,) → check OpenCode agent appears
# Run: opencode → should connect to mlxcel :8080
```

## Dry run

```bash
./bootstrap.sh --dry-run
```

## Idempotency

Safe to re-run. Existing files are never overwritten. Each step reports SKIP if the target file already exists.

## Claims

See [CLAIMS.md](CLAIMS.md) for verifiable assertions and non-claims.

## What this does NOT do

- Does NOT install or configure API key values (secrets are user-provided)
- Does NOT clone product repositories (separate concern)
- Does NOT install Homebrew packages (checks presence only)
- Does NOT start or configure mlxcel server / LM Studio
- Does NOT configure NetBird networking keys

## Providers configured

| Provider | URL | Purpose |
|----------|-----|---------|
| mlxcel | `http://127.0.0.1:8080/v1` | Primary coding engine (ornith-35b-4bit default) |
| shipyard | `http://127.0.0.1:18765/v1` | Desk facade (optional daemon proxy) |
| lmstudio | `http://127.0.0.1:1234/v1` | GGUF bridge / fallback models |
| exo | `http://127.0.0.1:52415/v1` | Cluster plumbing (future, not daily) |
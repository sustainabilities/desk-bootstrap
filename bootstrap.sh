#!/usr/bin/env bash
# desk-bootstrap — SafeHarbors machine init (Zed · OpenCode · Shell · NetBird)
# Repo: sustainabilities/desk-bootstrap
# Idempotent: safe to re-run on an already-configured machine
set -euo pipefail

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
  echo "🧪 DRY RUN — no files will be written"
fi

# ── Paths ──────────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATES_DIR="$SCRIPT_DIR/templates"

ZSHRC="$HOME/.zshenv"
KEYS_ENV="$HOME/.config/shipyard/keys.env"
ZED_SETTINGS="$HOME/.config/zed/settings.json"
OPENCODE_CONFIG="$HOME/.config/opencode/opencode.json"
OPENCODE_AUTH="$HOME/.local/share/opencode/auth.json"

# ── Helpers ────────────────────────────────────────────────────────────
safe_write() {
  local dest="$1"
  local src="$2"
  local label="$3"

  if [[ -f "$dest" ]]; then
    echo "⏭  SKIP $label — already exists at $dest"
    return
  fi

  if $DRY_RUN; then
    echo "🔍 WOULD WRITE $label → $dest"
    return
  fi

  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
  echo "✅ WROTE $label → $dest"
}

# ── Step 1: Shell environment (~/.zshenv) ─────────────────────────────
echo ""
echo "── 1. Shell environment ──"
safe_write "$ZSHRC" "$TEMPLATES_DIR/zshenv" "~/.zshenv"

# ── Step 2: API keys template (secrets manual) ─────────────────────────
echo ""
echo "── 2. API keys template ──"
if [[ -f "$KEYS_ENV" ]]; then
  echo "⏭  SKIP ~/.config/shipyard/keys.env — already exists"
elif $DRY_RUN; then
  echo "🔍 WOULD WRITE ~/.config/shipyard/keys.env.example → $KEYS_ENV (copy + chmod 600)"
else
  mkdir -p "$(dirname "$KEYS_ENV")"
  cp "$TEMPLATES_DIR/keys.env.example" "$KEYS_ENV"
  chmod 600 "$KEYS_ENV"
  echo "✅ WROTE ~/.config/shipyard/keys.env (template — add your real keys)"
  echo "   Then run: source ~/.zshenv"
fi

# ── Step 3: Zed settings ───────────────────────────────────────────────
echo ""
echo "── 3. Zed editor ──"
safe_write "$ZED_SETTINGS" "$TEMPLATES_DIR/zed-settings.json" "~/.config/zed/settings.json"

# ── Step 4: OpenCode config ────────────────────────────────────────────
echo ""
echo "── 4. OpenCode ──"
safe_write "$OPENCODE_CONFIG" "$TEMPLATES_DIR/opencode.json" "~/.config/opencode/opencode.json"
safe_write "$OPENCODE_AUTH" "$TEMPLATES_DIR/opencode-auth.json" "~/.local/share/opencode/auth.json"

# ── Step 5: NetBird ────────────────────────────────────────────────────
echo ""
echo "── 5. NetBird ──"
if [[ -d "/Applications/NetBird.app" ]]; then
  echo "✅ NetBird.app found in /Applications"
else
  echo "📦 NetBird not found. Install manually:"
  echo "   Download: https://github.com/netbirdio/netbird/releases"
  echo "   Or: brew install --cask netbird"
  echo "   (DMG install → /Applications/NetBird.app)"
fi

# ── Step 6: Homebrew essentials (check-only) ───────────────────────────
echo ""
echo "── 6. Homebrew essentials ──"
MISSING=()
for pkg in rustup-init uv wasmedge gh jq git curl; do
  if ! command -v "$pkg" &>/dev/null; then
    MISSING+=("$pkg")
  fi
done
if [[ ${#MISSING[@]} -gt 0 ]]; then
  echo "📦 Missing tools: ${MISSING[*]}"
  echo "   Install with: brew install ${MISSING[*]}"
  echo "   (rustup-init requires: rustup-init && rustup default stable)"
else
  echo "✅ All core CLI tools present"
fi

# ── Step 7: Source shell ───────────────────────────────────────────────
echo ""
echo "── 7. Apply shell ──"
if ! $DRY_RUN; then
  echo "🔁 Source your shell: source ~/.zshenv"
fi

# ── Done ────────────────────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════"
echo " desk-bootstrap complete"
echo " Next steps:"
echo " 1. Edit ~/.config/shipyard/keys.env with your API keys"
echo " 2. source ~/.zshenv"
echo " 3. Open Zed (Cmd+,) → verify OpenCode agent appears"
echo " 4. Run: opencode → should connect to mlxcel :8080"
echo "══════════════════════════════════════════════"
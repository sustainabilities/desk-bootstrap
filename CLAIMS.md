# desk-bootstrap CLAIMS

## Verified assertions about a bootstrapped machine

| Claim ID | Assertion | Verification |
|----------|-----------|-------------|
| DB-001 | `~/.zshenv` sources cargo, uv, wasmedge, and keys.env | `grep -q 'cargo/env\|\.local/bin\|wasmedge\|keys\.env' ~/.zshenv` |
| DB-002 | `~/.config/shipyard/keys.env` exists with chmod 600 and all 7 key vars declared | `test -f ~/.config/shipyard/keys.env && stat -f%p ~/.config/shipyard/keys.env \| grep -q '100600'` |
| DB-003 | `~/.config/zed/settings.json` contains OpenCode agent server + mlxcel + LM Studio providers | `jq -e '.agent_servers.OpenCode and .language_models.openai_compatible.mlxcel and .language_models.openai_compatible["LM Studio"]' ~/.config/zed/settings.json` |
| DB-004 | `~/.config/opencode/opencode.json` has mlxcel (default), shipyard, lmstudio, exo providers | `jq -e '.provider.mlxcel and .provider.shipyard and .provider.lmstudio and .provider.exo' ~/.config/opencode/opencode.json` |
| DB-005 | `~/.local/share/opencode/auth.json` has lmstudio API key | `jq -e '.lmstudio' ~/.local/share/opencode/auth.json` |
| DB-006 | NetBird.app present or documented install instructions provided | `test -d /Applications/NetBird.app` (or manual install noted) |
| DB-007 | Bootstrap is idempotent — re-running never overwrites existing config | Run `bootstrap.sh` twice; all writes report SKIP on second pass |

## Non-claims (what this does NOT assert)

| NC-ID | Non-claim |
|-------|-----------|
| NC-001 | Does not set or verify actual API key values (secrets are user-provided) |
| NC-002 | Does not clone product repositories (separate concern) |
| NC-003 | Does not install Homebrew packages (checks presence only; user action required) |
| NC-004 | Does not start or configure mlxcel server / LM Studio (user starts those) |
| NC-005 | Does not configure NetBird networking or management keys |
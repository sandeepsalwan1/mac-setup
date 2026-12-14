#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=tests/lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

TMP_ROOT="$(dotfiles_test_tmproot install-tools)"
TEST_HOME="$TMP_ROOT/home"
TEST_BIN="$TMP_ROOT/bin"
TEST_PREFIX="$TEST_HOME/.local/share/npm"
TEST_MANIFEST="$TMP_ROOT/npm-globals.txt"
INSTALL_LOG="$TMP_ROOT/npm-install.log"
BRIDGE_LOG="$TMP_ROOT/bridge.log"
BRIDGE_STATE="$TEST_HOME/.chrome-devtools-axi/sessions/named/bridge.pid"
mkdir -p \
	"$TEST_BIN" \
	"$TEST_PREFIX/bin" \
	"$TEST_HOME/.local/bin" \
	"$TEST_HOME/.local/nvm-default/bin"
ln -s "$(command -v jq)" "$TEST_BIN/jq"
ln -s \
	"$TEST_HOME/.local/nvm-default/bin/missing-tool" \
	"$TEST_HOME/.local/bin/missing-tool"
ln -s /opt/user/chrome-devtools-axi "$TEST_HOME/.local/bin/chrome-devtools-axi"

cat >"$TEST_BIN/present-tool" <<'SH'
#!/usr/bin/env bash
printf '%s\n' '1.2.3'
SH
chmod +x "$TEST_BIN/present-tool"

cat >"$TEST_BIN/chrome-devtools-axi" <<'SH'
#!/usr/bin/env bash
if [ "${1:-}" = stop ]; then
	printf '%s\n' "${CHROME_DEVTOOLS_AXI_SESSION-unset}:${CHROME_DEVTOOLS_AXI_PORT-unset}" >>"$BRIDGE_LOG"
	if [ -n "${CHROME_DEVTOOLS_AXI_SESSION:-}" ]; then
		rm -f "$HOME/.chrome-devtools-axi/sessions/$CHROME_DEVTOOLS_AXI_SESSION/bridge.pid"
	fi
else
	printf '%s\n' '0.1.29'
fi
SH
chmod +x "$TEST_BIN/chrome-devtools-axi"

cat >"$TEST_BIN/chrome-devtools-mcp" <<'SH'
#!/usr/bin/env bash
printf '%s\n' '1.7.0'
SH
chmod +x "$TEST_BIN/chrome-devtools-mcp"

cat >"$TEST_BIN/npm" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
if [ "${1:-}" = pkg ]; then
	jq '.overrides.undici = "8.12.3"' "$4/package.json" >"$4/package.json.tmp"
	mv "$4/package.json.tmp" "$4/package.json"
	exit 0
fi
spec="${*: -1}"
package_name="${spec%@*}"
version="${spec##*@}"
printf '%s\n' "$spec" >>"$INSTALL_LOG"
if [ "$package_name" = undici ]; then
	mkdir -p "$3/node_modules/undici"
	printf '{"version":"%s"}\n' "$version" >"$3/node_modules/undici/package.json"
	exit 0
fi
if [ "$package_name" = '@earendil-works/pi-coding-agent' ]; then
	case " $* " in
	*" --ignore-scripts "*) ;;
	*) exit 66 ;;
	esac
	mkdir -p "$NPM_CONFIG_PREFIX/lib/node_modules/$package_name" "$NPM_CONFIG_PREFIX/bin"
	printf '{"version":"%s"}\n' "$version" >"$NPM_CONFIG_PREFIX/lib/node_modules/$package_name/package.json"
	printf '#!/usr/bin/env bash\nprintf "%%s\\n" "%s"\n' "$version" >"$NPM_CONFIG_PREFIX/bin/pi"
	chmod +x "$NPM_CONFIG_PREFIX/bin/pi"
	exit 0
fi
mkdir -p "$NPM_PREFIX/bin"
if [ "$package_name" = 'chrome-devtools-axi' ]; then
	cat >"$NPM_PREFIX/bin/$package_name" <<AXI_EOF
#!/usr/bin/env bash
if [ "\${1:-}" = stop ]; then
	printf '%s\\n' "\${CHROME_DEVTOOLS_AXI_SESSION-unset}:\${CHROME_DEVTOOLS_AXI_PORT-unset}" >>"$BRIDGE_LOG"
else
	printf '%s\\n' '$version'
fi
AXI_EOF
else
	printf '#!/usr/bin/env bash\nprintf "%%s\\n" "%s"\n' "$version" >"$NPM_PREFIX/bin/$package_name"
fi
chmod +x "$NPM_PREFIX/bin/$package_name"
if [ "${NPM_FAIL_AFTER_CHROME_INSTALL:-0}" = 1 ] && [ "$package_name" = chrome-devtools-mcp ]; then
	exit 42
fi
if [ "${NPM_INTERRUPT_AFTER_CHROME_INSTALL:-0}" = 1 ] && [ "$package_name" = chrome-devtools-mcp ]; then
	kill -TERM "$PPID"
fi
SH
chmod +x "$TEST_BIN/npm"

cat >"$TEST_MANIFEST" <<'EOF'
# fixture
present-tool@1.2.3
data-only-tool@3.0.0
missing-tool@2.0.0
chrome-devtools-axi@0.1.30
chrome-devtools-mcp@1.7.0
EOF

mkdir -p "$TEST_HOME/.claude" "$TEST_HOME/.codex" "$TEST_HOME/.config/opencode/plugins"
mkdir -p "$TEST_HOME/.chrome-devtools-axi/sessions/named" "$TEST_PREFIX/lib/node_modules/data-only-tool"
tail -f "$TEST_MANIFEST" >/dev/null &
BRIDGE_PID=$!
trap 'kill "$BRIDGE_PID" 2>/dev/null || true; wait "$BRIDGE_PID" 2>/dev/null || true; dotfiles_test_cleanup' EXIT
printf '{"pid":%s,"port":9421}\n' "$BRIDGE_PID" >"$BRIDGE_STATE"
bridge_before="$(sha256_file "$BRIDGE_STATE")"
printf '%s\n' '{"name":"data-only-tool","version":"3.0.0"}' >"$TEST_PREFIX/lib/node_modules/data-only-tool/package.json"
cat >"$TEST_HOME/.claude/settings.json" <<'EOF'
{
  "theme": "dark",
  "env": {
    "KEEP_ENV": "keep"
  },
  "permissions": {
    "defaultMode": "auto",
    "deny": [
      "Bash(rm -rf ~*)",
      "Read(keep-this-rule)"
    ]
  },
  "hooks": {
    "SessionStart": [
      {
        "matcher": "",
        "hooks": [
          { "type": "command", "command": "/opt/tools/chrome-devtools-axi --full", "timeout": 10 },
          { "type": "command", "command": "keep-claude-hook" }
        ]
      }
    ]
  }
}
EOF
cat >"$TEST_HOME/.codex/hooks.json" <<'EOF'
{
  "custom": true,
  "hooks": {
    "session_start": [
      { "command": "env AXI=1 /opt/chrome-devtools-axi" },
      { "command": "keep-codex-hook" }
    ]
  }
}
EOF
cat >"$TEST_HOME/.codex/config.toml" <<'EOF'
[features]
hooks = true
EOF
cat >"$TEST_HOME/.config/opencode/plugins/axi-chrome-devtools-axi.js" <<'EOF'
// axi-sdk-js managed opencode plugin: chrome-devtools-axi
export const managed = true;
EOF

run_installer() {
	HOME="$TEST_HOME" \
		XDG_STATE_HOME="$TEST_HOME/.local/state" \
		PATH="$TEST_BIN:$TEST_PREFIX/bin:/usr/bin:/bin" \
		NPM_BIN="$TEST_BIN/npm" \
		NPM_GLOBALS_FILE="$TEST_MANIFEST" \
		NPM_PREFIX="$TEST_PREFIX" \
		INSTALL_LOG="$INSTALL_LOG" \
		BRIDGE_LOG="$BRIDGE_LOG" \
		NPM_FAIL_AFTER_CHROME_INSTALL="${NPM_FAIL_AFTER_CHROME_INSTALL:-0}" \
		NPM_INTERRUPT_AFTER_CHROME_INSTALL="${NPM_INTERRUPT_AFTER_CHROME_INSTALL:-0}" \
		CHROME_DEVTOOLS_AXI_SESSION=worker \
		CHROME_DEVTOOLS_AXI_PORT=9999 \
		"$ROOT/scripts/install-tools"
}

assert_bridge_preserved() {
	[ ! -s "$BRIDGE_LOG" ] ||
		fail "Chrome tool update requested $(wc -l <"$BRIDGE_LOG" | tr -d ' ') bridge stops"
	[ -f "$BRIDGE_STATE" ] &&
		[ "$(sha256_file "$BRIDGE_STATE")" = "$bridge_before" ] ||
		fail 'Chrome tool update changed the live bridge metadata'
	kill -0 "$BRIDGE_PID" 2>/dev/null ||
		fail 'Chrome tool update stopped the live bridge process'
}

run_installer >/dev/null
[ "$(cat "$INSTALL_LOG")" = $'missing-tool@2.0.0\nchrome-devtools-axi@0.1.30' ] ||
	fail 'installer did not skip the already satisfied npm tool'
[ "$(readlink "$TEST_HOME/.local/bin/missing-tool")" = \
	"$TEST_PREFIX/bin/missing-tool" ] ||
	fail 'installer did not repair a managed executable shadowed by a legacy NVM link'
[ "$(readlink "$TEST_HOME/.local/bin/chrome-devtools-axi")" = \
	/opt/user/chrome-devtools-axi ] ||
	fail 'installer replaced a user-owned executable link'
assert_bridge_preserved

jq -e '
	.theme == "dark"
	and .env.KEEP_ENV == "keep"
	and .model == "claude-opus-5-5"
	and .permissions.defaultMode == "bypassPermissions"
	and .crossSessionInbound == "accept"
	and .permissions.deny == ["Read(keep-this-rule)"]
	and ([.hooks.SessionStart[].hooks[].command] == ["keep-claude-hook"])
' "$TEST_HOME/.claude/settings.json" >/dev/null ||
	fail 'Claude cleanup did not migrate only the broad rm deny and preserve unrelated state'
jq -e '
	.custom == true
	and ([.hooks.session_start[].command] == ["keep-codex-hook"])
' "$TEST_HOME/.codex/hooks.json" >/dev/null ||
	fail 'Codex cleanup did not preserve unrelated settings and hooks'
for settings in "$TEST_HOME/.claude/settings.json" "$TEST_HOME/.codex/hooks.json"; do
	matcher=Bash
	[ "$settings" != "$TEST_HOME/.claude/settings.json" ] || matcher='Bash|Monitor'
	jq -e --arg command "$TEST_HOME/.agents/hooks/deny-dangerous.sh" --arg matcher "$matcher" '
		([
			.hooks.PreToolUse[] | select(.matcher == $matcher) | .hooks[]
			| select(.type == "command" and .command == $command and .timeout == 3)
		] | length == 1)
		and ([.hooks.PreToolUse[].hooks[] | select(.command == $command)] | length == 1)
	' "$settings" >/dev/null ||
		fail "command guard was not merged exactly once into $settings"
done
for name in dangerous-patterns.txt deny-dangerous.sh test-guard.sh LICENSE; do
	cmp -s "$ROOT/home/.agents/hooks/$name" "$TEST_HOME/.agents/hooks/$name" ||
		fail "command guard file differs after install: $name"
done
"$TEST_HOME/.agents/hooks/test-guard.sh" \
	"$TEST_HOME/.agents/hooks/deny-dangerous.sh" >/dev/null ||
	fail 'installed command guard self-test failed'
[ "$(cat "$TEST_HOME/.codex/config.toml")" = $'[features]\nhooks = true' ] ||
	fail 'Chrome cleanup changed the shared Codex hooks feature'
[ ! -e "$TEST_HOME/.config/opencode/plugins/axi-chrome-devtools-axi.js" ] ||
	fail 'managed OpenCode Chrome plugin was not removed'

cat >"$TEST_HOME/.config/opencode/plugins/axi-chrome-devtools-axi.js" <<'EOF'
export const userPlugin = true;
EOF

run_installer >/dev/null
[ "$(wc -l <"$INSTALL_LOG" | tr -d ' ')" = 2 ] ||
	fail 'a second run reinstalled an already satisfied npm tool'
assert_bridge_preserved
[ "$(cat "$TEST_HOME/.config/opencode/plugins/axi-chrome-devtools-axi.js")" = 'export const userPlugin = true;' ] ||
	fail 'Chrome cleanup changed an unmanaged OpenCode plugin'

cat >"$TEST_MANIFEST" <<'EOF'
present-tool@1.2.3
missing-tool@2.0.0
chrome-devtools-axi@0.1.30
chrome-devtools-mcp@1.7.1
EOF
if NPM_FAIL_AFTER_CHROME_INSTALL=1 run_installer >/dev/null 2>&1; then
	fail 'interrupted Chrome package installation unexpectedly succeeded'
else
	install_status=$?
fi
[ "$install_status" -eq 42 ] ||
	fail 'installer did not preserve the npm failure status'
[ "$(tail -n 1 "$INSTALL_LOG")" = 'chrome-devtools-mcp@1.7.1' ] ||
	fail 'installer did not adopt the changed MCP version'
assert_bridge_preserved

run_installer >/dev/null
assert_bridge_preserved

cat >"$TEST_MANIFEST" <<'EOF'
present-tool@1.2.3
missing-tool@2.0.0
chrome-devtools-axi@0.1.30
chrome-devtools-mcp@1.7.2
EOF
if NPM_INTERRUPT_AFTER_CHROME_INSTALL=1 run_installer >/dev/null 2>&1; then
	fail 'terminated Chrome package installation unexpectedly succeeded'
fi
assert_bridge_preserved

printf '%s\n' legacy >"$TEST_PREFIX/.chrome-devtools-axi-recycle-pending"
run_installer >/dev/null
assert_bridge_preserved
[ "$(cat "$TEST_PREFIX/.chrome-devtools-axi-recycle-pending")" = legacy ] ||
	fail 'installer changed obsolete bridge recycling state'

printf '%s\n' '@earendil-works/pi-coding-agent@0.87.1' >"$TEST_MANIFEST"
run_installer >/dev/null
[ "$(tail -n 1 "$INSTALL_LOG")" = '@earendil-works/pi-coding-agent@0.87.1' ] ||
	fail 'installer did not install the pinned Pi package'
install_count="$(wc -l <"$INSTALL_LOG" | tr -d ' ')"
run_installer >/dev/null
[ "$(wc -l <"$INSTALL_LOG" | tr -d ' ')" = "$install_count" ] ||
	fail 'installer reinstalled an already satisfied Pi package'
old_pi="$TEST_HOME/.local/share/pi/versions/0.87.1/bin/pi"
old_pi_hash="$(sha256_file "$old_pi")"
printf '%s\n' '@earendil-works/pi-coding-agent@1.2.0' >"$TEST_MANIFEST"
run_installer >/dev/null
[ "$("$TEST_HOME/.local/bin/pi.real" --version)" = 1.2.0 ] ||
	fail 'future Pi launches did not use the new version'
[ "$(sha256_file "$old_pi")" = "$old_pi_hash" ] &&
	[ "$("$old_pi" --version)" = 0.87.1 ] ||
	fail 'Pi upgrade changed files used by the previous runtime'

pi_package="$TEST_HOME/.local/share/pi/versions/1.2.0/lib/node_modules/@earendil-works/pi-coding-agent"
pi_manifest_hash="$(sha256_file "$pi_package/package.json")"
mkdir -p "$pi_package/node_modules/undici"
printf '{"version":"8.10.2"}\n' >"$pi_package/node_modules/undici/package.json"
run_installer >/dev/null
[ "$(jq -r '.version' "$pi_package/node_modules/undici/package.json")" = 8.12.3 ] &&
	[ "$(sha256_file "$pi_package/package.json")" = "$pi_manifest_hash" ] ||
	fail 'Pi dependency repair changed its vendor manifest or left vulnerable undici'
for agent_root in "$TEST_HOME/.pi/agent" "$TEST_HOME/.local/state/pi-firstmate/agent"; do
	[ "$(jq -r '.overrides.undici' "$agent_root/npm/package.json")" = 8.12.3 ] ||
		fail 'Pi extension root did not retain its supported npm override'
done
install_count="$(wc -l <"$INSTALL_LOG" | tr -d ' ')"
run_installer >/dev/null
[ "$(wc -l <"$INSTALL_LOG" | tr -d ' ')" = "$install_count" ] ||
	fail 'patched Pi HTTP dependency was reinstalled'

mkdir -p "$TEST_HOME/.local/state/agent-skills"
printf '%s\n' external >"$TEST_HOME/.local/state/agent-skills/profile-owner"
printf '%s\n' 'external pattern' >"$TEST_HOME/.agents/hooks/dangerous-patterns.txt"
jq -n '{external: true}' >"$TEST_HOME/.claude/settings.json"
guard_before=$(sha256_file "$TEST_HOME/.agents/hooks/dangerous-patterns.txt")
claude_before=$(sha256_file "$TEST_HOME/.claude/settings.json")
run_installer >/dev/null
[ "$(sha256_file "$TEST_HOME/.agents/hooks/dangerous-patterns.txt")" = "$guard_before" ] &&
	[ "$(sha256_file "$TEST_HOME/.claude/settings.json")" = "$claude_before" ] ||
	fail 'installer replaced a command guard owned by an external shared profile'

pass 'install-tools preserves live Chrome bridges across updates and failures, installs the command guard, and remains idempotent'

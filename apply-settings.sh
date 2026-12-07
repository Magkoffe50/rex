#!/usr/bin/env bash
# Apply Rex app settings (appearance etc.) that init.lua cannot set.
# Target client: $REX_CLIENT if set, else the first connected Rex app.
set -euo pipefail

# One setting per line: "<client action> <value>" (value may contain spaces).
SETTINGS=(
  "client.setting.terminal.typography.font JetBrainsMono Nerd Font Mono"
  "client.setting.terminal.typography.size 14"
  "client.setting.themes.dark.palette cobalt-foundry"
  "client.setting.themes.light.palette silver-point-light"
  "client.setting.interface.appearance.scheme dark"
  "client.setting.terminal.cursor.style block"
  "client.setting.terminal.keyboard.option automatic"
  "client.setting.terminal.selection.copy_on_select true"
  "client.setting.developer.mode.enabled true" # required by the next line
  "client.setting.developer.experimental.new_quick_switcher true" # Go to Anything (cmd+p)
)

die() {
  echo "apply-settings: $*" >&2
  exit 1
}

command -v rex >/dev/null || die "rex CLI not found in PATH"

client="${REX_CLIENT:-}"
if [[ -z "$client" ]]; then
  command -v jq >/dev/null || die "jq not found (needed to pick a client; or set REX_CLIENT)"
  client="$(rex client ls --json | jq -r '[.clients[] | select(.info.kind? == "app")][0].client_id // empty')"
fi
[[ -n "$client" ]] || die "no Rex app client connected (open Rex.app or set REX_CLIENT)"

echo "Applying settings to client $client"
for entry in "${SETTINGS[@]}"; do
  action="${entry%% *}"
  value="${entry#* }"
  echo "  $action = $value"
  rex -C "$client" do "$action" "value=$value"
done

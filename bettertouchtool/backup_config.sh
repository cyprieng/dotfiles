#!/bin/bash

set -eo pipefail

# Current directory
BASEDIR=$(realpath "$(dirname "$0")")

PRESET="Default"
OUT="$BASEDIR/$PRESET.bttpreset"

EXPORT=$(mktemp -d)
trap 'rm -rf "$EXPORT"' EXIT
osascript -e "tell application \"BetterTouchTool\" to export_preset \"$PRESET\" outputPath \"$EXPORT/preset.bttpreset\" compress false includeSettings true" >/dev/null

# Each export gets a random UUID and carries runtime state: pin the one and drop the other to keep diffs clean
uuid=$(osascript -e "tell application \"BetterTouchTool\" to get_preset_details \"$PRESET\"" | jq -r '.[0].uuid')
jq --arg uuid "$uuid" '
	.BTTPresetUUID = $uuid
	| del(.BTTGeneralSettings | .BTTNumberOfStarts, .BTTLastClamshellState, .BTTDidRegisterForUpdateStats, .BTTTouchBarVisible, .BTTForcedHidden)
' "$EXPORT/preset.bttpreset" >"$OUT"

echo "✓ BetterTouchTool preset saved to bettertouchtool/$PRESET.bttpreset"

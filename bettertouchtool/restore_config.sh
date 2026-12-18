#!/bin/bash

set -eo pipefail

# Current directory
BASEDIR=$(realpath "$(dirname "$0")")

osascript -e "tell application \"BetterTouchTool\" to import_preset \"$BASEDIR/Default.bttpreset\"" >/dev/null

echo "✓ BetterTouchTool preset restored"

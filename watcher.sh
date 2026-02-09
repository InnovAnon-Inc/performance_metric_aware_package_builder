#!/bin/bash
# watcher.sh - The Autonomous Forge
# handles -march= / -mtune= architecture-specific distribution
# TODO set -euxo nounset -o pipefail

GOLDEN_DIR="/profiles/golden/$(uname -m)"
mkdir -p "$GOLDEN_DIR"

echo "👀 Foundry is watching $GOLDEN_DIR for new profiles..."

# monitor the directory for 'close_write' events (finish saving a file)
inotifywait -m -e close_write --format '%f' "$GOLDEN_DIR" | while read -r PROFILE_FILE
do
    # Extract package name: zlib1g.afdo -> zlib1g
    PACKAGE="${PROFILE_FILE%.afdo}"
    echo "🔔 New profile detected for $PACKAGE. Starting Forge..."

    # Run the build logic
    /usr/local/bin/forge.sh "$PACKAGE"
    
    echo "🏁 Forge cycle complete. Back to watching..."
done

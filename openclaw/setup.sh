#!/bin/bash
# OpenClaw MemPalace Setup — installs mempalace with all agent configs
# Run from the fork root: ./openclaw/setup.sh [target]
# Targets: clawdio (default), birddog

set -e
TARGET=${1:-clawdio}
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
FORK_ROOT="$(dirname "$SCRIPT_DIR")"

echo "=== OpenClaw MemPalace Setup ==="
echo "Target: $TARGET"
echo ""

# Install mempalace from this fork
echo "Installing mempalace..."
python3 -m pip install --user "$FORK_ROOT"

# Create directories
echo "Creating directories..."
mkdir -p ~/.mempalace/agents ~/.mempalace/palace

# Copy agent configs
echo "Copying agent configs..."
cp "$SCRIPT_DIR/agents/"*.json ~/.mempalace/agents/

if [ "$TARGET" = "clawdio" ]; then
    # Clawdio (Bridger's Mac) — Lumino + Forge + subagents
    cp "$SCRIPT_DIR/config_clawdio.json" ~/.mempalace/config.json
    cp "$SCRIPT_DIR/identity_lumino.txt" ~/.mempalace/identity.txt
    cp "$SCRIPT_DIR/identity_forge.txt" ~/.mempalace/forge_identity.txt

    # MCP config for OpenClaw workspaces
    for workspace in workspace workspace-scout workspace-maverick workspace-deeds workspace-moneybags; do
        dir="$HOME/.openclaw/$workspace/.openclaw"
        mkdir -p "$dir"
        echo '{"mcpServers":{"mempalace":{"command":"python3","args":["-m","mempalace.mcp_server"]}}}' > "$dir/mcp.json"
        echo "  MCP config: $workspace"
    done

elif [ "$TARGET" = "birddog" ]; then
    # Birddog (Jennifer's Mac) — Waverly
    cp "$SCRIPT_DIR/config_birddog.json" ~/.mempalace/config.json
    cp "$SCRIPT_DIR/identity_waverly.txt" ~/.mempalace/identity.txt

    # Waverly memory module
    JENNIFER_DIR="$HOME/.openclaw/workspace/jennifer"
    if [ -d "$JENNIFER_DIR" ]; then
        cp "$SCRIPT_DIR/scripts/waverly_memory.py" "$JENNIFER_DIR/waverly_memory.py"
        echo "  Waverly memory module installed"
    fi

    # MCP config
    mkdir -p "$HOME/.openclaw/workspace/.openclaw"
    echo '{"mcpServers":{"mempalace":{"command":"python3","args":["-m","mempalace.mcp_server"],"env":{"PYTHONPATH":"'"$HOME"'/Library/Python/3.9/lib/python/site-packages"}}}}' > "$HOME/.openclaw/workspace/.openclaw/mcp.json"
    echo "  MCP config: workspace"
fi

echo ""
echo "=== Setup complete ==="
echo "Palace: ~/.mempalace/palace"
echo "Agents: ~/.mempalace/agents/"
echo ""
echo "If this is a fresh install, seed the palace:"
echo "  mempalace init ~/.mempalace/seed && mempalace mine ~/.mempalace/seed"

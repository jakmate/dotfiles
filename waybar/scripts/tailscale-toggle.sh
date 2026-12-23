#!/bin/bash
# ── tailscale-toggle.sh ───────────────────────────────────
# Description: Toggle Tailscale connection on/off securely
# Usage: Called by Waybar on-click
# ───────────────────────────────────────────────────────────

notify() {
    local type="$1" msg="$2"
    local icon="network-connect"
    [ "$type" = "error" ] && icon="dialog-error"
    notify-send -t 3000 -u normal -i "$icon" "Tailscale" "$msg"
}

status=$(tailscale status --json 2>/dev/null)
connected=$(echo "$status" | jq -e '.BackendState == "Running" and .Self != null' >/dev/null 2>&1 && echo "yes" || echo "no")

if [ "$connected" = "yes" ]; then
    # Disconnect system-wide Tailscale
    if sudo systemctl stop tailscaled; then
        notify "info" "Disconnected"
    else
        notify "error" "Failed to disconnect"
    fi
else
    # Connect system-wide Tailscale
    if sudo systemctl start tailscaled; then
        notify "info" "Connecting..."
    else
        notify "error" "Failed to connect"
    fi
fi

#!/bin/bash
# ── tailscale.sh ──────────────────────────────────────────
# Description: Shows Tailscale connection status with icon
# Usage: Called by Waybar `custom/tailscale` module every 5s
# Dependencies: tailscale CLI, jq (for JSON parsing)
# ───────────────────────────────────────────────────────────

# Source colours file (for fallback if needed)
source "$(dirname "$0")/colours.sh"

# Default values
text="[ 󰅙 ]"  # Error/not installed icon
class="error"
tooltip="Tailscale: Not installed"

# Check if tailscale CLI exists
if ! command -v tailscale &> /dev/null; then
	echo "{\"text\": \"$text\", \"class\": \"$class\", \"tooltip\": \"$tooltip\"}"
	exit 0
fi

# Get status JSON from tailscale
status=$(tailscale status --json 2>/dev/null)

if [ -z "$status" ]; then
	text="[ 󰅙 ]"
	class="error"
	tooltip="Tailscale: Daemon not running"
	echo "{\"text\": \"$text\", \"class\": \"$class\", \"tooltip\": \"$tooltip\"}"
	exit 0
fi

# Parse with jq (install with: sudo pacman -S jq)
if command -v jq &> /dev/null; then
	backend_state=$(echo "$status" | jq -r '.BackendState // "Unknown"')
	self_name=$(echo "$status" | jq -r '.Self.HostName // "unknown"')
	self_ip=$(echo "$status" | jq -r '.Self.TailscaleIPs[0] // ""')
	
	case "$backend_state" in
		"Running")
			if [ -n "$self_ip" ]; then
				text="[ 󰒪 ]"  # ✅ Connected icon
				class="connected"
				tooltip="Tailscale: Connected\nDevice: $self_name\nIP: $self_ip"
			else
				text="[ 󰒬 ]"  # ⏳ Loading icon
				class="starting"
				tooltip="Tailscale: Starting..."
			fi
			;;
		"NeedsLogin"|"NoState")
			text="[ 󰒫 ]"  # 🔐 Login needed icon
			class="auth-needed"
			tooltip="Tailscale: Click to authenticate"
			;;
		"Stopped")
			text="[ 󰒫 ]"
			class="disconnected"
			tooltip="Tailscale: Disconnected (click to connect)"
			;;
		*)
			text="[ 󰒬 ]"
			class="unknown"
			tooltip="Tailscale: $backend_state"
			;;
	esac
else
	# Fallback without jq: simple text parsing
	if tailscale status 2>/dev/null | grep -q "100\."; then
		text="[ 󰒪 ]"
		class="connected"
		tooltip="Tailscale: Connected"
	else
		text="[ 󰒫 ]"
		class="disconnected"
		tooltip="Tailscale: Disconnected"
	fi
fi

# Output JSON for Waybar
echo "{\"text\": \"$text\", \"class\": \"$class\", \"tooltip\": \"$tooltip\"}"

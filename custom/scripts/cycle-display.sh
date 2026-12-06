#!/usr/bin/env bash
set -u

INTERNAL="eDP-1"
EXTERNAL="HDMI-A-1"
INTERNAL_MODE="1920x1080@60.01"
EXTERNAL_MODE="2560x1440@144.0"
BOTH_INTERNAL_POS="273x1440"
SINGLE_POS="0x0"
SCALE="1"

is_enabled() {
    hyprctl monitors -j | jq -e --arg name "$1" 'any(.[]; .name == $name)' >/dev/null 2>&1
}

wait_for() {
    local name="$1" want="$2"
    for _ in {1..30}; do
        if [ "$want" = enabled ]; then
            is_enabled "$name" && return 0
        else
            is_enabled "$name" || return 0
        fi
        sleep 0.05
    done
    return 1
}

enable_monitor() {
    local output="$1" mode="$2" position="$3"
    hyprctl eval "hl.monitor({output='$output', disabled=false, mode='$mode', position='$position', scale=$SCALE}); return 'ok'" >/dev/null 2>&1
    wait_for "$output" enabled
}

disable_monitor() {
    local output="$1"
    hyprctl eval "hl.monitor({output='$output', disabled=true}); return 'ok'" >/dev/null 2>&1
    wait_for "$output" disabled
}

monitor_info() {
    hyprctl monitors -j | jq -r --arg name "$1" '.[] | select(.name == $name) | "\(.name) · \(.width)×\(.height)"'
}

notify() {
    notify-send -a "Display" -i "video-display" -t 2200 \
        -h "string:x-canonical-private-synchronous:display-mode" \
        "Display: $1" "$2" >/dev/null 2>&1 || true
}

ensure_display() {
    if ! hyprctl monitors -j | jq -e 'length > 0' >/dev/null 2>&1; then
        enable_monitor "$INTERNAL" "$INTERNAL_MODE" "$SINGLE_POS"
    fi
}

if is_enabled "$INTERNAL" && is_enabled "$EXTERNAL"; then
    enable_monitor "$EXTERNAL" "$EXTERNAL_MODE" "$SINGLE_POS"
    if is_enabled "$EXTERNAL"; then
        disable_monitor "$INTERNAL"
        ensure_display
        notify "External only" "$(monitor_info "$EXTERNAL")"
    else
        notify "External unavailable" "Staying on $INTERNAL"
    fi
elif is_enabled "$INTERNAL"; then
    enable_monitor "$INTERNAL" "$INTERNAL_MODE" "$BOTH_INTERNAL_POS"
    enable_monitor "$EXTERNAL" "$EXTERNAL_MODE" "$SINGLE_POS"
    if is_enabled "$EXTERNAL"; then
        notify "Internal + External" "$(monitor_info "$INTERNAL") + $(monitor_info "$EXTERNAL")"
    else
        enable_monitor "$INTERNAL" "$INTERNAL_MODE" "$SINGLE_POS"
        notify "Internal only" "$(monitor_info "$INTERNAL")"
    fi
elif is_enabled "$EXTERNAL"; then
    enable_monitor "$INTERNAL" "$INTERNAL_MODE" "$SINGLE_POS"
    if is_enabled "$INTERNAL"; then
        disable_monitor "$EXTERNAL"
        ensure_display
        notify "Internal only" "$(monitor_info "$INTERNAL")"
    else
        notify "Internal unavailable" "Staying on $EXTERNAL"
    fi
else
    enable_monitor "$INTERNAL" "$INTERNAL_MODE" "$SINGLE_POS"
    ensure_display
    notify "Internal only" "$(monitor_info "$INTERNAL")"
fi

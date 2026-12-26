#!/usr/bin/env bash
set -euo pipefail

readonly BARS="▁▂▃▄▅▆▇█"
readonly POLL_INTERVAL=1

build_bar_sed_script() {
    local script="s/;//g;"
    local i
    for ((i = 0; i < ${#BARS}; i++)); do
        script="${script}s/${i}/${BARS:${i}:1}/g;"
    done
    printf '%s' "$script"
}

write_cava_config() {
    local config_path="$1"
    cat > "$config_path" <<'EOF'
[general]
framerate = 30
bars = 10
sleep_timer = 3

[input]
method = pipewire
source = auto

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
EOF
}

cfg="$(mktemp /tmp/waybar-cava.XXXXXX.conf)"
flag="${cfg}.active"
watcher_pid=""
pipeline_pid=""

cleanup() {
    trap - EXIT INT TERM
    [[ -n "$watcher_pid" ]] && kill "$watcher_pid" 2>/dev/null || true
    [[ -n "$pipeline_pid" ]] && kill "$pipeline_pid" 2>/dev/null || true
    rm -f "$cfg" "$flag"
    exit 0
}
trap cleanup EXIT INT TERM

write_cava_config "$cfg"
sed_script="$(build_bar_sed_script)"

# Background watcher + pipeline let SIGTERM interrupt `wait` immediately.
(
    while true; do
        if playerctl status >/dev/null 2>&1; then
            touch "$flag"
        else
            rm -f "$flag"
        fi
        sleep "$POLL_INTERVAL"
    done
) &
watcher_pid=$!

# Emit empty lines when no media player is active so Waybar hides the module.
cava -p "$cfg" | sed -u "$sed_script" | while IFS= read -r line; do
    if [[ -e "$flag" ]]; then
        echo "$line"
    else
        echo ""
    fi
done &
pipeline_pid=$!

wait "$pipeline_pid"

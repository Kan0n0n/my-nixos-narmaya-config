#!/usr/bin/env bash
set -euo pipefail

bar="▁▂▃▄▅▆▇█"
dict="s/;//g;"
for ((i = 0; i < ${#bar}; i++)); do
    dict="${dict}s/$i/${bar:$i:1}/g;"
done

cfg="$(mktemp /tmp/waybar-cava.XXXXXX.conf)"
cleanup() {
    trap - EXIT INT TERM
    rm -f "$cfg" "$cfg.active"
    # Stop only our own cava (never `kill 0`: that signals waybar too)
    pkill -f -- "$cfg" 2>/dev/null || true
    exit 0
}
trap cleanup EXIT INT TERM

cat > "$cfg" <<'EOF'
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

# Run in the background + wait so SIGTERM from waybar/systemd is handled immediately
# (a foreground pipeline would defer the trap until cava exits, stalling shutdown).
flag="$cfg.active"
(
    while true; do
        if playerctl status >/dev/null 2>&1; then touch "$flag"; else rm -f "$flag"; fi
        sleep 1
    done
) &

# Empty output makes waybar hide the module when no media player is open
cava -p "$cfg" | sed -u "$dict" | while IFS= read -r line; do
    if [[ -e "$flag" ]]; then echo "$line"; else echo ""; fi
done &
wait

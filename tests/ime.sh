#!/bin/sh
# Types Chinese into a window with a real input method: fcitx5 with Pinyin.
#
#   tests/ime.sh wayland   needs sway and wtype
#   tests/ime.sh x11       needs xvfb and xdotool
set -eu

if [ "${2:-}" != inner ]; then
    exec dbus-run-session -- "$0" "$1" inner
fi

work=$(mktemp -d)
trap 'kill $(jobs -p) 2>/dev/null || true; cat "$work"/*.log | tail -60' EXIT
export XDG_CONFIG_HOME="$work/config" XDG_DATA_HOME="$work/data" XDG_RUNTIME_DIR="$work/run"
export LC_ALL=C.UTF-8
mkdir -p "$XDG_CONFIG_HOME/fcitx5" "$XDG_DATA_HOME" "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
cat > "$XDG_CONFIG_HOME/fcitx5/profile" <<EOF
[Groups/0]
Name=Default
Default Layout=us
DefaultIM=pinyin

[Groups/0/Items/0]
Name=pinyin
Layout=

[GroupOrder]
0=Default
EOF

case "$1" in
wayland)
    unset DISPLAY
    printf 'xwayland disable\n' > "$work/sway.conf"
    WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman \
        sway -c "$work/sway.conf" > "$work/sway.log" 2>&1 &
    for _ in $(seq 50); do
        WAYLAND_DISPLAY=$(cd "$XDG_RUNTIME_DIR" && ls | grep -m1 '^wayland-[0-9]*$' || true)
        [ -n "$WAYLAND_DISPLAY" ] && break
        sleep 0.2
    done
    export WAYLAND_DISPLAY
    # One process: the keyboard goes away with it.
    export FERO_WINDOW_IME_TYPE='wtype -s 500 -d 150 nihao -s 1000 -k space -s 500'
    ;;
x11)
    unset WAYLAND_DISPLAY
    export DISPLAY=:97 XMODIFIERS=@im=fcitx
    Xvfb "$DISPLAY" > "$work/xvfb.log" 2>&1 &
    sleep 2
    export FERO_WINDOW_IME_TYPE='xdotool search --name window-ime-test windowfocus && sleep 0.5 && xdotool type --delay 150 nihao && sleep 1 && xdotool key space'
    ;;
esac
fcitx5 > "$work/fcitx5.log" 2>&1 &
sleep 4

fero test . input_method_types_chinese -- --nocapture

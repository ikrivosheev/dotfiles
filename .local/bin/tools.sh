#!/bin/bash
# NOTE: no "set -e" — a failing command (e.g. swaylock already running)
# must not abort the script before dunst gets unpaused.

lock() {
  dunstctl set-paused true || true
  swaylock \
  --daemonize \
	--screenshots \
	--clock \
	--indicator \
	--indicator-radius 100 \
	--indicator-thickness 7 \
	--effect-blur 7x5 \
	--effect-vignette 0.5:0.5 || true
}

unlock() {
  dunstctl set-paused false || true
}

unblank() {
  dunstctl set-paused false || true
}


case $1 in
    lock)
        lock
        ;;
    unlock)
        unlock
        ;;
    unblank)
        unblank
        ;;
    logout)
        loginctl terminate-session $XDG_SESSION_ID
        ;;
    suspend)
        systemctl suspend-then-hibernate
        ;;
    hibernate)
        systemctl hibernate
        ;;
    reboot)
        systemctl reboot
        ;;
    shutdown)
        systemctl poweroff
        ;;
    *)
        echo "Usage: $0 {lock|unlock|unblank|logout|suspend|hibernate|reboot|shutdown}"
        exit 1
esac

exit 0

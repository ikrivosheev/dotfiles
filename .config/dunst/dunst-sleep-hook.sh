#!/bin/bash
# Keeps dunst's pause state in sync with system sleep.
#
# swayidle's resume/unlock hooks (tools.sh) can be missed when the machine
# goes through suspend, leaving dunst paused after resume. This listens to
# logind directly instead.
#
# A user service cannot use Before=/After=sleep.target (that target exists
# only in the system manager), so this stays resident and waits for logind's
# PrepareForSleep signal, which is emitted right before the system sleeps and
# again right after it resumes.
#
# Notifications that arrive while paused would normally be shown in one burst
# after resume. They are discarded instead: nothing that came in during sleep
# is worth interrupting you with afterwards.
#
# Bridges two buses: logind is on the system bus, dunstctl on the session bus.

set -u

# Never leave dunst paused just because this watcher went away.
trap 'dunstctl set-paused false || true' EXIT

wait_for_sleep_signal() {
    busctl --system wait org.freedesktop.login1 /org/freedesktop/login1 \
        org.freedesktop.login1.Manager PrepareForSleep
}

# The signal strictly alternates (before sleep, after resume), so each wait
# below is unambiguous without inspecting the argument. If a wait fails, fall
# through to "unpaused": the failure this guards against is stuck-paused.
while wait_for_sleep_signal; do
    dunstctl set-paused true || true
    wait_for_sleep_signal || true
    # Discard what piled up during sleep. This only works while still paused,
    # otherwise the backlog is already on screen.
    dunstctl close-all || true
    dunstctl set-paused false || true
done

#!/usr/bin/env bash
# start.sh         what greetd runs: a niri with nothing in it but the login
# start.sh shell   what that niri runs. When the login ends, so does its niri: greetd
#                  then starts the session, or the login again if it fell.
set -euo pipefail
here="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
if [[ "${1:-}" == shell ]]; then
    quickshell --path "$here/../greeter.qml" || true
    exec niri msg action quit --skip-confirmation
fi
export POLE_GREETER="$here/start.sh"
# what it says goes to the journal, not over the screen
exec systemd-cat --identifier=pole-greeter niri --config "$here/niri.kdl"

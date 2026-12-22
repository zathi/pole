# Runs the recorder and makes sure it closes its file, however Pole ends.
# Used by Recorder.qml: sh record.sh <folder> <gpu-screen-recorder's arguments>
#
# Pole holds our stdin. It closes when Pole ends, when it reloads, and when it
# starts over after a crash, which happens in the same process: no signal then.
mkdir -p "$1" || exit 1
shift
trap '' PIPE # nobody reads what the recorder says any more, and it must not die of it
exec 3<&0

setpriv --pdeathsig TERM -- gpu-screen-recorder "$@" < /dev/null 3<&- &
recorder=$!
{ while read -r _; do :; done; kill -TERM "$recorder"; } <&3 2> /dev/null &
watch=$!
trap 'kill -TERM "$recorder" 2> /dev/null' TERM
trap 'kill -KILL "$recorder" 2> /dev/null' USR1 # it does not listen

wait "$recorder"
code=$?
# a signal ends the wait before the recorder is done
while kill -0 "$recorder" 2> /dev/null; do
    wait "$recorder"
    code=$?
done
kill "$watch" 2> /dev/null
exit "$code"

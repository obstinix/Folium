#!/bin/sh
# Runs `flutter build` with the arguments given. The servers with the Android
# libraries sometimes turn GitHub away for a while; only then, it tries again.
log=$(mktemp)
for try in 1 2 3 4; do
  { flutter build "$@" 2>&1; echo $? > "$log.status"; } | tee "$log"
  [ "$(cat "$log.status")" = 0 ] && exit 0
  grep -qE "downloading artifacts from the network|Received status code (429|50[0-9])|Could not GET" "$log" || exit 1
  echo "The download failed; trying again in ${try} min"
  sleep $((try * 60))
done
exit 1

#!/bin/bash
# Runs test/clicks.hyperxtalkscript in a windowed IDE engine, which starts the
# whole IDE with throwaway preferences, and prints the messages the grid sent.
cd "$(dirname "$0")/.."
HXT=${HXT:-$HOME/Developer/HyperXTalk}
ENGINE="$HXT/_build/mac/Release/HyperXTalk.app/Contents/MacOS/HyperXTalk"
OUT=${1:-$PWD/build/test}
HOMEDIR="$OUT/home"
mkdir -p "$OUT" "$HOMEDIR/Library/Preferences" "$HOMEDIR/Library/Application Support"
cp -R "$HOME/Library/Preferences/HyperXTalk" "$HOMEDIR/Library/Preferences/" 2>/dev/null
cp -R "$HOME/Library/Application Support/HyperXTalk" "$HOMEDIR/Library/Application Support/" 2>/dev/null
rm -f "$OUT/clicks.log"
CFFIXED_USER_HOME="$HOMEDIR" HXTGRID_ROOT="$PWD" HXTGRID_OUT="$OUT" \
  "$ENGINE" "$PWD/test/clicks.hyperxtalkscript" > "$OUT/clicks-stdout.txt" 2>&1 &
pid=$!
for i in $(seq 1 90); do
  grep -q "^done" "$OUT/clicks.log" 2>/dev/null && break
  sleep 1
done
kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null
cat "$OUT/clicks.log"

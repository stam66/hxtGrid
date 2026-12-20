#!/bin/bash
# Compiles hxtgrid.lcb with the HyperXTalk lc-compile, generates its
# dictionary entry (api.lcdoc) and zips the extension.
#   ./build.sh        build/pkg/com.hyperxtalk.widget.hxtgrid/ and build/com.hyperxtalk.widget.hxtgrid.lce
# HXT points at a HyperXTalk checkout with a built lc-compile.
set -e
cd "$(dirname "$0")"
HXT=${HXT:-$HOME/Developer/HyperXTalk}
LCC="$HXT/_build/mac/Release/lc-compile"
LCI="$HXT/_build/mac/Release/modules/lci"
KIND=com.hyperxtalk.widget.hxtgrid
OUT=build
PKG=$OUT/pkg/$KIND

mkdir -p "$PKG" "$OUT/lci"
# lc-compile writes the widget's own interface file into the first module path.
"$LCC" --modulepath "$OUT/lci" --modulepath "$LCI" \
  --manifest "$PKG/manifest.xml" --output "$PKG/module.lcm" hxtgrid.lcb
cp hxtgrid.lcb "$PKG/"

# The dictionary entry: api.lcdoc, generated from the doc comments by the
# HyperXTalk docs parser in a headless engine. A script error hangs a -ui
# engine, so it is killed if it runs too long.
ENGINE="$HXT/_build/mac/Release/HyperXTalk.app/Contents/MacOS/HyperXTalk"
rm -f "$PKG/api.lcdoc" "$OUT/gendocs.log"
HXT="$HXT" GENDOCS_SOURCE="$PWD/hxtgrid.lcb" GENDOCS_OUT="$PWD/$PKG/api.lcdoc" GENDOCS_LOG="$PWD/$OUT/gendocs.log" \
  "$ENGINE" -ui tools/gendocs.hyperxtalkscript > /dev/null 2>&1 &
pid=$!
( sleep 40; kill -9 $pid 2>/dev/null ) &
guard=$!
wait $pid 2>/dev/null || true
kill $guard 2>/dev/null; wait $guard 2>/dev/null || true
[ -s "$OUT/gendocs.log" ] && cat "$OUT/gendocs.log"
if [ ! -s "$PKG/api.lcdoc" ] || grep -q "^error:" "$OUT/gendocs.log" 2>/dev/null; then
  echo "api.lcdoc was not generated" >&2
  exit 1
fi

# The inspector panes: stacks made in a headless engine, and their scripts.
rm -rf "$PKG/editors" "$OUT/makeeditors.log"
MAKE_PKG="$PWD/$PKG" MAKE_LOG="$PWD/$OUT/makeeditors.log" \
  "$ENGINE" -ui tools/makeeditors.hyperxtalkscript > /dev/null 2>&1 &
pid=$!
( sleep 40; kill -9 $pid 2>/dev/null ) &
guard=$!
wait $pid 2>/dev/null || true
kill $guard 2>/dev/null; wait $guard 2>/dev/null || true
[ -s "$OUT/makeeditors.log" ] && cat "$OUT/makeeditors.log"
if [ "$(ls "$PKG/editors"/*.livecode 2>/dev/null | wc -l)" -ne 2 ]; then
  echo "the editor stacks were not made" >&2
  exit 1
fi
cp editors/*.livecodescript "$PKG/editors/"

rm -f "$OUT/$KIND.lce"
(cd "$PKG" && zip -qr "../../$KIND.lce" manifest.xml module.lcm hxtgrid.lcb api.lcdoc editors)
echo "built $OUT/$KIND.lce"

#!/bin/zsh
# build-html5.sh <output dir> — export the Loss and Woe GameMaker project as an HTML5 site into <output dir>.
# Needs GameMaker LTS 2026 logged in (its licence unlocks HTML5) with the HTML5 module downloaded.
# Builds from a temporary copy with the latest GML from this repo installed, so GameMaker may stay open.
# Usage: scripts/build-html5.sh ~/loss-and-woe-playtest   (GM_PROJECT=<path> to use another project)
set -e
OUT=${1:?usage: build-html5.sh <output dir>}
PROJ=${GM_PROJECT:-"$HOME/GameMakerProjects/Loss and Woe"}
RT=/Users/Shared/GameMakerStudio2-LTS2026/Cache/runtimes/runtime-2026.1.1.30
U=$(ls -d "$HOME/Library/Application Support/GameMakerStudio2-LTS2026"/*_[0-9]*/(N) | head -1)
[[ -n "$U" ]] || { echo "GameMaker is not logged in (no licensed user folder)"; exit 1; }
[[ -d $RT/html5 ]] || { echo "HTML5 module missing: in GameMaker pick the HTML5 target once to download it"; exit 1; }

TMP=$(mktemp -d)
cp -R "$PROJ" $TMP/proj
rm -rf $TMP/proj/.git
node "${0:A:h}/install-gamemaker.mjs" $TMP/proj
mkdir -p "$OUT"
rm -rf "$OUT/html5game" "$OUT/index.html"   # keep other files such as .vercel/

for i in 1 2 3 4 5; do
  "$RT/bin/igor/osx/arm64/Igor" --project="$TMP/proj/Loss and Woe.yyp" --runtimePath=$RT --runtime=VM \
    --cache=$TMP/cache --temp=$TMP/temp --user="$U" --of="$OUT/index.html" -j=4 html5 folder > $TMP/build.log 2>&1 || true
  if grep -q "Fatal error" $TMP/build.log; then echo "igor crashed (it does this at random), retry $i"; continue; fi
  break
done
if grep -q -E "^Error|error :" $TMP/build.log || [[ ! -f "$OUT/html5game/Loss and Woe.js" ]]; then
  grep -v "^   at" $TMP/build.log | tail -25; echo "HTML5 build FAILED (log: $TMP/build.log)"; exit 1
fi
# GameMaker writes an invalid page background ("#0", shown as white); use the game's near-black
sed -i '' 's/background: #0;/background: #0e080a;/' "$OUT/index.html"
# GameMaker reuses the same ?cachebust= number between builds, so browsers may keep an old game: make it unique per build
sed -i '' -E "s/cachebust=[0-9]+/cachebust=$(date +%s)/g" "$OUT/index.html"
echo "HTML5 build OK: $OUT"

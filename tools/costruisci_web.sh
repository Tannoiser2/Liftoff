#!/bin/bash
# Esporta il gioco (Godot web) in build/web. Uso: tools/costruisci_web.sh [comando godot]
set -e
cd "$(dirname "$0")/.."
GODOT=${1:-godot}
rm -rf build/web; mkdir -p build/web; touch build/.gdignore
$GODOT --headless --path . --import >/dev/null 2>&1 || true
$GODOT --headless --path . --export-release "Web" build/web/index.html
test -f build/web/index.pck
mkdir -p build/web/img build/web/font
cp -r web/js build/web/; cp font/Michroma-Regular.ttf font/B612-Regular.ttf font/B612-Bold.ttf build/web/font/; cp tex/icona.png build/web/img/
V=$(date -u +%Y%m%d%H%M)
sed -i "s/__VERSIONE__/$V/g" build/web/index.html
sed -i -E "s#(from '\./[a-z_]+\.js)'#\\1?v=$V'#g" build/web/js/*.js
touch build/web/.nojekyll
echo "Pronto in build/web"

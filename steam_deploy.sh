#!/bin/bash

export PATH=/usr/local/bin:/usr/bin:/bin:/home/markus/Downloads/purebasic/compilers:$PATH

REPO="$(cd "$(dirname "$0")" && pwd)"
PB="$REPO/pb"
DEST="$REPO/lostlabyrinth"
STEAMCMD="$HOME/steamcmd/steamcmd.sh"
VDF="$REPO/steam/app_build_420920.vdf"

set -e

echo "=== Building laby ==="
cd "$PB"
pbcompiler -l -dc -u -o EXTENDED_VERSION=1 -e laby laby.pb

echo "=== Rebuilding checksum ==="
pbcompiler -l -u -o EXTENDED_VERSION=1 -o ONLY_CHECKSUM=1 -e checksum laby.pb
./checksum

cd "$REPO"

echo "=== Updating lostlabyrinth/ ==="
mkdir -p "$DEST"
for f in laby highscores.dat checksum-extended.dat settings.txt laby-extended.xpm graphics.zip \
          music music-extended sounds licences monsters monsters-extended monsters-bosses \
          readme maps books languages; do
  cp -r "$PB/$f" "$DEST/$f"
done

echo "=== Deploying to Steam ==="
"$STEAMCMD" +login wizkoder +run_app_build "$VDF" +quit

echo "=== Done ==="

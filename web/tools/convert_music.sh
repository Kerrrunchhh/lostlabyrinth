#!/bin/sh
# Render the game's tracker modules (pb/music: .xm, .mod, .s3m) to Ogg Vorbis for the browser, which cannot
# play modules itself. Needs an ffmpeg with libopenmpt. Usage: sh tools/convert_music.sh   (from web/)
set -e
cd "$(dirname "$0")/.."
for f in archonsoflight.xm ballada.mod greatness.xm lastsun.xm creature.s3m; do
  ffmpeg -hide_banner -loglevel error -y -i "../pb/music/$f" -c:a libvorbis -q:a 1 "music/${f%.*}.ogg"
done
ls -l music

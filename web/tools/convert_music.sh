#!/bin/sh
# Render the game's tracker modules (pb/music: .xm, .mod, .s3m, .it) to Ogg Vorbis for the browser, which cannot
# play modules itself, and re-encode the extended version's Ogg tracks the same way (smaller). Needs an ffmpeg
# with libopenmpt. Usage: sh tools/convert_music.sh   (from web/)
set -e
cd "$(dirname "$0")/.."
for f in archonsoflight.xm ballada.mod greatness.xm lastsun.xm creature.s3m; do
  ffmpeg -hide_banner -loglevel error -y -i "../pb/music/$f" -c:a libvorbis -q:a 1 "music/${f%.*}.ogg"
done
# the special levels (labyrinth.pbi: \Music of the level types; load_sounds.pbi, extended version)
for f in cold.mod illusions.it forest.xm DarkStar.ogg Firesong.ogg HallsOfTheUndead.ogg Nerves.ogg OminousIntro.ogg dungeontheme.ogg AngloZulu.ogg ancientstories.xm; do
  out=$(echo "${f%.*}" | tr 'A-Z' 'a-z')
  ffmpeg -hide_banner -loglevel error -y -i "../pb/music-extended/$f" -c:a libvorbis -q:a 1 "music/$out.ogg"
done
ls -l music

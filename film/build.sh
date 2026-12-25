#!/usr/bin/env bash
# The voice is film/voice.mp3, and film/voice-*.mp3 for the reels.
# Builds the seven videos into film/out. Needs node, ffmpeg, python3 (numpy, scipy)
# and a checkout of https://github.com/doorlessai/explainer-video at commit 2bb84a4
# with `npm ci` done. Point ENGINE at it, and CHROME_PATH at Chrome if it isn't found.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
engine=${ENGINE:-$HOME/.cache/doorlessai/explainer-video}
mkdir -p "$here/out"

for clip in checkin urge slip breathe; do
  [ -f "$here/clips/$clip/0000.jpg" ] && continue
  mkdir -p "$here/clips/$clip"
  ffmpeg -v error -y -i "$here/clips/$clip.mp4" -start_number 0 -q:v 2 "$here/clips/$clip/%04d.jpg"
done

python3 "$here/audio.py" film "$here/out/film.wav"
python3 "$here/audio.py" play "$here/out/play.wav"
python3 "$here/audio.py" reel "$here/out/reel.wav"
for cut in day41 wave clap; do python3 "$here/audio.py" "$cut" "$here/out/$cut.wav"; done

render() { # page, aspect, sound, name
  (cd "$engine" && node core/render/render-video.mjs "$here/$1" --aspect "$2" --fps 30 \
    --audio "$here/out/$3.wav" --out "$here/out/$4.mp4")
}
render index.html 16:9 film outgrow-youtube-16x9 &
render index.html 9:16 film outgrow-shorts-9x16 &
wait
render "index.html?cut=play" 16:9 play outgrow-play-store-16x9 &
render "index.html?cut=reel" 9:16 reel outgrow-reel-9x16 &
wait
for cut in day41 wave clap; do render "index.html?cut=$cut" 9:16 "$cut" "outgrow-reel-$cut" & done
wait

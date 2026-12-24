#!/bin/zsh
# frames.sh <video> <new folder>
# Every frame of a video as ref/0000.jpg..., at 60 fps numbering when the video
# is 60 fps. Prints the size, rate and count to plan the study from.
set -e
[[ -f "$1" && -n "$2" ]] || { echo "usage: frames.sh <video> <new folder>"; exit 1; }
[[ ! -e "$2/ref" ]] || { echo "$2/ref already exists; choose a new folder."; exit 1; }
mkdir -p "$2/ref"
ffprobe -v error -select_streams v:0 -show_entries stream=width,height,avg_frame_rate,nb_frames,duration -of default=nw=1 "$1"
ffmpeg -v error -i "$1" -fps_mode passthrough -q:v 2 -start_number 0 "$2/ref/%04d.jpg"
echo "frames: $(ls "$2/ref" | wc -l | tr -d ' ')"

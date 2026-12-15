#!/usr/bin/env bash
mkdir -p "$HOME/Videos/cctv"

while true; do
  ffmpeg -rtsp_transport udp -i rtsp://192.168.1.1:7070/webcam \
    -c copy -map 0 -f segment -segment_time 600 -reset_timestamps 1 \
    -strftime 1 "$HOME/Videos/cctv/e88_%Y-%m-%d_%H-%M-%S.mp4" \
    -map 0:v -f nut - | ffplay -fflags nobuffer -flags low_delay -framedrop -i -
  sleep 3
done

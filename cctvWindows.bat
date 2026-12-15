@echo off
:loop
ffmpeg -rtsp_transport udp -i rtsp://192.168.1.1:7070/webcam ^
  -c copy -map 0 -f segment -segment_time 600 -reset_timestamps 1 ^
  -strftime 1 "C:\cctv\e88_%%Y-%%m-%%d_%%H-%%M-%%S.mp4" ^
  -map 0:v -f nut - | ffplay -fflags nobuffer -flags low_delay -framedrop -i -
timeout /t 3 /nobreak >nul
goto loop
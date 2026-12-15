# E88view

Watch a live video stream from an E88-style Wi-Fi drone/action camera (`rtsp://192.168.1.1:7070/webcam`) or turn your Linux or Windows PC into a continuous CCTV recorder that saves 10-minute `.mp4` segments while showing the live feed at the same time.

Many low-cost Wi-Fi cameras allow only **one active RTSP connection at a time**. E88view solves this by opening **one** `ffmpeg` connection to the camera, saving segmented `.mp4` files to disk without re-encoding (`-c copy`), and piping the live video stream into `ffplay`.

---

## Repository Files

* `cctv_live_record.sh` — Ready-to-run Linux bash script for live viewing + 10-minute segmented recording with auto-reconnect (automatically creates `$HOME/Videos/cctv`).
* `cctv_live_record.bat` — Ready-to-run Windows batch script for live viewing + 10-minute segmented recording with auto-reconnect (saves to `C:\cctv`).
* `README.md` — Complete setup and usage guide.

---

## How It Works

* **Camera Wi-Fi hotspot:** Your PC connects directly to the camera's Wi-Fi network (such as `WiFI-UFO-b02c38`), where the camera typically listens on `192.168.1.1:7070`.
* **Single stream split:** `ffmpeg` reads `rtsp://192.168.1.1:7070/webcam` once, writes segmented `.mp4` files every `600` seconds (10 minutes), and sends a `nut` stream over standard output (`|`) to `ffplay -i -`.
* **Low CPU usage:** `-c copy` passes the camera's video/audio stream through without re-encoding.
* **Auto-reconnect loop:** Wrapping `ffmpeg` + `ffplay` in a loop automatically restarts the connection after 3 seconds if Wi-Fi drops or the stream resets.

---

## Prerequisites (Required for All Methods)

Before running any script or command, install `ffmpeg` (which includes `ffplay`) and connect your computer to the camera's Wi-Fi hotspot (`WiFI-UFO-b02c38` or similar):

* **Linux (Ubuntu/Debian):**
  ```bash
  sudo apt update && sudo apt install -y ffmpeg
  ```
  *Verify:* Run `ffmpeg -version` and `ffplay -version` and confirm both print version details.

* **Windows:**
  Open **PowerShell** or **Command Prompt** and run:
  ```powershell
  winget install -e --id Gyan.FFmpeg
  ```
  Close the terminal window completely and open a **new** terminal window so Windows loads the updated `PATH`.
  *Verify:* Run `ffmpeg -version` and `ffplay -version` in the new terminal.

---

## Option 1: Live Stream Only (No Recording)

If you only want to watch the live camera feed without saving video files, connect to the camera's Wi-Fi and run this single command in Linux Terminal, Windows Command Prompt, or Windows PowerShell:

```bash
ffplay -fflags nobuffer -flags low_delay -framedrop rtsp://192.168.1.1:7070/webcam
```

Press `q` or close the `ffplay` window to stop.

---

## Option 2: Run Using the Repository Script Files (Recommended for CCTV)

Use this method if you downloaded or cloned `cctvLinux.sh` (Linux) or `cctvWindows.bat` (Windows) from this repository.

### Linux Setup & Running `cctvLinux.sh`

1. **Download or clone the repository**
   Clone the repository (or download `cctvLinux.sh` from GitHub) and open a terminal inside the folder where the script is saved:
   ```bash
   git clone https://github.com/<your-username>/E88view.git
   cd E88view
   ```
   *(If you downloaded the `.sh` file manually in your browser, open a terminal and `cd` into the folder where you saved it, such as `cd ~/Downloads`.)*
   *Verify:* Run `ls -l cctvLinux.sh` and confirm the file is listed.

2. **Make the script executable (one-time step)**
   Linux requires execute permission before running a `.sh` script:
   ```bash
   chmod +x cctvLinux.sh
   ```
   *Verify:* Run `ls -l cctvLinux.sh` and confirm `-rwxr-xr-x` permissions are shown.

3. **Connect to the camera's Wi-Fi network**
   Join the camera's Wi-Fi hotspot from your Linux network settings.
   *Verify:* Run `ping -c 2 192.168.1.1` and confirm replies are returned.

4. **Start the script**
   * **From the terminal:**
     ```bash
     ./cctvLinux.sh
     ```
     *(Or run it from any directory using `bash /path/to/cctvLinux.sh`.)*
   * **From the file manager:** Right-click `cctvLinux.sh` and select **Run as a Program** (if supported by your desktop environment).

   *Verify:* The script automatically creates `$HOME/Videos/cctv`, opens an `ffplay` live preview window, and saves 10-minute `.mp4` files named `e88_YYYY-MM-DD_HH-MM-SS.mp4`.

5. **Stop the script**
   Press `Ctrl + C` in the terminal window running the script.

---

### Windows Setup & Running `cctvWindows.bat`

1. **Create the `C:\cctv` recording folder**
   `cctvWindows.bat` saves video files to `C:\cctv\`, so create this folder first:
   ```cmd
   mkdir C:\cctv
   ```
   *Verify:* Run `dir C:\` and confirm the `cctv` folder exists.

2. **Download `cctvWindows.bat` from GitHub**
   Clone the repository or download `cctvWindows.bat` and place it in `C:\cctv\` (or any folder on your PC).
   *Verify:* Check File Explorer and confirm the file is named `cctvWindows.bat` (not `cctvWindows.bat.txt`).

3. **Connect to the camera's Wi-Fi network**
   Open Windows Wi-Fi settings and connect to the camera's hotspot (`WiFI-UFO-b02c38` or similar).

4. **Start the script**
   Choose any of these three ways to run `cctvWindows.bat`:
   * **Method A — Double-click in File Explorer (easiest):** Open `C:\cctv` in File Explorer and double-click `cctvWindows.bat`. *(If Windows SmartScreen appears, click **More info** -> **Run anyway**.)*
   * **Method B — Run from Command Prompt:**
     ```cmd
     C:\cctv\cctvWindows.bat
     ```
   * **Method C — Run from PowerShell:**
     ```powershell
     .\cctvWindows.bat
     ```

   *Verify:* A console window starts `ffmpeg`, an `ffplay` live window opens, and `e88_YYYY-MM-DD_HH-MM-SS.mp4` segments begin appearing inside `C:\cctv`.

5. **Stop the script**
   Press `Ctrl + C` in the Command Prompt / PowerShell window (or close both the `ffplay` window and the console window).

---

## Option 3: Run Directly Without Downloading Script Files

If someone wants to run the live-view + recording loop directly from a terminal (or create the script file themselves), they can use the commands below.

### Linux Terminal Command (or Create `cctvLinux.sh` Yourself)

1. **Create the recording folder and run the loop directly in terminal:**
   ```bash
   mkdir -p "$HOME/Videos/cctv"

   while true; do
     ffmpeg -rtsp_transport udp -i rtsp://192.168.1.1:7070/webcam \
       -c copy -map 0 -f segment -segment_time 600 -reset_timestamps 1 \
       -strftime 1 "$HOME/Videos/cctv/e88_%Y-%m-%d_%H-%M-%S.mp4" \
       -map 0:v -f nut - | ffplay -fflags nobuffer -flags low_delay -framedrop -i -
     sleep 3
   done
   ```

2. **Or generate `cctvLinux.sh` directly from the terminal:**
   ```bash
   cat <<'EOF' > "$HOME/cctv_live_record.sh"
   #!/usr/bin/env bash
   mkdir -p "$HOME/Videos/cctv"

   while true; do
     ffmpeg -rtsp_transport udp -i rtsp://192.168.1.1:7070/webcam \
       -c copy -map 0 -f segment -segment_time 600 -reset_timestamps 1 \
       -strftime 1 "$HOME/Videos/cctv/e88_%Y-%m-%d_%H-%M-%S.mp4" \
       -map 0:v -f nut - | ffplay -fflags nobuffer -flags low_delay -framedrop -i -
     sleep 3
   done
   EOF
   chmod +x "$HOME/cctvLinux.sh"
   "$HOME/cctvLinux.sh"
   ```

### Windows Command (Create `cctvWindows.bat` Yourself)

1. Create `C:\cctv` (`mkdir C:\cctv`).
2. Open **Notepad**, paste the following, and save as `C:\cctv\cctvWindows.bat` (select **All Files (*.*)** in the Save dialog):
   ```bat
   @echo off
   :loop
   ffmpeg -rtsp_transport udp -i rtsp://192.168.1.1:7070/webcam ^
     -c copy -map 0 -f segment -segment_time 600 -reset_timestamps 1 ^
     -strftime 1 "C:\cctv\e88_%%Y-%%m-%%d_%%H-%%M-%%S.mp4" ^
     -map 0:v -f nut - | ffplay -fflags nobuffer -flags low_delay -framedrop -i -
   timeout /t 3 /nobreak >nul
   goto loop
   ```
3. Double-click `C:\cctv\cctvWindows.bat` to run.

---

## Watching Saved Videos (VLC Media Player)

Because E88view saves recordings as standard `.mp4` segments (`e88_YYYY-MM-DD_HH-MM-SS.mp4`), you can play back any saved clip (or play an entire folder of clips in chronological order) using **VLC Media Player**.

### Linux (Play Saved Clips with VLC)

1. **Install VLC (if not already installed)**
   ```bash
   sudo apt update && sudo apt install -y vlc
   ```
   *Verify:* Run `vlc --version` and confirm VLC prints version details.

2. **Open saved recordings in VLC**
   * **From the file manager:** Open your `Videos/cctv` folder (`$HOME/Videos/cctv`), right-click any `e88_YYYY-MM-DD_HH-MM-SS.mp4` file, and choose **Open With VLC media player**.
   * **From the terminal (play all clips in order):**
     ```bash
     vlc "$HOME/Videos/cctv"/*.mp4
     ```
   *Verify:* VLC opens and plays back the recorded `.mp4` segments smoothly.

### Windows (Play Saved Clips with VLC)

1. **Install VLC (if not already installed)**
   Open **PowerShell** or **Command Prompt** and run:
   ```powershell
   winget install -e --id VideoLAN.VLC
   ```
   *(Or download the installer from [videolan.org](https://www.videolan.org/vlc/).)*
   *Verify:* VLC appears in your Windows Start Menu.

2. **Open saved recordings in VLC**
   * **From File Explorer:** Open `C:\cctv`, right-click any `e88_YYYY-MM-DD_HH-MM-SS.mp4` file, and select **Open with -> VLC media player**.
   * **Play all saved clips as a playlist:** Open **VLC Media Player**, click **Media -> Open Folder...**, select `C:\cctv`, and click **Select Folder**.
   *Verify:* VLC loads the `.mp4` recordings and plays them back with full timeline scrubbing.

---

## Optional Adjustments & Troubleshooting

* **Glitchy video or dropped packets over Wi-Fi:** Open `cctvLinux.sh` or `cctvWindows.bat` in a text editor and change `-rtsp_transport udp` to `-rtsp_transport tcp`. TCP trades a small amount of extra latency for more reliable packet delivery over weak Wi-Fi.
* **Change segment length:** Edit `-segment_time 600` (value is in seconds—for example, `300` for 5-minute clips or `1800` for 30-minute clips).
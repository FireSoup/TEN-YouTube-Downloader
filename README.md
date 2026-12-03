<p align="center">
  <img src="assets/banner.svg" alt="TEN-YT-DL" width="700">
</p>

<h1 align="center">TEN-YouTube-Downloader</h1>

<p align="center">
  A simple Windows batch script for downloading YouTube music (MP3) and video (MP4) using <code>yt-dlp</code>, <code>FFmpeg</code>, and <code>Deno</code>.
</p>

<p align="center">
  <a href="#quick-start"><img src="https://img.shields.io/badge/Platform-Windows%2010%20%2F%2011-0078D6?style=for-the-badge&logo=windows&logoColor=white" alt="Platform: Windows 10 / 11"></a>
  <a href="https://github.com/yt-dlp/yt-dlp"><img src="https://img.shields.io/badge/Engine-yt--dlp-FF0000?style=for-the-badge&logo=youtube&logoColor=white" alt="Engine: yt-dlp"></a>
  <a href="https://github.com/FFmpeg/FFmpeg"><img src="https://img.shields.io/badge/Processing-FFmpeg-007808?style=for-the-badge&logo=ffmpeg&logoColor=white" alt="Processing: FFmpeg"></a>
  <a href="https://github.com/denoland/deno"><img src="https://img.shields.io/badge/Runtime-Deno-000000?style=for-the-badge&logo=deno&logoColor=white" alt="Runtime: Deno"></a>
  <a href="#usage--disclaimer"><img src="https://img.shields.io/badge/Usage-Freeware%20%2F%20All%20Rights%20Reserved-8A2BE2?style=for-the-badge" alt="Usage: Freeware / All Rights Reserved"></a>
</p>

---

## Demo

<!-- Drag and drop demo-video/out/ten-yt-dl-demo.mp4 (6.18 MB) into the GitHub README editor or a draft Issue, then replace the line below with the generated https://github.com/user-attachments/assets/... URL -->
[https://github.com/user-attachments/assets/PASTE-VIDEO-ATTACHMENT-ID-HERE](https://github.com/user-attachments/assets/f581bf44-e548-4321-a435-48431e9bb076
)

---

## Quick Start

1. Click **Code → Download ZIP** and extract the folder (or clone it with `git clone https://github.com/FireSoup/TEN-YouTube-Downloader.git`).
2. Double-click `ten-yt-dl.bat`.
3. If any required tools are missing, press `Y` to install them automatically via `winget`.
4. Choose **Music (MP3)** or **Video (MP4)**, pick your quality, paste a YouTube link, and press Enter.

Your files will be saved in `Downloads\Music` or `Downloads\Video`.

---

## Features

- **Auto-setup:** Detects missing tools (`yt-dlp`, `FFmpeg`, `Deno`) on startup, installs them via `winget`, and refreshes `PATH` without needing a restart.
- **Audio & video quality menus:** Pick `320`, `192`, or `128 kbps` for MP3, or `1080p`, `720p`, or `480p` for MP4.
- **Automatic fallback conversion:** If YouTube doesn't offer the exact stream you picked, it downloads the best available one and converts it quietly with `FFmpeg`.
- **Thumbnails & metadata:** Automatically embeds cover art and track info (title, artist, etc.) into the file.
- **Smart playlist prompt:** If you paste a link to a video inside a playlist, it asks whether to download just that video or the whole playlist.

<details>
<summary><b>Technical details</b></summary>

- **MP3 bitrates:** `320 kbps` (`--audio-quality 0`), `192 kbps`, and `128 kbps` saved to `Downloads\Music`.
- **MP4 format:** Targets H.264 (`avc1`) + AAC (`m4a`) up to your selected height (`1080p` / `720p` / `480p`) for wide player compatibility, saved to `Downloads\Video`.
- **Fallback pipeline:** Downloads the best available stream into `Downloads\.temp_dl`, re-encodes quietly with `FFmpeg` (`libx264` + `aac` with `scale=-2:'min(height,ih)'` for video, or `libmp3lame` for audio), moves the output to `Downloads\`, and deletes `.temp_dl`.
- **Playlist handling:** Single videos and pure `/playlist?list=...` links start immediately; video-in-playlist links prompt for `--no-playlist` (only this video) vs `--yes-playlist` (whole playlist).
- **Windows CMD fixes:** Safely handles `&` and `?` in URLs via delayed expansion, disables CMD QuickEdit mode so accidental clicks don't freeze downloads, and switches legacy Raster Fonts to `Consolas` automatically.

</details>

---

## Requirements & Auto-Install

On Windows 10 / 11 with `winget`, you don't need to hunt for `.exe` files manually — the script installs them for you.

| Tool | `winget` ID | Purpose |
|------|-------------|---------|
| **yt-dlp** | `yt-dlp.yt-dlp` | Downloads video and audio streams |
| **FFmpeg (Essentials)** | `Gyan.FFmpeg.Essentials` | Merges streams, converts to MP3 / MP4, embeds thumbnails, and handles fallback compression |
| **Deno** | `DenoLand.Deno` | JavaScript runtime used by `yt-dlp` for YouTube's JS challenges |

> [!NOTE]
> **No `winget`?** Place `yt-dlp.exe`, `ffmpeg.exe`, and `deno.exe` in the same folder as `ten-yt-dl.bat`. Local executables are checked first.

### Folder Structure

```text
TEN-YouTube-Downloader/
├── ten-yt-dl.bat          ← Run this
├── README.md
├── assets/
│   └── banner.svg
├── yt-dlp.exe             ← Optional (if not installed via winget)
├── ffmpeg.exe             ← Optional (if not installed via winget)
├── deno.exe               ← Optional (if not installed via winget)
└── Downloads/             ← Created automatically
    ├── Music/             ← MP3 files
    ├── Video/             ← MP4 files
    └── .temp_dl/          ← Temp folder for fallback encoding (auto-deleted)
```

---

## Usage & Disclaimer

This is a personal hobby project — free to download and use for personal or educational use. Please don't redistribute or use it commercially without permission. All rights reserved.

This software is provided **"as is"**, without warranty of any kind. The author is not liable for any damages or misuse arising from its use.

> [!WARNING]
> Please respect **YouTube's Terms of Service** and your local **copyright laws**. Only download content you have the right to access, and do not distribute copyrighted material without permission.

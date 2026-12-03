<p align="center">
  <img src="assets/banner.svg" alt="TEN-YT-DL" width="700">
</p>

<h1 align="center">TEN-YouTube-Downloader</h1>

<p align="center">
  A lightweight Windows batch script for downloading YouTube MP3s and MP4s using <code>yt-dlp</code>, <code>FFmpeg</code>, and <code>Deno</code>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Windows%2010%20%2F%2011-0078D6?style=for-the-badge&logo=windows&logoColor=white" alt="Platform: Windows 10 / 11">
  <img src="https://img.shields.io/badge/Engine-yt--dlp-FF0000?style=for-the-badge&logo=youtube&logoColor=white" alt="Engine: yt-dlp">
  <img src="https://img.shields.io/badge/Processing-FFmpeg-007808?style=for-the-badge&logo=ffmpeg&logoColor=white" alt="Processing: FFmpeg">
  <img src="https://img.shields.io/badge/Runtime-Deno-000000?style=for-the-badge&logo=deno&logoColor=white" alt="Runtime: Deno">
  <img src="https://img.shields.io/badge/Usage-Freeware%20%2F%20All%20Rights%20Reserved-8A2BE2?style=for-the-badge" alt="Usage: Freeware / All Rights Reserved">
</p>

---

## Features

- **Dependency check & auto-install:** Checks for `yt-dlp`, `FFmpeg`, and `Deno` on startup (in the script folder or `PATH`). If any are missing, it can install them via `winget` and refresh `PATH` in the same session without restarting.
- **MP3 audio bitrates:** Choose between `320 kbps` (best quality), `192 kbps` (balanced), or `128 kbps` (compact), saved to `Downloads\Music`.
- **MP4 video resolutions:** Choose between `1080p` (Full HD), `720p` (HD), or `480p` (SD) in H.264 + AAC for broad player compatibility, saved to `Downloads\Video`.
- **Fallback & FFmpeg compression:** If YouTube doesn't have the exact stream you picked, it downloads the best available stream to `Downloads\.temp_dl`, quietly re-encodes or downscales it with `FFmpeg` (`libx264` + `aac` for video, `libmp3lame` for audio), saves the result, and deletes the temp folder.
- **Thumbnails & metadata:** Automatically embeds cover art/thumbnails and ID3 / MP4 metadata tags (title, artist, etc.) into the downloaded file.
- **Smart playlist prompt:** Works with both single videos and playlists. If you paste a link to a video inside a playlist, it asks whether to download just that video (`--no-playlist`) or the whole playlist (`--yes-playlist`).
- **URL & CMD reliability:** Safely handles `&` and `?` in YouTube URLs, disables CMD QuickEdit so accidental clicks don't freeze downloads, and switches legacy Raster Fonts to `Consolas` automatically.

---

## Requirements & Auto-Install

On Windows 10 / 11 with `winget`, the script handles missing dependencies on its own so you don't have to hunt for `.exe` files manually.

| Tool | `winget` ID | Purpose |
|------|-------------|---------|
| **yt-dlp** | `yt-dlp.yt-dlp` | Downloads video and audio streams |
| **FFmpeg (Essentials)** | `Gyan.FFmpeg.Essentials` | Merges streams, converts to MP3 / MP4, embeds thumbnails, and handles fallback compression |
| **Deno** | `DenoLand.Deno` | JavaScript runtime used by `yt-dlp` for YouTube's JS challenges |

Packages are installed silently with `--silent --disable-interactivity --accept-package-agreements --accept-source-agreements`.

> [!NOTE]
> **No `winget`?** Place `yt-dlp.exe`, `ffmpeg.exe`, and `deno.exe` in the same folder as `ten-yt-dl.bat`. Local executables are checked first.

---

## Quick Start

1. Clone or download this repository:
   ```bash
   git clone https://github.com/FireSoup/TEN-YouTube-Downloader.git
   ```
   Or click **Code → Download ZIP** and extract it.
2. Double-click `ten-yt-dl.bat`.
3. Press `Y` if any tools are missing and you want `winget` to install them.
4. Pick a mode (`Music` or `Video`) and quality.
5. Paste a YouTube video or playlist URL and press Enter.

### Folder Structure

```text
TEN-YouTube-Downloader/
├── ten-yt-dl.bat          ← Main script
├── README.md
├── assets/
│   └── banner.svg         ← Colored banner graphic
├── yt-dlp.exe             ← Optional if not installed via winget
├── ffmpeg.exe             ← Optional if not installed via winget
├── deno.exe               ← Optional if not installed via winget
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

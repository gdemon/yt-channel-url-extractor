# YouTube Channel URL Extractor

A lightweight Python tool that extracts the latest video URL from a YouTube channel or a custom playlist, **only if the video was published *today***. If there are no new videos published today, it safely returns nothing or alerts the user.

## Motivation & Use Case
The primary goal of this project is to serve as the critical first step in a **local YouTube transcription & summarization pipeline**.

**Why is this necessary?** 
Many YouTube creators do not enable the platform's built-in transcription feature, making it impossible to directly scrape closed captions. While various third-party online tools offer transcription services, they typically require paid subscriptions.

If you have a local machine capable of running LLMs (e.g. your own GPU running **Whisper**), you can bypass these paid services entirely. By automatically extracting a channel's newly published video URL via this script, you can seamlessly feed it into the following automated pipeline:
1. Automatically download the audio track via `yt-dlp`.
2. Generate an accurate, cost-free local transcript via Whisper / WhisperX.
3. Feed the resulting text directly into a locally hosted LLM or APIs (like GPT-4) for daily summarization or insights extraction.

## Features
- **Supports Both Formats**: Works seamlessly with YouTube Channel URLs (e.g., `/@YouTube`) and Custom Playlist URLs (e.g., `/playlist?list=...`).
- **Robust Playlist Parsing**: Automatically checks both the beginning and the end of the lists. This is meant to catch new videos whether the playlist is sorted chronological or reverse-chronological.
- **Accurate Verification**: Bypasses the limitations of `yt-dlp`'s fast playlist extraction (which often misses true `upload_date` values) by querying detailed metadata for candidate videos to prevent false negatives.

## Prerequisites
- Python 3.x
- Virtual Environment (`venv`)
- FFmpeg installed and available on system `PATH` (required for audio slicing and format processing)
- NVIDIA GPU with CUDA support (Recommended for faster local Whisper transcription)

## Installation

Create the virtual environment and install the required packages:

```bash
# 1. Create a virtual environment
python3 -m venv venv

# 2. Activate the virtual environment
# On Linux / macOS:
source venv/bin/activate
# On Windows PowerShell:
.\venv\Scripts\Activate.ps1
# On Windows Command Prompt:
venv\Scripts\activate.bat

# 3. Install requirements
pip install -r requirements.txt

# 4. Install FFmpeg (if not already installed)
# On Ubuntu / Debian:
sudo apt-get install ffmpeg
```

## Usage

### Method 1: Using the Python CLI
You can pass the target URL directly as an argument to the python script:
```bash
# For a Channel
python main.py "https://www.youtube.com/@YouTube"

# For a Playlist
python main.py "https://www.youtube.com/playlist?list=PLVu0pIxQ7F-yvxR_dCP_zBgChK3s84b99"

# Download audio if a new video is found today
python main.py "https://www.youtube.com/@YouTube" -d

# Bypass bot verification using cookies from a browser (e.g. chrome, firefox)
python main.py "https://www.youtube.com/@YouTube" --cookies-from-browser chrome

# Bypass bot verification using a specific cookies file
python main.py "https://www.youtube.com/@YouTube" --cookies "C:\path\to\cookies.txt"

# Specify custom output directory for downloaded audio / transcripts
python main.py "https://www.youtube.com/@YouTube" -d -o "C:\path\to\output"
```
*(Note: You can also set the `OUTPUT_DIR` environment variable, which all pipeline scripts will automatically honor).*

> [!TIP]
> **Bypassing Bot Verification**: If you encounter the error `Sign in to confirm you’re not a bot`, you can export your cookies in Netscape format and save them as `cookies.txt` in the project root directory. The script will automatically load it. For full details on cookie extraction and other browser options, see [cookies_guide.md](doc/cookies_guide.md).

### Method 2: Using Quick Startup Batch / Shell Scripts

#### 1. Windows Batch File (`extract.bat`)
For quick execution on Windows without opening a terminal every time:
1. Open `extract.bat` with any text editor (like Notepad).
2. Modify the `CHANNEL_URL` variable to your desired YouTube URL:
   ```bat
   set CHANNEL_URL=https://www.youtube.com/playlist?list=PLVu0pIxQ7F-yvxR_dCP...
   ```
3. Double-click `extract.bat` in Windows File Explorer to run it. (Alternatively, run `extract.bat -d` from a terminal to download the audio automatically).

#### 2. Daily Tasks Automation Scripts (`scripts/ast.sh` & `scripts/ast.bat`)
To run the automated download and ASR pipeline and save the resulting audio and transcript files into a dedicated daily tasks directory:
- **On Linux**:
  ```bash
  ./scripts/ast.sh
  ```
  *(Exports `OUTPUT_DIR="/home/edgar/Documents/daily_tasks"` by default, automatically manages venv activation, and saves results directly to the daily tasks folder).*
- **On Windows**:
  ```bat
  scripts\ast.bat
  ```
  *(Exports `OUTPUT_DIR="C:\Users\gdemon\daily-work\ast"` by default).*

### Method 3: Full Automation Pipeline (Download & Transcribe)
If you want to fully automate the process of finding the newest video, downloading its audio, and transcribing it to text using local GPU acceleration, use `run_pipeline.py`:
```bash
python run_pipeline.py "https://www.youtube.com/playlist?list=YOUR_PLAYLIST_ID"
```
This script acts as the master controller:
1. It uses `main.py` to check for new videos today.
2. It checks if the audio file for the latest video already exists locally. If so, it skips downloading and transcribing to avoid redundant effort.
3. If not, it natively extracts the highest quality audio (without re-encoding) and retrieves the exact `webm` format file.
4. It passes the audio file automatically to `asr_converter.py` which loads the `faster-whisper` AI model into your GPU and outputs a precise `.txt` transcript with timestamps.

### Method 4: API-based Automation Pipeline (Google Speech Recognition API)
If you want to run the pipeline but do not have an NVIDIA GPU or do not want to download the local Whisper model, you can use `run_pipeline_api.py`. This script uses Google's free/anonymous Speech Recognition API:
```bash
python run_pipeline_api.py "https://www.youtube.com/playlist?list=YOUR_PLAYLIST_ID"
```
This script works identically to `run_pipeline.py`, but it runs ASR via the internet-based Google API (in chunks of 30 seconds, using parallel workers).

### Method 5: Direct URL Pipeline (Download & Transcribe)
If you already have a specific YouTube video URL and want to bypass the daily channel check to directly download and transcribe it, use `run_pipeline_url.py`:
```bash
python run_pipeline_url.py "https://www.youtube.com/watch?v=KzndAUJQZgI"
```

## How It Works
To remain fast while providing accurate dates without getting blocked by YouTube:
1. The script first fetches the "flat" structure of the entire playlist (~1-2 seconds).
2. It slices the top 5 and bottom 5 videos as "candidates."
3. It selectively fetches detailed metadata (which contains verified `upload_date`) only for these candidates until it finds a match for today's date.

## 🔒 Private Scripts
If you want to create your own personal scripts, batch files, or workflows without having them tracked by Git, you can place them inside the `my_priv_script/` folder. This directory is included in `.gitignore`, ensuring that any API keys, custom commands, or private channel URLs you store here remain strictly local to your machine.

## 🤖 AI Development Context
This project was primarily developed and is maintained by an AI Agent. To ensure smooth iterations, continuous development, and context-sharing across different AI sessions, this repository utilizes standard AI-handoff documents:

- **`PROJECT_CONTEXT.md`**: Provides the AI with the overarching business logic, project constraints, directory structures, and strict coding conventions. **When developing new features, the AI must read this first.**
- **`HANDOFF.md`**: Acts as a state-saving document. It records the progress of the current session, completed features, known unresolved bugs, and the next steps. **The AI updates this at the end of its session and reads it at the beginning of the next.**

If you are using another AI assistant to maintain or extend this code, please point the AI to read these two documents before it begins coding.

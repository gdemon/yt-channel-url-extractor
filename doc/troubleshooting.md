# YouTube 錯誤與障礙排除指南 (Troubleshooting Guide)

## 1. HTTP Error 403: Forbidden 錯誤

當執行 `test_download_api.bat` 或下載管線時遇到以下錯誤：
```text
yt_dlp.networking.exceptions.HTTPError: HTTP Error 403: Forbidden
yt_dlp.utils.DownloadError: ERROR: unable to download video data: HTTP Error 403: Forbidden
```

### 🔴 原因說明
YouTube 經常升級影音串流簽名（Cipher / Player JS / SABR Token 驗證機制）。當 `yt-dlp` 版本較舊，或是請求特定格式（如純音訊 `format 251`）受到限制時，YouTube 的影音 CDN (googlevideo.com) 會直接回傳 `403 Forbidden` 拒絕下載。

---

### 🟢 解決方案 (Solutions)

#### 1. 升級 `yt-dlp` 至最新版本 (最有效)
在虛擬環境中執行以下命令升級 `yt-dlp` 套件：
```cmd
.\venv\Scripts\python.exe -m pip install --upgrade yt-dlp
```
*註：`yt-dlp` 社群維護極為頻繁，遇到 403 錯誤時優先升級套件即可解決 90% 以上的問題。*

#### 2. 音訊格式自動退避 (Format Fallback)
專案內的核心腳本 (`run_pipeline_api.py`, `run_pipeline.py`, `run_pipeline_url.py`, `main.py`) 已統一將下載格式設定為：
```python
'format': '251/bestaudio/best'
```
這意味著：
- 系統會優先嘗試下載最高音質的 Opus 格式 (`251`)。
- 若 `251` 受到 YouTube 403 限制或無法取得，系統會自動退避 (Fallback) 至其他可用之最佳音訊格式 (`bestaudio`/`best`)，確保管線不中斷。

#### 3. 預設 Player Client 與獨立 Context (Default Player Client & Isolated Context)
專案的核心腳本 (`run_pipeline_api.py`, `run_pipeline.py`, `run_pipeline_url.py`, `main.py`) 已採用多層防禦：
- **交由 `yt-dlp` 自動選擇 Player Client**：不再強制指定 `'player_client': ['android', 'web']`（因 YouTube 針對 Android client 啟用 SABR-only 串流實驗時會導致該 client 僅回傳 storyboard 圖片而報錯 `Requested format is not available`），改由新版 `yt-dlp` 自動協調可用的 client（如 `visionos` 等）取得合法的媒體串流 URL。
- **Context 隔離**：將檔名預檢 (`download=False`) 與實際下載 (`download=True`) 拆為獨立的 `yt_dlp.YoutubeDL` 上下文，防止過期的串流 URL Token 重複使用導致的 403 錯誤。

#### 4. 搭配 Cookie 驗證
若升級後仍遇到存取限制，請參考 [cookies_guide.md](cookies_guide.md) 放置 `cookies.txt` 或加入 `--cookies-from-browser` 參數。

---

## 2. 批次腳本與 ASR 轉譯管線執行常見問題 (Batch Scripts & ASR Pipeline)

### 1. 終端機長時間無進度輸出或看似凍結
- **原因**：Python 在被批次檔呼叫或標準輸出重導向時，預設會使用 block buffer，導致轉譯進度 (`[x/total] Success`) 直到整個執行結束前都不會印出。
- **解決方式**：
  - 批次腳本執行 Python 時加上 `-u` 引數（如 `python -u run_pipeline_api.py ...`）。
  - `transcribe_api.py` 已啟用 `line_buffering=True` 與即時 `flush=True`，確保每個 chunk 轉譯成功時即時印出進度。

### 2. 視窗閃退或無法看清執行結果
- **原因**：雙擊 `.bat` 執行時，若無 `pause`，腳本結束或遇到錯誤時 CMD 視窗會瞬間關閉。另外若未切換工作目錄，會導致檔案儲存於子目錄且找不到根目錄之 `cookies.txt`。
- **解決方式**：
  - 批次檔開頭加入 `cd /d "%~dp0\.."` 確保工作目錄為專案根目錄。
  - 批次檔結尾加入 `pause` 避免視窗自動關閉。

### 3. 已下載音訊但未轉譯成逐字稿 (.txt)
- **原因**：舊版邏輯若發現目標音訊已存在，會直接終止管線，導致若上次轉譯中斷時永遠無法自動補轉。
- **解決方式**：`run_pipeline_api.py` 已優化為：若音檔已存在但逐字稿 (`.txt`) 尚未生成，會自動跳過下載步驟，直接以現有音檔進行 ASR 轉譯；只有當音檔與逐字稿皆存在時才會完全跳過。

### 4. 產生的音訊與逐字稿未儲存在外部腳本指定目錄 (Output Directory Configuration)
- **原因**：外部腳本（例如 Windows 下的 `ast.bat` 或 Linux 下的 `ast.sh`）中切換了工作目錄（例如 Windows 下 `cd /d C:\Users\...\ast` 或 Linux 下 `cd /home/edgar/Documents/daily_tasks`），但若呼叫的子腳本（如 `test_download_api.bat`）內部強制切換至專案根目錄，可能導致未帶參數時檔案被預設下載至專案根目錄。
- **解決方式**：
  - 各管線腳本（`run_pipeline_api.py`、`run_pipeline.py`、`run_pipeline_url.py`、`main.py`）均已支援 `-o / --output-dir` 參數，並會自動優先讀取環境變數 `OUTPUT_DIR`。
  - **Windows**：在外層批次檔中加入 `set "OUTPUT_DIR=C:\目標目錄"`，即可讓下載音檔及 `.txt` 逐字稿自動統一儲存至該指定目錄。
  - **Linux**：在外層 Shell 腳本（例如 `scripts/ast.sh`）中加入 `export OUTPUT_DIR="/home/edgar/Documents/daily_tasks"`，管線執行時即會自動將音檔與逐字稿儲存至 `/home/edgar/Documents/daily_tasks`。

### 5. Linux 環境下缺少 ffmpeg 系統工具導致音訊切片/轉譯失敗 (Missing ffmpeg on Linux)
- **原因**：音訊處理函式庫 `pydub` 與語音切片流程依賴系統層級的 `ffmpeg` 工具。若 Linux PATH 中未安裝 `ffmpeg`，會拋出 `Couldn't find ffmpeg or avconv` 及 `Error: 'ffmpeg' was not found on your system PATH`。
- **解決方式**：
  在 Linux 終端機執行套件管理工具安裝：
  ```bash
  sudo apt-get update && sudo apt-get install -y ffmpeg
  ```



### 5. 批次檔使用 `cmd /k` 或絕對路徑呼叫導致卡死或失敗
- **原因**：批次檔內部若使用 `cmd /k <路徑>` 呼叫子批次檔，會開啟一個子終端機且永遠不會自動退出，造成自動化執行或排程卡死；同時寫死絕對路徑與呼叫已 Git 忽略的私有路徑會導致其他機器執行時回報路徑不存在。
- **解決方式**：
  - 批次檔呼叫請使用 `call`，並使用相對路徑 `%~dp0` 定位專案目錄與虛擬環境。
  - 統一於開頭加入 `chcp 65001 > nul` 確保 UTF-8 輸出，避免繁體中文檔名或輸出亂碼。

### 6. 清單包含已下架/私人影片跳出 `ERROR` 偽報錯
- **原因**：播放清單中若包含已下架或轉為私人的影片，`yt-dlp` 於探測階段預設會將錯誤訊息輸出至 `sys.stderr`。
- **解決方式**：`main.py` 的 `YTDLPQuietLogger` 已擴充為同時過濾 `Private video` 與 `Video unavailable`，保持終端機輸出乾淨，避免誤判為腳本中斷。


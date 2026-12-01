# 🔄 交接檔案 (Handoff Status)
> **最後更新時間**：2026-12-01 21:13 (每次結束 session 前請 AI 更新此時間與內容)

## 📌 1. 當前開發進度 (Current Status)
- **目前專注的任務**：修復 YouTube 啟用 SABR-only 串流實驗後，因腳本強制指定 `player_client: ['android', 'web']` 導致 `Requested format is not available` 下載失敗的問題。
- **系統狀態**：跨平台（Windows 與 Linux）執行環境齊全，全部主要指令、ASR API 與本地 GPU 轉譯管線均運作正常；已移除各管線腳本中過時的 `player_client` 限制，交由 `yt-dlp` 自動選用可用 client（如 `visionos`）取得 `251` 音訊格式。

## ✅ 2. 上次 Session 完成的事項 (Completed in Last Session)
- **修復 `Requested format is not available` 下載錯誤**：
  - **移除硬編碼的 `player_client` 限制**：從 `run_pipeline_api.py`、`run_pipeline.py`、`run_pipeline_url.py` 與 `main.py` 移除 `'extractor_args': {'youtube': {'player_client': ['android', 'web']}}`，避免因 YouTube 對 Android client 啟用 SABR-only 串流實驗而僅回傳 storyboard 圖片。
  - **更新故障排除指南**：更新 `doc/troubleshooting.md` 中關於 Player Client 的說明。
- **完成 Linux 版本每日任務執行腳本 (`scripts/ast.sh`) 與跨平台同步**：
  - **實作與優化 `scripts/ast.sh`**：對齊 `scripts/ast.bat` 行為，導出 `OUTPUT_DIR="/home/edgar/Documents/daily_tasks"`，導入 `readlink -f` 支援軟連結解析、自動偵測啟用 `venv`/`.venv`，支援呼叫 `my_priv_script/test_download_api.sh`（無私有腳本時自動 fallback 執行 `run_pipeline_api.py`），並同步建立 `my_priv_script/test_download_api.sh` 與 `my_priv_script/test_download.sh`。
  - **補齊 Linux 運行環境與端到端實測**：安裝 `yt-dlp`、`requests`、`pydub`、`SpeechRecognition` 與系統工具 `ffmpeg`，並實測成功輸出 `.mp4` 與 `.txt` 至 `/home/edgar/Documents/daily_tasks`。
  - **補齊 Linux 測試腳本**：於 `scripts/test/test_output_dir.py` 新增 Linux 輸出目錄測試，並新增 `scripts/test/test_output_dir.sh` 與 `scripts/test/test_ast.sh`。
  - **全面同步更新技術文件**：更新 `doc/troubleshooting.md`、`README.md`、`PROJECT_CONTEXT.md` 與 `HANDOFF.md`。
- **修復 `scripts/ast.bat` 與外部呼叫執行失敗問題**：
  - **解除 `cmd /k` 永久掛起問題**：移除 `ast.bat` 中的 `cmd /k` 與絕對路徑相依，改以專案相對路徑切換至專案根目錄並直接呼叫管線腳本，解決自動化與終端機執行卡死問題。
  - **過濾失效影片偽報錯**：在 `main.py` 的 `YTDLPQuietLogger` 中加入 `"Video unavailable"` 過濾條件，避免播放清單含有下架影片時輸出醒目的 `ERROR` 偽錯誤訊息。
  - **同步使用者工作目錄批次檔**：同步更新 `C:\Users\gdemon\ast.bat` 與 `my_priv_script\test_download_api.bat` 的編碼與執行設定。
  - **更新故障排除指南**：於 `doc/troubleshooting.md` 新增關於 `cmd /k` 陷阱與下架影片日誌過濾之說明文件。
- **修復 `test_download_api.bat` 與 `run_pipeline_api.py` 執行問題**：
  - **工作目錄切換與防閃退**：在 `my_priv_script/test_download_api.bat` (及 `test_download.bat`) 開頭加入 `cd /d "%~dp0\.."` 確保執行時位於專案根目錄，解決音檔被下載到子目錄與找不到根目錄 `cookies.txt` 的問題；結尾加入 `pause` 避免雙擊時視窗瞬間關閉。
  - **即時無緩衝輸出**：批次檔執行 Python 加入 `-u` 參數，並在 `scripts/transcribe_api.py` 配置 `line_buffering=True` 以及為所有 `print` 加入 `flush=True`，解決 ASR 轉譯期間終端機看似當機、毫無輸出的問題。
  - **音檔存在時自動接續 ASR**：優化 `run_pipeline_api.py` 的重複檔案檢查邏輯。若音訊/影片檔已存在，會檢查逐字稿 (`.txt`) 是否存在：若兩者皆存在才略過；若只有音檔存在則自動跳過下載、直接以現存檔案進行 ASR 轉譯。
  - **轉譯逾時保護**：在 `scripts/transcribe_api.py` 為 Google Speech Recognition API 加上 30 秒 `operation_timeout`，避免 HTTP 連線異常時無限制懸掛。
  - **更新說明文件**：更新 [doc/troubleshooting.md](file:///d:/project_git/yt-channel-url-extractor/doc/troubleshooting.md) 補充 ASR 管線與批次檔常見問題與對策。

- **實作 API 版本的一鍵執行流水線 (`run_pipeline_api.py`)**：
  - 新增 `run_pipeline_api.py`，串接 `main.py` 檢查最新影片下載，並呼叫 `scripts/transcribe_api.py`（Google Speech Recognition API）來處理轉譯，不依賴本機 GPU 及 Whisper 模型。
  - 新增測試腳本 `scripts/test/test_pipeline_api.bat` 供快速測試與驗證。
  - 更新 `PROJECT_CONTEXT.md` 與 `README.md` 以同步最新工具與使用說明。
  - 更新 `requirements.txt` 以補齊 `transcribe_api.py` 依賴的 `pydub` 與 `SpeechRecognition` 套件。

- **新增最新音檔已存在時跳過之邏輯**：
  - 在 `run_pipeline.py` 中，透過 `yt_dlp.YoutubeDL` 先以 `download=False` 模式抓取今日最新影片的詳細資訊，以計算預期檔名（例如 `expected_file`）。
  - 若 `expected_file` 已經存在於本地，則在下載前安全跳過 (skip) 整個流程，避免重複下載與 ASR 轉譯。
  - 此重構優化了網路資源及本地 GPU 的使用效率。

- **新增 Cookie 及瀏覽器 Cookie 驗證機制 (先前 Session)**：
  - **自動偵測功能**：當專案根目錄下存在 `cookies.txt` 時，所有指令（`main.py`、`run_pipeline.py`、`run_pipeline_url.py`）會自動加載，無須額外參數。
  - **命令列支援**：所有主要 Python 腳本皆升級為 `argparse`，並統一支援 `--cookies` 及 `--cookies-from-browser`。
  - **腳本與文檔**：於 `scripts/test/` 新增 `test_cookies.bat`，並於 `doc/` 下新增 `cookies_guide.md` 提供完整指南。

- **錯誤訊息抑制與優化 (先前 Session)**：
  - **略過 Private Video 警告**：為了解決 `yt-dlp` 在過濾候選清單時，遇到私人影片 (Private video) 會強迫在硬體主控台印出 `ERROR` 訊息的干擾問題，新增自定義 `YTDLPQuietLogger` 記錄器，精準過濾並隱藏該項錯誤，保持終端機輸出乾淨。

- **純本地化 GPU 語音轉譯與流水線重構 (先前 Session)**：
  - **核心轉換**：為了最大化利用使用者的 RTX 3090 顯卡並避開 Python 3.14 的 PyTorch 不穩定與 API 限制，毅然放棄私有 ASR API，全面改採 `faster-whisper` (CTranslate2) 為底層引擎，實現超高速本地化 GPU 轉錄。
  - **管線建立**：撰寫 `run_pipeline.py` 自動銜接 `main.py` 與 `asr_converter.py`，保持原始 `webm` 音軌並安全傳遞，不再仰賴 .bat 做字串擷取。
  - **結構重整**：排除原本綁定私有金鑰的疑慮後，將 `run_pipeline.py` 與 `asr_converter.py` 從 `my_priv_script` 深處移出至 Repo Root，成為專案的正式開源工具。
  - **細節優化**：完善了 `my_priv_script/test_download.bat` 的絕對路徑指標（`%~dp0`），讓使用者不論身處哪個子資料夾執行都不會強迫改變工作目錄 (wd)，且輸出會留在使用者當前操作地。
  - **文件同步**：對 `requirements.txt`、`README.md` (新增 Method 3) 及 `PROJECT_CONTEXT.md` (定義檔案職責) 完成了文件迭代維護。

- **Podcast 抓取重構與測試指令新增 (本 Session 補充)**：
  - **引數化網址**：修改了 `fetch_podcast.py`，將原本寫死的 RSS URL 改由 CLI 外部參數傳入，增加重用度。
  - **新增測試批次檔**：遵循專案規範在 `scripts/test/` 中新增 `test_podcast.bat`，可用於快速測試帶入目標網址至 `fetch_podcast.py` 進行下載與 ASR 轉換流程。

- **GPU 運行環境修復與警告抑制 (本 Session 補充)**：
  - **補齊 CUDA DLLs**：針對 `faster-whisper` (CTranslate2) 在 Windows 下找不到 `cublas64_12.dll` 導致的崩潰，將 `nvidia-cublas-cu12` 及 `nvidia-cudnn-cu12` 寫入 `requirements.txt`。同時於 `asr_converter.py` 寫入啟動邏輯，動態注入 pip site-packages 路徑至系統 `PATH`，實現免安裝全域 CUDA Toolkit 的隨插即用。
  - **清理終端機訊號**：在各腳本導入 `HF_HUB_DISABLE_SYMLINKS_WARNING=1` 以封鎖 HuggingFace Cache 系統在 Windows 沒有開發者權限時拋出的無意義警告，還給使用者乾淨的 Console 畫面。
## 📁 歷史更新 (Past Sessions)
- **新增下載功能**：
  - 於 `main.py` 增加 `-d` (`--download`) 選項自動透過 `yt-dlp` 下載純音頻以利後續處理。
  - 修改 `extract.bat` 允許傳遞 `%*` 參數。在 `scripts/test/` 新增 `test_download.bat`。
- **環境建置與結構建立**：
  - 建立 `requirements.txt` 加入 `yt-dlp` 依賴。
  - 編寫 `extract.bat` 提供 Windows 下一鍵自動啟動 `venv` 並帶入網址參數的便捷方式。
- **核心擷取邏輯開發 (`main.py`)**：
  - 實作了混合式抓取機制，設計「雙向候選捕捉」與 `extract_flat=False` 等機制。
- **文檔撰寫與專案情境更新**：
  - 完成 `README.md` 與 `PROJECT_CONTEXT.md`。

## 🚀 3. 下一步 / 待辦事項 (Next Steps / To-Do)
- [ ] **通知整合 (Notification Integration)**：考慮未來將抓取結果串接 Discord, Telegram 或 Line Notify，達到即時推播通知。
- [ ] **排程自動化 (Scheduling)**：可考慮加入 Windows 工作排程器 (Task Scheduler) 或 GitHub Actions 教學，讓此腳本能每日定時自動觸發。
- [ ] **多重 URL 支援**：未來若需一次檢查多個頻道，可將 `main.py` 擴充為讀取 `urls.txt` 並批次檢查。

## 🐛 4. 已知未解 Bug / 技術債 (Known Bugs & Technical Debt)
- **技術債 (效能限制)**：為了避開 YouTube 封鎖，目前只檢查頭尾各 5 部影片的詳細日期。如果該 Playlist 在一天內被塞入超過 5 部以上的舊影片或新影片（即極端更新狀況），可能會導致目標影片被擠出檢查範圍而漏抓。
- **技術債 (IP Rate Limiting)**：如果未來擴充為同時檢查幾百個頻道，`yt-dlp` 短時間內下載大量 Detailed Metadata 會有被 YouTube 暫時封鎖 IP 的風險，可能需要加入 `time.sleep()` 或代理池。

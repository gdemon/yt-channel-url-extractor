@echo off
chcp 65001 > nul
setlocal
set "OUTPUT_DIR=C:\Users\gdemon\daily-work\ast"

rem Switch to project root and activate virtualenv
cd /d "%~dp0\.."
call venv\Scripts\activate.bat

echo Running ASR pipeline (Download + Voice to Text)
python -u run_pipeline_api.py "https://www.youtube.com/playlist?list=PLVu0pIxQ7F-yvxR_dCP_zBgChK3s84b99"
python -u run_pipeline_api.py "https://www.youtube.com/playlist?list=PLVu0pIxQ7F-y5amt3ePI8nlFGLvMZtBPF"
python -u run_pipeline_api.py "https://www.youtube.com/playlist?list=PLVu0pIxQ7F-ywTXU3Ui5X4AzRdjqdWltm"

pause

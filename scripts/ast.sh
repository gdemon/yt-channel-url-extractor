#!/usr/bin/env bash
set -e

# Resolve repository paths first before cd (support symlinks)
SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Configure UTF-8 encoding
export LC_ALL=C.UTF-8 2>/dev/null || export LC_ALL=en_US.UTF-8 2>/dev/null || true

# Target output directory for daily tasks
export OUTPUT_DIR="${OUTPUT_DIR:-/home/edgar/Documents/daily_tasks}"
mkdir -p "$OUTPUT_DIR"
cd "$OUTPUT_DIR"

# Activate virtual environment if available
if [ -f "$REPO_ROOT/venv/bin/activate" ]; then
    source "$REPO_ROOT/venv/bin/activate"
elif [ -f "$REPO_ROOT/.venv/bin/activate" ]; then
    source "$REPO_ROOT/.venv/bin/activate"
fi

# Execute private script (mirroring ast.bat) or fallback to run_pipeline_api.py directly
# rem bash "$REPO_ROOT/my_priv_script/test_download.sh"
if [ -f "$REPO_ROOT/my_priv_script/test_download_api.sh" ]; then
    bash "$REPO_ROOT/my_priv_script/test_download_api.sh" "$@"
else
    # Default to 理財達人秀 (EBC moneyshow) playlist URL or custom passed URL
    DEFAULT_CHANNEL_URL="https://www.youtube.com/playlist?list=PLVu0pIxQ7F-yvxR_dCP_zBgChK3s84b99"
    CHANNEL_URL="${1:-$DEFAULT_CHANNEL_URL}"
    if [ $# -gt 0 ]; then
        shift
    fi

    echo "Running ASR pipeline with output directory: $OUTPUT_DIR"
    python3 -u "$REPO_ROOT/run_pipeline_api.py" "$CHANNEL_URL" "$@"
fi

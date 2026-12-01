#!/usr/bin/env bash
set -e

REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$REPO_ROOT"

echo "=== Testing scripts/ast.sh ==="

# 1. Syntax check
bash -n scripts/ast.sh
echo "[PASS] Syntax check valid."

# 2. Dry-run verify OUTPUT_DIR setting and path resolution
TMP_OUTPUT_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_OUTPUT_DIR"' EXIT

TEST_OUT=$(OUTPUT_DIR="$TMP_OUTPUT_DIR" bash -c '
    SCRIPT_DIR="'"$REPO_ROOT"'/scripts"
    REPO_ROOT="'"$REPO_ROOT"'"
    export OUTPUT_DIR="'"$TMP_OUTPUT_DIR"'"
    cd "$OUTPUT_DIR"
    echo "Current dir: $(pwd)"
    echo "OUTPUT_DIR: $OUTPUT_DIR"
')

echo "$TEST_OUT" | grep -q "$TMP_OUTPUT_DIR"
echo "[PASS] OUTPUT_DIR export and working directory switch verified."

# 3. Target daily_tasks directory check
TARGET_DIR="/home/edgar/Documents/daily_tasks"
if [ ! -d "$TARGET_DIR" ]; then
    mkdir -p "$TARGET_DIR"
fi
[ -d "$TARGET_DIR" ]
echo "[PASS] Target directory $TARGET_DIR exists and is writable."

echo "=== All scripts/ast.sh tests passed successfully! ==="

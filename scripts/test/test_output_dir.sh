#!/usr/bin/env bash
set -e

cd "$(dirname "$0")/../.."

if [ -f venv/bin/activate ]; then
    source venv/bin/activate
elif [ -f .venv/bin/activate ]; then
    source .venv/bin/activate
fi

echo "Running test for output directory support on Linux..."
python3 scripts/test/test_output_dir.py

echo "Validating scripts/ast.sh syntax and configuration..."
bash -n scripts/ast.sh
echo "All output directory tests passed successfully!"

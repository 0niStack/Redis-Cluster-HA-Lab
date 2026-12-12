#!/usr/bin/env bash
# Step 5: Connect from a Python app using a cluster-aware client
set -euo pipefail
cd "$(dirname "$0")"

python3 -m venv .venv
. .venv/bin/activate
pip install --upgrade pip redis
python app.py

#!/usr/bin/env bash

# Fail fast, fail early, fail loud.
set -euo pipefail

workspace_dir="$PWD"

echo "==> Upgrading OS packages"
sudo apt-get update
sudo apt-get upgrade --yes

echo "==> Installing required packages and useful development tools"
sudo apt-get install --yes file python3-full ripgrep starship

echo "==> Installing uv"
command -v uv >/dev/null 2>&1 || curl -LsSf https://astral.sh/uv/install.sh | sh
export PATH="$HOME/.local/bin:$PATH"

echo "==> Installing Python 3.12"
# Pre-commit's docformatter hook also needs a plain `python3.12` on PATH
# (see the language_version pin in lightning/.pre-commit-config.yaml).
uv python install 3.12

echo "==> Setting up Lightning's Python and venv"
cd "$workspace_dir/lightning"
uv venv --allow-existing --python 3.12
source .venv/bin/activate
make setup

echo "==> Installing workspace Python dependencies"
cd "$workspace_dir/workspace"
uv sync --python 3.12

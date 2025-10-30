#!/usr/bin/env bash
set -euo pipefail
echo "[WSL CUDA] Checking NVIDIA runtime…"
if ! command -v nvidia-smi >/dev/null 2>&1; then
  echo "nvidia-smi not found. Install NVIDIA driver with CUDA support on Windows and enable WSL GPU."
  exit 1
fi
nvidia-smi
echo "[WSL CUDA] OK"

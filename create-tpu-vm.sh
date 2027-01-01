#!/bin/bash
set -euo pipefail

PROJECT_ID="${GOOGLE_CLOUD_PROJECT:-${1:-}}"
ZONE="${GOOGLE_CLOUD_ZONE:-us-central1-b}"
TPU_NAME="${TPU_NAME:-domain-tpu}"
ACCELERATOR_TYPE="${TPU_ACCELERATOR_TYPE:-v4-8}"
TPU_VERSION="${TPU_VERSION:-tpu-ubuntu2204-base}"

if [ -z "$PROJECT_ID" ]; then
  PROJECT_ID="$(gcloud config get-value project 2>/dev/null || true)"
fi

if [ -z "$PROJECT_ID" ] || [ "$PROJECT_ID" = "(unset)" ]; then
  echo "Set GOOGLE_CLOUD_PROJECT or pass a project ID:" >&2
  echo "  ./create-tpu-vm.sh YOUR_PROJECT_ID" >&2
  exit 1
fi

if ! command -v gcloud >/dev/null 2>&1; then
  echo "Google Cloud CLI (gcloud) is required." >&2
  exit 1
fi

gcloud auth print-access-token >/dev/null
gcloud config set project "$PROJECT_ID"

gcloud services enable \
  compute.googleapis.com \
  tpu.googleapis.com

echo "Creating TPU VM $TPU_NAME in $ZONE..."
gcloud compute tpus tpu-vm create "$TPU_NAME" \
  --zone="$ZONE" \
  --accelerator-type="$ACCELERATOR_TYPE" \
  --version="$TPU_VERSION"

gcloud compute tpus tpu-vm describe "$TPU_NAME" --zone="$ZONE"

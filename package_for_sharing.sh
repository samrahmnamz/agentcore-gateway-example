#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

DEFAULT_NAME="$(basename "$ROOT_DIR")-share-$(date +%Y%m%d-%H%M%S).zip"
OUTPUT_ZIP="${1:-$DEFAULT_NAME}"

# Make output path absolute when a relative name is provided.
if [[ "$OUTPUT_ZIP" != /* ]]; then
  OUTPUT_ZIP="$ROOT_DIR/$OUTPUT_ZIP"
fi

# Avoid recursive inclusion when writing inside the repo.
OUTPUT_BASENAME="$(basename "$OUTPUT_ZIP")"
USE_ZIP=false

if command -v zip >/dev/null 2>&1; then
  USE_ZIP=true
fi

EXCLUDES=(
  ".git/*"
  ".terraform/*"
  "*/.terraform/*"
  "*.tfstate"
  "*.tfstate.*"
  "*.tfvars"
  "*.tfvars.json"
  "*policy_engine_id.txt"
  "*policy_engine_arn.txt"
  "*/response.json"
  "*/lambda.zip"
  "*.log"
  "*.tmp"
  "__pycache__/*"
  "*/__pycache__/*"
  ".DS_Store"
  ".idea/*"
  ".vscode/*"
  "$OUTPUT_BASENAME"
)

rm -f "$OUTPUT_ZIP"

if [ "$USE_ZIP" = true ]; then
  zip -r "$OUTPUT_ZIP" . -x "${EXCLUDES[@]}"
  echo "Created share-safe archive: $OUTPUT_ZIP"
  exit 0
fi

if ! command -v tar >/dev/null 2>&1; then
  echo "Error: neither zip nor tar is installed."
  exit 1
fi

OUTPUT_TAR="$OUTPUT_ZIP"
if [[ "$OUTPUT_TAR" == *.zip ]]; then
  OUTPUT_TAR="${OUTPUT_TAR%.zip}.tar.gz"
fi

echo "zip not found; using tar.gz instead."
echo "Output: $OUTPUT_TAR"

rm -f "$OUTPUT_TAR"

TAR_EXCLUDES=(
  "--exclude=.git"
  "--exclude=.terraform"
  "--exclude=*/.terraform"
  "--exclude=*.tfstate"
  "--exclude=*.tfstate.*"
  "--exclude=*.tfvars"
  "--exclude=*.tfvars.json"
  "--exclude=*policy_engine_id.txt"
  "--exclude=*policy_engine_arn.txt"
  "--exclude=*/response.json"
  "--exclude=*/lambda.zip"
  "--exclude=*.log"
  "--exclude=*.tmp"
  "--exclude=__pycache__"
  "--exclude=*/__pycache__"
  "--exclude=.DS_Store"
  "--exclude=.idea"
  "--exclude=.vscode"
  "--exclude=$OUTPUT_BASENAME"
  "--exclude=$(basename "$OUTPUT_TAR")"
)

tar -czf "$OUTPUT_TAR" "${TAR_EXCLUDES[@]}" .

echo "Created share-safe archive: $OUTPUT_TAR"

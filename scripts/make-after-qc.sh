#!/usr/bin/env bash
#
# make-after-qc.sh
#
# Build data/after-qc/results/stage1_filtered.rds, the Seurat object that the
# low-quota version starts from. At 178 MB it is too large for a file in a
# GitHub repository, so this script rebuilds it from the 16 .h5 files in
# data/raw, by running data/after-qc/scripts/stage1_qc.R in the course
# container. The run takes about 11 minutes and needs up to 16 GB of memory.
#
# At the end, the script compares the quality control summary it made with
# the one in data/after-qc/results/. They should be the same.
#
# Usage: scripts/make-after-qc.sh [--image IMAGE] [--engine podman|docker]
#
# IMAGE defaults to agentic-sc, built from container/. The engine defaults
# to podman.

set -euo pipefail

image="agentic-sc"
engine="podman"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --image) image="$2"; shift 2 ;;
    --engine) engine="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

repo="$(cd "$(dirname "$0")/.." && pwd)"
out="$repo/data/after-qc/results/stage1_filtered.rds"
work="$repo/build/after-qc"
[[ -e "$out" ]] && { echo "$out exists. Remove it to rebuild." >&2; exit 1; }
[[ -e "$work" ]] && { echo "$work exists. Remove it first." >&2; exit 1; }

# The QC script reads samples.csv and the .h5 files from its working folder
# and writes to results/ there.
mkdir -p "$work/scripts"
cp "$repo"/data/raw/*.h5 "$repo/data/raw/samples.csv" "$work/"
cp "$repo/data/after-qc/scripts/stage1_qc.R" "$work/scripts/"

user_opt=(--userns=keep-id)
[[ "$engine" == docker ]] && user_opt=(--user "$(id -u):$(id -g)")

start=$(date +%s)
"$engine" run --rm "${user_opt[@]}" --memory 16g \
  -v "$work:/home/rstudio/project" -w /home/rstudio/project \
  "$image" Rscript scripts/stage1_qc.R
echo "The QC script took $(( ($(date +%s) - start) / 60 )) minutes." >&2

summary="results/stage1_qc_summary.csv"
if cmp -s "$work/$summary" "$repo/data/after-qc/$summary"; then
  echo "The QC summary matches data/after-qc/$summary." >&2
else
  echo "Warning: the QC summary differs from data/after-qc/$summary:" >&2
  diff "$repo/data/after-qc/$summary" "$work/$summary" >&2 || true
fi

mv "$work/results/stage1_filtered.rds" "$out"
echo "Wrote $out. You can delete $work." >&2

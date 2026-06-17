#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BENCH_DIR="$ROOT/Tool_Creation_Benchmark/simple_set"
CONFIG="$ROOT/replication_medium_config.json"
VENV="$ROOT/.venv"

if [[ ! -d "$VENV" ]]; then
  python3.11 -m venv "$VENV"
  "$VENV/bin/pip" install --upgrade pip setuptools wheel
  "$VENV/bin/pip" install -r "$ROOT/requirements.txt"
fi

if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi

if [[ -z "${OPENROUTER_API_KEY:-}" ]]; then
  echo "OPENROUTER_API_KEY is required for STELLA benchmark replication." >&2
  exit 2
fi

mkdir -p "$BENCH_DIR/outputs"
cd "$BENCH_DIR"

STELLA_DEV_DIR="$ROOT" "$VENV/bin/python" run_benchmark.py --config "$CONFIG"

"$VENV/bin/python" score_results.py \
  --run_id codex_medium_stella_10tasks_r1 \
  --result_csv outputs/codex_medium_result.csv \
  --ground_truth_csv mcq.csv \
  --out_dir outputs/codex_medium_scored

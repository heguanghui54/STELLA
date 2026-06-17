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

"$VENV/bin/python" - <<'PY' >/dev/null 2>&1 || "$VENV/bin/pip" install mcp biopython
import Bio
import mcp
PY

if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi

LOCAL_ENV_FILE="${STELLA_ENV_FILE:-$HOME/.config/ai_research_repro/.env}"
if [[ -z "${OPENROUTER_API_KEY:-}" && -z "${OPENAI_API_KEY:-}" && -z "${DEEPSEEK_API_KEY:-}" && -f "$LOCAL_ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$LOCAL_ENV_FILE"
  set +a
fi

if [[ -z "${OPENROUTER_API_KEY:-}" && -n "${OPENAI_API_KEY:-}" ]]; then
  export OPENROUTER_API_KEY="$OPENAI_API_KEY"
  export STELLA_API_BASE="${STELLA_API_BASE:-https://api.openai.com/v1}"
  export STELLA_MODEL_ID="${STELLA_MODEL_ID:-gpt-4o-mini}"
  export STELLA_USE_TEMPLATE="${STELLA_USE_TEMPLATE:-false}"
fi

if [[ -z "${OPENROUTER_API_KEY:-}" && -n "${DEEPSEEK_API_KEY:-}" ]]; then
  export OPENROUTER_API_KEY="$DEEPSEEK_API_KEY"
  export STELLA_API_BASE="${STELLA_API_BASE:-https://api.deepseek.com}"
  export STELLA_MODEL_ID="${STELLA_MODEL_ID:-deepseek-chat}"
  export STELLA_USE_TEMPLATE="${STELLA_USE_TEMPLATE:-false}"
fi

if [[ -z "${OPENROUTER_API_KEY:-}" ]]; then
  echo "OPENROUTER_API_KEY is required for official STELLA benchmark replication." >&2
  echo "Alternatively set OPENAI_API_KEY or DEEPSEEK_API_KEY to run an OpenAI-compatible fallback." >&2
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

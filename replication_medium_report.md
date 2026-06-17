# STELLA Medium Replication Report

Date: 2026-06-18

This is a medium replication slice of the STELLA Tool Creation Benchmark using `Tool_Creation_Benchmark/simple_set` tasks 1-10 with one repeat and sequential execution.

## Configuration

- Config: `replication_medium_config.json`
- Run ID: `codex_medium_stella_10tasks_r1`
- Model path: `STELLA`
- Tasks: `1,2,3,4,5,6,7,8,9,10`
- Repeats: `1`
- Max workers: `1`

The original release expects `OPENROUTER_API_KEY`. In this local run, no OpenRouter key was available, so the runner used the OpenAI-compatible DeepSeek fallback:

```bash
STELLA_API_BASE=https://api.deepseek.com
STELLA_MODEL_ID=deepseek-chat
STELLA_USE_TEMPLATE=false
```

## Reproduction Command

```bash
./run_medium_replication.sh 2>&1 | tee Tool_Creation_Benchmark/simple_set/outputs/codex_medium_run.log
```

## Results

| model | repeats | total MCQs | valid MCQs | strict acc | lenient acc | strict score | lenient score |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| STELLA | 1 | 23 | 20 | 0.8261 | 0.9500 | 82.61 | 95.00 |

The strict score counts invalid-format answers as incorrect. The only valid-answer miss was task `4_Q2`; task 8 produced three invalid-format answers.

## Artifacts

- Raw result CSV: `Tool_Creation_Benchmark/simple_set/outputs/codex_medium_result.csv`
- Scored answers: `Tool_Creation_Benchmark/simple_set/outputs/codex_medium_scored/score_answers_scored.csv`
- Score summary: `Tool_Creation_Benchmark/simple_set/outputs/codex_medium_scored/score_summary.csv`

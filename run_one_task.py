#!/usr/bin/env python3
"""CLI bridge used by the STELLA Tool Creation Benchmark.

The public benchmark runner expects a repository-level run_one_task.py that
prints a [RESULT] block. The current public checkout exposes initialize_stella()
instead, so this wrapper keeps the benchmark interface intact.
"""

import argparse
import os
import sys


def main() -> int:
    parser = argparse.ArgumentParser(description="Run one STELLA prompt.")
    parser.add_argument("prompt", help="Prompt to pass to the STELLA manager agent")
    parser.add_argument(
        "--no-template",
        action="store_true",
        help="Disable STELLA template retrieval for this run",
    )
    parser.add_argument(
        "--no-tool-creation",
        action="store_true",
        help="Disable the tool creation agent for this run",
    )
    args = parser.parse_args()

    try:
        import stella_core

        use_template = not args.no_template
        if os.getenv("STELLA_USE_TEMPLATE", "").lower() in {"0", "false", "no"}:
            use_template = False

        agent = stella_core.initialize_stella(
            use_template=use_template,
            enable_tool_creation=not args.no_tool_creation,
        )
        if not agent or stella_core.manager_agent is None:
            print("[ERROR]")
            print("STELLA initialization failed")
            return 1

        result = stella_core.manager_agent.run(args.prompt)
        print("[RESULT]")
        print("" if result is None else str(result))
        print("[DONE]")
        return 0
    except SystemExit:
        raise
    except Exception as exc:
        print("[ERROR]")
        print(f"{type(exc).__name__}: {exc}")
        return 1


if __name__ == "__main__":
    sys.exit(main())

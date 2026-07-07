#!/usr/bin/env bash
# Thin wrapper so agents and humans can call the lint the same way on
# any platform. All logic lives in prose_lint.py (portable python3).
exec python3 "$(cd "$(dirname "$0")" && pwd)/prose_lint.py" "$@"

#!/usr/bin/env bash
# Cross-model prose review. Critics only write notes to files, so a
# reviewer can be any model behind any API.
#
# Usage:
#   scripts/second-opinion.sh ollama manuscript/ch01.md
#   scripts/second-opinion.sh api    manuscript/ch01.md
#
# Config via env:
#   OLLAMA_MODEL           default qwen2.5:14b (any pulled model works)
#   OLLAMA_CTX             default 16384 (Ollama's default 4k truncates
#                          long prompts SILENTLY; keep this high)
#   SECOND_OPINION_URL     any OpenAI-compatible chat completions URL
#   SECOND_OPINION_KEY     bearer token for that API (keep out of git)
#   SECOND_OPINION_MODEL   model name at that API
set -euo pipefail
backend="${1:?usage: second-opinion.sh <ollama|api> <chapter.md>}"
f="${2:?usage: second-opinion.sh <ollama|api> <chapter.md>}"
command -v jq >/dev/null || { echo "needs jq (brew install jq / apt install jq)"; exit 1; }

repo="$(cd "$(dirname "$0")/.." && pwd)"
chapter=$(basename "$f" .md)
out="$repo/reviews/${chapter}-${backend}.md"

prompt="$(cat "$repo/scripts/critic-prompt.txt")

VOICE SAMPLE (the law):
$(cat "$repo/bible/voice.md")

CHAPTER TO REVIEW:
$(cat "$f")"

case "$backend" in
  ollama)
    model="${OLLAMA_MODEL:-qwen2.5:14b}"
    ctx="${OLLAMA_CTX:-16384}"
    resp=$(curl -s http://localhost:11434/api/chat \
      -d "$(jq -n --arg m "$model" --arg p "$prompt" --argjson c "$ctx" \
        '{model:$m, stream:false, options:{num_ctx:$c},
          messages:[{role:"user",content:$p}]}')")
    if echo "$resp" | jq -e '.error' >/dev/null 2>&1; then
      echo "OLLAMA ERROR: $(echo "$resp" | jq -r '.error')"; exit 1
    fi
    # Thinking-model fallback: some models put text in .message.thinking
    echo "$resp" | jq -r '.message.content // .message.thinking // empty' > "$out"
    ;;
  api)
    : "${SECOND_OPINION_URL:?export SECOND_OPINION_URL first}"
    : "${SECOND_OPINION_KEY:?export SECOND_OPINION_KEY first}"
    : "${SECOND_OPINION_MODEL:?export SECOND_OPINION_MODEL first}"
    resp=$(curl -s "$SECOND_OPINION_URL" \
      -H "Authorization: Bearer $SECOND_OPINION_KEY" \
      -H "Content-Type: application/json" \
      -d "$(jq -n --arg m "$SECOND_OPINION_MODEL" --arg p "$prompt" \
        '{model:$m, stream:false, messages:[{role:"user",content:$p}]}')")
    if echo "$resp" | jq -e '.error' >/dev/null 2>&1; then
      echo "API ERROR:"; echo "$resp" | jq .; exit 1
    fi
    echo "$resp" | jq -r '.choices[0].message.content // empty' > "$out"
    ;;
  *)
    echo "unknown backend: $backend (want ollama or api)"; exit 1
    ;;
esac

[ -s "$out" ] || { echo "empty review; raw response follows:"; echo "$resp" | jq .; exit 1; }
echo "review written: $out"

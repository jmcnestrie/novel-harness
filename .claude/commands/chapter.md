---
description: Draft a chapter and fire all reviewers. Usage - /chapter 07
---

Chapter number: $ARGUMENTS

Run the chapter pipeline:

1. Check bible/voice.md says LOCKED. If not, stop and tell the author.
2. Check briefs/ch$ARGUMENTS.md exists. If not, stop and ask for a
   brief.
3. Delegate to the drafter subagent: draft chapter $ARGUMENTS to
   manuscript/ch$ARGUMENTS.md per its own instructions.
4. Run: bash scripts/prose-lint.sh manuscript/ch$ARGUMENTS.md
5. Fire these subagents IN PARALLEL, each writing to reviews/:
   - prose-critic
   - continuity
   - theme-guardian
   - tell-hunter
6. Cross-model reviews: if Ollama is up (curl -s localhost:11434
   >/dev/null), run `bash scripts/second-opinion.sh ollama
   manuscript/ch$ARGUMENTS.md`. If SECOND_OPINION_URL is set, ask the
   author: "Run the external API review as well? It bills per call."
   Run it only on a yes given in this conversation, never assumed from
   a previous chapter.
7. When all reviewers have reported, give the author a synthesis of no
   more than ten lines: lint result, each reviewer's verdict, and the
   three notes that matter most across all reviews. Note any direct
   contradictions between reviewers; adjudicating those is the
   author's job, not yours. Do NOT apply any feedback. Do NOT revise.
   Wait for the author to select notes.

For revision: /chapter $ARGUMENTS revise, followed by the author's
selected notes pasted in. Pass ONLY those notes to the drafter. One
revision pass, re-run the lint script, stop.

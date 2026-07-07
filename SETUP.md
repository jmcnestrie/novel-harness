# SETUP

## Prerequisites

- Claude Code installed and authenticated.
- git.
- Optional but recommended: `jq` (for cross-model reviewers) and
  [Ollama](https://ollama.com) (for a free local reviewer from a
  different model family).

## First session (60 to 90 minutes)

Open the folder with `claude`, then:

**1. `/foundations`.** A structured interview. It asks what the book
believes (theme), what it steals and what gets it binned (influences,
including the failure modes of authors you love), and the shape of the
world. It writes drafts of `bible/theme.md`, `bible/influences.md` and
`bible/world.md` for you to edit. Edit them. Unedited foundations
produce generic books.

**2. `/voice-session`.** Generates one scene, five ways: typically
spare, wry-literary, first person, documentary, and close interior.
Read all five. Pick the closest, then edit it by hand, brutally. Paste
the result into `bible/voice.md` with LOCKED and a date at the top,
plus around ten rules extracted from your edits (sentence habits, what
gets withheld, how much interiority, what never appears). The harness
refuses to draft against an unlocked voice.

**3. A protagonist.** Fill in `bible/characters/protagonist.md`. Three
honest sentences beat three paragraphs of hedging.

**4. A brief.** Copy the guidance out of `briefs/ch00.md` and write
what the first chapter must do and must not do. The brief is the
steering wheel; it stays yours forever.

**5. `/chapter 00`.** Watch it go. Reviews land in `reviews/`. Read
the draft cold before you open a single review, form your own verdict,
then see whether the bench found the same bodies. Select the notes
that count, run `/chapter 00 revise` with them pasted in, and decide:
commit or revert.

## Dialogue

The default voice session produces narration. Before your first
dialogue-heavy chapter, run `/voice-session dialogue`: the same
conversation in three registers, from which you lock a dialogue
appendix into `bible/voice.md`. Skipping this step means the drafter
invents its own idea of how your characters speak, and you will not
like it.

## Cross-model reviewers (optional, recommended)

Critics only write notes to files, so a reviewer does not need to be a
Claude subagent at all. `scripts/second-opinion.sh` sends a chapter,
the critic brief and your locked voice to another model and writes the
notes alongside the rest:

```bash
# Local, free, different model family:
ollama pull qwen2.5:14b        # or any model; 7b for smaller machines
bash scripts/second-opinion.sh ollama manuscript/ch00.md

# Any OpenAI-compatible API (example shown for xAI):
export SECOND_OPINION_URL=https://api.x.ai/v1/chat/completions
export SECOND_OPINION_KEY=your-key   # keep out of git; use your shell rc
export SECOND_OPINION_MODEL=grok-4.3
bash scripts/second-opinion.sh api manuscript/ch00.md
```

Why bother: same-family models share blind spots. A reviewer from a
different lineage catches tics the in-family bench literally cannot
see in itself. In testing, the outside reviewers converged with the
in-family bench on the big failures and disagreed on taste calls,
which is exactly the disagreement an author wants to adjudicate.

## Model economics

Suggested split, set per agent in `.claude/agents/*.md` frontmatter:
the drafter and the prose critic inherit your session model (pay for
taste); continuity, theme and tell-hunting are pinned to a cheaper
model (checklist jobs). Adjust to your budget.

## Hygiene

- Fresh session per chapter. Long-running conversations are where
  voice drift and quality decay live.
- Commit accepted chapters; revert failures. Never argue with a bad
  revision, roll it back.
- `.gitignore` already covers `.env` and editor litter. Keep API keys
  in your shell profile, never in the repo.

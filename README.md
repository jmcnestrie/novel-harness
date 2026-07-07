# novel-harness

A Claude Code harness for writing fiction. Not a novel generator: a
delivery pipeline for prose, with the author as the taste function.

The idea in one paragraph: Claude Code was built to orchestrate agents
over a codebase, but nothing about the machinery cares that the files
are code. Point it at a manuscript instead. A drafting agent writes
chapters against a locked voice sample. A bench of reviewers, each with
a narrow brief and a blinkered context, tears the draft apart in
parallel: one for prose quality, one for continuity, one for theme
drift, one hunting the tells that make AI prose smell like AI prose,
plus a deterministic lint script and optional reviewers from entirely
different model families (a local model via Ollama, or any API). The
critics write notes; they never edit. The human reads the notes, bins
the wrong ones, and the drafter revises against the human's selection
only. Git holds the history. Taste stays with the author.

## The two iron rules

1. **Critics never edit.** Reviewers produce notes in `reviews/`. The
   author selects which notes count. Agents applying each other's
   feedback produces consensus mush.
2. **Agents propose, the author promotes.** Nothing becomes canon
   (bible content, accepted chapters, structure) without explicit
   author say-so.

## Layout

```
bible/            Source of truth. Agents read it, the author owns it.
  voice.md        THE law. Locked prose sample + extracted rules.
  theme.md        What the book believes.
  influences.md   What the book steals, and what gets it binned.
  world.md        Setting, rules, backstory.
  characters/     One file per recurring character.
  timeline.md     In-story chronology, updated only on acceptance.
  parked.md       Good ideas with nowhere to live yet.
briefs/           One brief per chapter, written by the author.
manuscript/       The book.
reviews/          Reviewer output, one file per reviewer per chapter.
voice-session/    Where voice candidates live before one becomes law.
scripts/          Deterministic checks and cross-model reviewers.
.claude/
  agents/         Subagent definitions (drafter + four reviewers).
  commands/       /foundations, /voice-session, /chapter.
```

## Quick start

1. Install [Claude Code](https://docs.claude.com/en/docs/claude-code)
   and open this folder: `claude`
2. `/foundations`: an interview that fills in theme, influences and
   world with you. Budget an hour and answer honestly; everything
   downstream inherits it.
3. `/voice-session`: generates the same opening scene in five distinct
   voices. Pick one, edit it BY HAND until it sounds like your book,
   paste it into `bible/voice.md` and mark it LOCKED. Your edits are
   the point: they are how the pipeline learns your taste instead of
   the model's.
4. Write `briefs/ch00.md` (a template with guidance is provided).
5. `/chapter 00`: drafts, lints, fires all reviewers in parallel,
   then stops and waits for you to select notes.
6. `/chapter 00 revise` with your selected notes pasted in. One pass.
   Accept and commit, or revert and rewrite the brief.

See SETUP.md for the longer version, including local and cross-model
reviewers.

## What this is not

It will happily produce a competent, dead novel if you let it run
unsupervised. The mechanical gates (lint, continuity, tic budgets) can
loop automatically; quality cannot, because a model judging "literary
quality" converges on prose that pleases models. Loop to floors, not
ceilings. The floors are automated. The ceiling is you.

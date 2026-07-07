#!/usr/bin/env python3
"""Deterministic AI-tell checks. Portable (no GNU grep dependency).
Usage: python3 scripts/prose_lint.py <file.md>
Exit 1 on any FAIL; warnings do not fail the build."""
import re, sys, statistics, pathlib

def main():
    if len(sys.argv) < 2:
        print("usage: prose_lint.py <file>"); return 2
    path = pathlib.Path(sys.argv[1])
    text = path.read_text(encoding="utf-8")
    fail = 0
    print(f"=== prose-lint: {path} ===")

    # 1. Em/en dashes
    dashes = [(i + 1, l) for i, l in enumerate(text.splitlines())
              if ("\u2014" in l or "\u2013" in l)]
    if dashes:
        for n, l in dashes[:10]:
            print(f"{n}:{l.strip()}")
        print(">> FAIL: em/en dashes found"); fail = 1
    else:
        print("ok: no em-dashes")

    # 2. Blacklist
    bl_path = path.parent / "blacklist.txt"
    if not bl_path.exists():
        bl_path = pathlib.Path(__file__).parent / "blacklist.txt"
    hits = 0
    for pat in bl_path.read_text().splitlines():
        pat = pat.strip()
        if not pat or pat.startswith("#"):
            continue
        for i, l in enumerate(text.splitlines()):
            if re.search(pat, l, re.I):
                print(f"{i+1}:{l.strip()}")
                print(f">> FAIL: banned phrase: {pat}")
                fail = 1; hits += 1
    if not hits:
        print("ok: blacklist clean")

    # 3. Adverb density (-ly per 1000 words)
    words = re.findall(r"\b\w+\b", text)
    common = {"only","early","family","likely","reply","supply","italy",
              "assembly","belly","jelly","ally","rally","holy","ugly",
              "fly","apply","july"}
    ly = [w for w in words if w.lower().endswith("ly")
          and w.lower() not in common]
    if words:
        density = len(ly) * 1000 // len(words)
        print(f"adverb density: {density} per 1000 words "
              f"({len(ly)} in {len(words)})")
        if density > 18:
            print(">> WARN: adverb density high")

    # 4. Sentence-length variance (metronome detector)
    sents = [s for s in re.split(r"(?<=[.!?])\s+", text)
             if len(s.split()) > 1]
    if len(sents) > 10:
        lens = [len(s.split()) for s in sents]
        mean, sd = statistics.mean(lens), statistics.stdev(lens)
        print(f"sentences: {len(sents)}, mean {mean:.1f} words, "
              f"stdev {sd:.1f}")
        if sd < 6:
            print(">> WARN: low sentence-length variance (metronome prose)")

    print(f"=== done (fail={fail}) ===")
    return fail

if __name__ == "__main__":
    try:
        sys.exit(main())
    except BrokenPipeError:
        sys.exit(0)

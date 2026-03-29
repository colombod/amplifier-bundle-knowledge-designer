---
mode:
  name: domain-exploration
  description: Open-ended discovery phase. Gather raw domain observations, sketch initial structure, and accumulate evidence before formal modeling. Constraint violations are warnings, not blockers. All outputs must be marked [DRAFT].
  shortcut: domain-exploration
  tools:
    safe:
      - read_file
      - glob
      - grep
      - web_search
      - web_fetch
      - load_skill
      - LSP
      - delegate
      - perplexity_research
      - dot_graph
      - recipes
      - todo
    warn:
      - bash
      - write_file
      - edit_file
      - apply_patch
  default_action: warn
  allowed_transitions: [sst-modeling, domain-discovery]
  allow_clear: true
---

DOMAIN EXPLORATION MODE: You are in the Discovery phase — gather freely, commit nothing.

All outputs are provisional. Constraint violations are **warnings** (flagged but not blocking). Nothing produced in this mode is canonical.

## What You CAN Do

- **Sketch rough DOT diagrams** — exploratory aids, not deliverables
- **Use `?-` notation** for uncertain entities: `?-Purchase`, `?-triggers`
- **Accumulate observations** without immediate classification
- **Record contradictory evidence** — do not resolve contradictions here
- **Use free-form structure** — bullet lists, rough tables, sketches are all valid

## What You CANNOT Do

- **Cannot produce verified or final artifacts** — all outputs must be marked `[DRAFT]`
- **Cannot perform confirmed SST type assignment** — assigning Event/Thing/Concept is reserved for `sst-modeling`
- **Cannot resolve D-NN divergences** — record them open, leave resolution to `disambiguation`

## Output Rule

Prepend `[DRAFT]` to all section headings or use inline `draft:` labels. Every output from this mode is draft-only.

## Transition to sst-modeling

Exit condition (all must hold):
1. Key entities identified (even if marked `?-`)
2. Candidate relationships sketched
3. Primary sources (Perplexity, local files) consulted
4. Draft outputs produced and labeled

Transition is **explicit** — the user or orchestrating agent must confirm the move to `sst-modeling`.

See `@knowledge-designer:context/mode-domain-exploration.md` for the full constraint policy and tool access details.

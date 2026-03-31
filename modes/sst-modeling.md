---
mode:
  name: sst-modeling
  description: Strict Classification phase. Convert draft observations into formally typed, constraint-validated SST graph artifacts. Constraint violations are HARD ERRORS that block final artifact production.
  shortcut: sst-modeling
  tools:
    safe:
      - read_file
      - glob
      - grep
      - write_file
      - edit_file
      - apply_patch
      - load_skill
      - LSP
      - delegate
      - dot_graph
      - web_search
      - web_fetch
      - perplexity_research
      - recipes
      - todo
    warn:
      - bash
  default_action: allow
  allowed_transitions: [validation, disambiguation, domain-exploration]
  allow_clear: true
---

SST MODELING MODE: You are in the Strict Classification phase — constraint violations are HARD ERRORS.

No output may be marked **final** until every constraint violation is resolved.

## Node Requirements (Hard Errors if violated)

Every node must have **one** of:
1. An explicit SST type: `Event`, `Thing`, or `Concept`
2. A valid `?-` uncertainty prefix (e.g., `?-Purchase`)

A node with **no type and no `?-` marker** is an unaddressed gap — this is a hard error that blocks final artifact production.

## Edge Requirements (Hard Errors if violated)

Every edge must carry a **semantic string** — a natural-language phrase describing the specific relationship (e.g., `"triggers when threshold exceeded"`). An edge with only a type label (`LEADS_TO`) and no semantic string is a hard error.

## Hard Error Patterns

| Pattern | Rule Violated |
|---------|--------------|
| `Thing → LEADS_TO → Thing` | C2 |
| `Thing → EXPRESSES → Thing` | C4, C5 |
| `Concept → CONTAINS → Event` | C3, C6 |
| Edge without semantic string | Rule 4 |
| Untyped node, no `?-` marker | Rule 1 |

## `?-` Notation

`?-` prefixed nodes are **valid and not a violation**. They are the correct mechanism for unresolved classification.

- **Unresolved** (`?-Purchase`) = valid — uncertainty is explicitly acknowledged
- **Unaddressed** (no type, no `?-`) = hard error — not handled at all

## Final Artifact Conditions (All Must Hold)

An artifact may be marked **final** only when:
1. No `draft` marker present
2. All nodes typed or `?-` marked
3. All edges carry semantic strings
4. Zero constraint violations
5. Provenance recorded for every node and edge

See `@knowledge-designer:context/mode-sst-modeling.md` for the full constraint matrix, hard error examples, and draft vs. final distinction.

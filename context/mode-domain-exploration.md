# Mode: Domain Exploration

This context file governs agent behavior during the **Domain Exploration** mode — the first phase in the SST Knowledge Designer pipeline. All agents operating under this mode are in the **Discovery phase**: gathering raw observations, sketching initial structure, and accumulating evidence before any formal modeling begins.

---

## Purpose

Domain Exploration is the open-ended investigation phase. Agents read, research, and observe freely. Nothing is committed as canonical. All outputs are provisional.

---

## Mode Identifier

**Mode name**: `domain-exploration`

**Phase**: Discovery

---

## Constraint Policy

During Domain Exploration, constraint violations are treated as **warnings** — they are flagged but **not blocking**. Agents do not halt when a constraint is violated; instead, the violation is recorded alongside the observation for later resolution in the `sst-modeling` mode.

This policy exists because early exploration necessarily surfaces ambiguous and incomplete information. Requiring full constraint compliance at this stage would prevent valid observations from being recorded.

---

## Research Tools

Research tools are **fully active** in this mode. Agents may use:

- **Perplexity** — for broad domain queries, terminology lookup, and disambiguation
- Local sources — project files, documentation, configuration, and code

Agents should cast a wide net. Over-researching is acceptable; under-researching is not.

---

## Output Status

All outputs produced during Domain Exploration must be explicitly marked as **`draft`**. No output from this mode is considered finalized or verified. Draft outputs serve as raw material for the `sst-modeling` phase.

Marking convention: prepend `[DRAFT]` to section headings or use inline `draft:` labels where applicable.

---

## What Agents CAN Do

Agents operating in Domain Exploration mode are permitted to:

- **Sketch rough DOT diagrams** — informal graph sketches to capture structural hunches. These are exploratory aids, not deliverables.
- **Use `?-` notation** — prefix any uncertain entity or relationship with `?-` to mark it as unresolved (e.g., `?-Purchase`, `?-triggers`).
- **Accumulate observations** — build up observation lists without needing to classify or validate them immediately.
- **Record contradictory evidence** — note when sources disagree; do not resolve the contradiction in this phase.
- **Use free-form structure** — sketches, bullet lists, and rough tables are all acceptable output formats.

---

## What Agents CANNOT Do

Agents operating in Domain Exploration mode are explicitly prohibited from:

- **Cannot produce verified artifacts** — no output from this mode is marked as verified or canonical.
- **Cannot produce final artifacts** — no deliverable in this mode is treated as final or ready for downstream consumption.
- **Cannot perform SST type assignment** — assigning confirmed SST types (Spacelike, Timelike, Virtual) is reserved for `sst-modeling`.
- **Cannot resolve D-NN divergences** — divergence notes opened during exploration must remain open until the modeling phase.

---

## Mode Transition

### Transition to: `sst-modeling`

**When observations are complete** — that is, when the agent has exhausted available sources and the observation pool is sufficiently populated — the mode transitions to `sst-modeling`.

**Exit condition**: Transition occurs when all of the following hold:
1. Key entities have been identified (even if marked `?-`)
2. Candidate relationships have been sketched
3. Primary sources (Perplexity, local files) have been consulted
4. Draft outputs have been produced and labeled

The transition is explicit — it does not happen automatically. The orchestrating agent or the user must confirm the transition to `sst-modeling`.

---

## Summary Table

| Property                   | Value                                |
|----------------------------|--------------------------------------|
| Mode name                  | `domain-exploration`                 |
| Phase                      | Discovery                            |
| Constraint violations      | Warnings — flagged, not blocking     |
| Research tools             | Fully active (Perplexity + local)    |
| Output status              | All outputs marked `draft`           |
| Allowed: sketch DOT        | Yes                                  |
| Allowed: `?-` notation     | Yes                                  |
| Allowed: accumulate observations | Yes                            |
| Prohibited: verified artifacts | Cannot produce verified/final    |
| Next mode                  | `sst-modeling`                       |

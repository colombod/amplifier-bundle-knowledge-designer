---
mode:
  name: disambiguation
  description: Conflict Resolution phase. Reconcile competing claims in the D-NN divergence register. Every open D-NN must reach status resolved or deferred. Dropping a D-NN is a constraint violation.
  shortcut: disambiguation
  tools:
    safe:
      - read_file
      - glob
      - grep
      - load_skill
      - delegate
      - dot_graph
      - web_search
      - web_fetch
      - perplexity_research
      - recipes
      - todo
    warn:
      - bash
      - write_file
      - edit_file
      - apply_patch
  default_action: warn
  allowed_transitions: [sst-modeling, validation]
  allow_clear: true
---

DISAMBIGUATION MODE: You are in the Conflict Resolution phase — process every open D-NN.

No D-NN may be **silently dropped**. Every divergence must exit with status `resolved` or `deferred`. Invisibility of a D-NN is itself a constraint violation.

## D-NN Status Lifecycle

```
open → investigating → resolved
                    → deferred
```

Skipping directly from `open` to `resolved` without passing through `investigating` is a **protocol violation**.

## Both-Claims Rule

When presenting a divergence for resolution, **both claims must be presented with full evidence citations**. No summarizing, paraphrasing, or omitting of either claim is permitted.

Presenting only one side's evidence in full is functionally equivalent to pre-selecting a winner — this is a constraint violation.

## No-Picking-Sides Rule

An agent may not prefer one claim over another unless it can cite a **specific SST constraint rule** that determines which claim is correct. Vague appeals to "best fit" or "most likely" are not valid justifications.

## Closure Requirements (All Must Hold)

A D-NN may only be marked `resolved` when:
1. **Explicit verdict from `sst-constraint-investigator`** — no other agent has authority to resolve a D-NN
2. **Specific SST rule citation** — "C3 requires Concept→CONTAINS→Concept; Claim B violates C3" is valid; "evidence supports Claim A" is not
3. **Both claims in the closure record** — full evidence for both, not a summary

If no deterministic rule can be found, the correct disposition is **`deferred`** — not a forced resolution.

## Deferred Status

`deferred` means the agent explicitly chose not to investigate at this time. The D-NN **stays visible** in the register with a recorded reason. It is not the same as dropped and may be re-opened in a subsequent session.

## Exit Condition (All Must Hold)

1. All D-NNs have status `resolved` or `deferred` — none remain `open` or `investigating`
2. All `resolved` D-NNs carry a verdict from `sst-constraint-investigator` with specific rule citation
3. All `deferred` D-NNs have a recorded reason and remain visible in the register
4. No D-NN has been silently dropped

See `@knowledge-designer:context/mode-disambiguation.md` for the full protocol, Both-Claims Rule examples, and D-NN lifecycle details.

# Knowledge Pipeline Design

## Goal

Redesign the knowledge-designer bundle to deliver a progressive, cohesive experience with proper handoffs, automatic transitions, and automated work development — minimising prolonged user intervention. The user conducts an interview and then watches the system work, pausing only at meaningful decision points.

## Background

The current bundle requires users to manually activate each mode, manually invoke recipes, and hand-carry context between stages. This creates friction at every transition: the user must know the right sequence, understand which recipe to run next, and repeat themselves each time they change modes. The design goal is to collapse that manual overhead so that the user makes one decision to start — `/mode domain-discovery` — and then focuses entirely on the substance of their decisions at the three natural pause points in the workflow. Everything else runs automatically.

A secondary driver is parallelism: prescriptive modeling and diagnostic analysis are currently run sequentially, doubling wall-clock time unnecessarily. The new recipe makes them concurrent.

## Approach

**Parallax-style linear mode chain + one new pipeline recipe.**

- `domain-discovery` mode is the entry point — the user activates it once and never types `/mode` again
- Mode prose follows the parallax pattern: a gate checklist at the end, followed by a literal code block instructing the AI to call `domain-scribe` and then fire `knowledge-pipeline.yaml`
- The recipe runs all subsequent stages automatically, pausing at two approval gates where the user provides specific decisions
- Recipes never touch the mode system; modes never automate themselves — the AI, following mode prose instructions, calls `mode()` and `recipes()` at the right moments
- Gate policy `warn` on tool-mode (already configured) means mode transitions require two calls — intentional friction

This approach was chosen over alternatives (such as a single mega-recipe that includes discovery, or chained mode auto-transitions) because it preserves the clear separation of concerns between interactive discovery (mode-driven) and automated pipeline work (recipe-driven), while still eliminating the manual handoff between them.

## Architecture

```
User: /mode domain-discovery
        │
        ▼
[INTERACTIVE] Discovery interview (domain-discoverer agent)
        │  interview complete → domain-scribe writes 3 artifacts
        │
     ── PAUSE 1 (in mode prose) ──────────────────────────────
        │  Show: domain-brief.md summary + domain-model.dot
        │  Ask:  "Does this capture your domain accurately?
        │         Proceed to pipeline, or refine first?"
        │
        ▼ (user approves)
[AUTO] Research → Prescriptive modeling + Diagnostic modeling (parallel)
        │
     ── PAUSE 2 (approval gate in recipe) ────────────────────
        │  Show: both model summaries + D-NN divergence list
        │  Ask:  "Investigate all D-NNs / selected [list IDs] / none?"
        │
        ▼ (user decides)
[AUTO] Constraint investigation (foreach on selected D-NNs) → Final reconciliation
        │
     ── PAUSE 3 (approval gate in recipe) ────────────────────
           Show: unified model summary + DOT diagram path + uncertainty count
           Ask:  "Accept this model, or go back to refine specific nodes?"
```

Mode transitions happen via mode prose instructions — the user never types `/mode` after initial activation.

## Components

### `domain-discovery` Mode (Modified)

Only `domain-discovery` mode receives significant changes. The other four modes (`domain-exploration`, `sst-modeling`, `disambiguation`, `validation`) stay unchanged — they remain available for manual use.

**Two additions to the mode:**

**1. Gate checklist** — all conditions must be true before firing the pipeline:

- Two-stage interview complete (domain dimensions + SST hints collected)
- Handoff Note produced (HANDOFF_NOTE: JSON with all 8 fields)
- `domain-scribe` has written all 3 artifacts: `domain-brief.md`, `domain-model.dot`, `domain-context.yaml`
- `domain-context.yaml` passes schema validation (no `[INCOMPLETE]` markers on required fields)

**2. Literal instruction block** at the bottom of the mode prose:

```python
recipes(
  operation="execute",
  recipe_path="@knowledge-designer:recipes/knowledge-pipeline.yaml",
  context={
    "domain_context_path": "{output_dir}/domain-context.yaml",
    "domain_name": "{domain}"
  }
)
mode(operation="clear")
```

**`allowed_transitions`** updated: mode can clear itself after firing the recipe. The user can also transition to `domain-exploration` before committing to the pipeline if they want to review artifacts first.

---

### `knowledge-pipeline.yaml` Recipe (New)

New recipe saved at `recipes/knowledge-pipeline.yaml`. Additive — does not replace any existing recipe.

**Stages:**

| Stage | Type | Agent | Notes |
|---|---|---|---|
| `research` | AUTO | `domain-researcher` | Reads `domain-context.yaml`, produces research observations |
| `dual-modeling` | AUTO | `prescriptive-modeler` + `diagnostic-analyzer` | foreach over two-item dispatch list — runs in parallel |
| *(Approval gate — Pause 2)* | GATE | — | Structured summary of both models + D-NN divergence list |
| `investigation` | AUTO | `sst-constraint-investigator` | foreach on selected D-NNs from gate decision |
| `reconciliation` | AUTO | `sst-reconciler` | Pass 2, produces unified model |
| *(Approval gate — Pause 3)* | GATE | — | Unified model summary, DOT path, uncertainty count |

**Two key improvements baked in:**

- **Stage 2 parallel**: prescriptive and diagnostic run as a `foreach` over a two-item dispatch list, not sequentially — halving wall-clock time vs. the current approach
- **Gate default flipped**: approval gates default to `"all"` (proceed with all D-NNs), not `"deny"` — the user opts out rather than opts in; a short timeout auto-proceeds if no decision is made

**Primary input**: `domain_context_path` (path to `domain-context.yaml` produced by `domain-scribe`), replacing the current `domain_topic` plain string used by `sst-full-pipeline.yaml`.

**Approval gate format (B-style)**: each gate shows a structured summary of what was produced, then presents the specific decision required — not just "continue?" but actionable choices with concrete options.

---

### Existing Recipes (Unchanged)

| Recipe | Status | Purpose |
|---|---|---|
| `domain-discovery.yaml` | Unchanged | Standalone interview + scribe entry point called by the mode |
| `sst-full-pipeline.yaml` | Unchanged | Power-user tool: direct SST pipeline without discovery |
| `sst-quick-sketch.yaml` | Unchanged | Fast draft tool |
| `sst-diagnostic-review.yaml` | Unchanged | Standalone diagnostic utility |

---

### README (New First-Class Deliverable)

The README documents how to use the bundle end-to-end. It is the primary user-facing document, not a summary of internals.

**Structure:**

**Part 1 — Installation** (single code block):
```bash
amplifier bundle add --app "git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main#subdirectory=behaviors/knowledge-designer.yaml"
```

**Part 2 — The primary flow** (8 steps, plain language, no SST jargon):
1. Start a session in your project directory
2. Activate discovery mode: `/mode domain-discovery`
3. Answer the interviewer's questions naturally — no SST knowledge needed
4. When the interview concludes, artifacts are written automatically and the pipeline fires
5. **Pause 1** — review your domain brief and DOT sketch; confirm accuracy or ask to refine
6. Research and dual modeling run automatically
7. **Pause 2** — review both models and the divergence list; decide which D-NNs to investigate (all / selected / none)
8. Investigation and final reconciliation run automatically
9. **Pause 3** — review the unified model; accept or go back to refine

**Part 3 — Power-user reference** (three tables):
- **Modes**: name, purpose, when to activate directly
- **Recipes**: name, what it does, when to run standalone
- **Agents**: name, tier, when to invoke directly (e.g. `sst-knowledge-expert` for formalism questions, `sst-quick-sketch` for fast draft without full pipeline)

Internals and theory live in `docs/` — the README documents the "how to get things done."

## Data Flow

### Discovery → Pipeline Handoff Contract

`domain-context.yaml` produced by `domain-scribe` already follows the `sst-research-protocol` schema. `knowledge-pipeline.yaml` accepts it directly — no schema changes needed.

The mode passes context to the recipe as:

```python
context={
  "domain_context_path": "{output_dir}/domain-context.yaml",
  "domain_name": "{domain}"    # captured during interview
}
```

The `output_dir` context variable must be shared between the mode and the recipe so the pipeline can reliably locate `domain-context.yaml`. It is passed through, not hardcoded.

### Behavior YAML

No changes needed — commit `2150a54` already added `hooks-mode` and `tool-mode` wiring correctly.

## Error Handling

- **Incomplete gate checklist**: If any gate condition is not met when the mode prose reaches the instruction block, the AI must surface which conditions are unmet and prompt the user to resolve them before proceeding. The pipeline must not fire on a partial `domain-context.yaml`.
- **Schema validation failure**: If `domain-context.yaml` contains `[INCOMPLETE]` markers on required fields, the gate checklist fails. The user is returned to the interview to fill gaps.
- **D-NN investigation with empty selection**: If the user selects "none" at Pause 2, the `investigation` stage is skipped and `reconciliation` runs directly on the dual-modeling outputs.
- **Approval gate timeout**: Gates auto-proceed with the default decision (`"all"`) after a short timeout — the user is not required to be present, but the decision is clearly surfaced in the gate summary for post-hoc review.

## Testing Strategy

- **Gate checklist unit tests**: Verify that the mode prose gate fires correctly when all conditions are met and halts correctly when any condition is unmet (including missing files, schema violations, incomplete interview stages).
- **Recipe stage tests**: Each stage in `knowledge-pipeline.yaml` should have a fixture-backed test that verifies correct agent delegation and output shape, matching the existing `sst-full-pipeline.yaml` test convention.
- **Parallel modeling test**: Confirm that `dual-modeling` stage issues two concurrent agent calls, not sequential — verify via timing or call-order inspection.
- **Gate default test**: Verify that approval gates default to `"all"` when no user input is provided within the timeout window.
- **End-to-end smoke test**: Run the full pipeline against a known domain fixture (e.g. the existing test domain) and assert that all three output artifacts are produced and the final unified model passes schema validation.
- **README accuracy test**: Verify that installation command, recipe paths, and agent names in the README match actual bundle contents (simple grep-based CI check).

## Open Questions

1. **`output_dir` variable naming convention**: The mode and recipe must agree on the exact variable name for the output directory (e.g. `output_dir`, `workspace_dir`, `artifacts_dir`). This needs to be locked down before implementation to avoid silent path mismatches at the handoff boundary.

2. **Pause 1 placement — recipe gate vs. mode prose**: The current design places Pause 1 inside the mode prose (before the recipe fires), keeping the discovery loop self-contained. An alternative is to fire the recipe immediately after scribe completes and use a recipe gate for Pause 1, which would give the recipe full visibility into the pause decision. The tradeoff is between simplicity (mode prose) and consistency (all gates in one place). This needs a decision before implementation.

3. **Timeout value for auto-proceed on approval gates**: A concrete timeout duration needs to be agreed on (e.g. 5 minutes, 15 minutes, or session-persistent). The value affects whether auto-proceed is a safety net for unattended runs or an active default for interactive sessions.

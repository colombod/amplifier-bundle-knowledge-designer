# knowledge-designer

Domain modeling and knowledge system design using Semantic Spacetime (SST) γ(3,4) — a formal framework for building validated, divergence-tracked knowledge graphs.

---

## Installation

```bash
amplifier bundle add --app "git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main#subdirectory=behaviors/knowledge-designer.yaml"
```

---

## How to Use

The standard path is guided discovery → automated pipeline → three human review pauses.

**Step 1 — Activate discovery mode**

```
/mode domain-discovery
```

**Step 2 — Answer the interviewer's questions**

The `domain-discoverer` agent conducts a two-stage interview: domain-neutral narration first (intent, scope, focal points, principles), then SST-orientation (type hints, relationship hints). Just answer naturally.

**Step 3 — Three discovery artifacts are written**

When the interview is complete, the agent writes:
- `discovery/domain-brief.md` — human-readable domain brief
- `discovery/domain-model.dot` — SST sketch diagram
- `discovery/domain-context.yaml` — pipeline handoff context

**Step 4 — Pipeline fires automatically**

The `knowledge-pipeline` recipe launches once the discovery artifacts exist. Research, dual modeling, and reconciliation are orchestrated without further input needed.

---

### ⏸ Pause 1 — Review the domain brief

The pipeline pauses after domain research and asks you to review `discovery/domain-brief.md`. Confirm the scope and focal points are correct before the SST modeling begins. Reply **continue** to proceed.

---

**Step 6 — Research + dual modeling run automatically (20–40 min)**

The pipeline runs:
1. `domain-researcher` gathers domain observations
2. `sst-prescriptive-modeler` builds a forward-classified SST graph
3. `sst-diagnostic-analyzer` independently audits the structure
4. `sst-reconciler` (Pass 1) produces a convergence DOT + D-NN divergence register

---

### ⏸ Pause 2 — D-NN investigation decision

The pipeline pauses and presents the divergence register. Choose how to proceed:
- **all** — investigate every D-NN item
- **specific IDs** (e.g., `D-01 D-03`) — investigate only those
- **none** — skip investigation and reconcile with remaining divergences deferred

---

**Step 8 — Investigation + reconciliation run automatically (10–30 min)**

For each selected D-NN, `sst-constraint-investigator` produces a rule-cited verdict. Then `sst-reconciler` (Pass 2) merges verdicts into the final unified SST graph.

---

### ⏸ Pause 3 — Accept or refine the final model

The pipeline presents the final unified DOT diagram and summary. Options:
- **accept** — the model is finalized
- **refine** — describe what to reconsider; the pipeline loops back to the appropriate stage

---

## Power-User Reference

### Modes

| Mode | Purpose | When to activate directly |
|------|---------|--------------------------|
| `domain-discovery` | Guided two-stage interview → discovery artifacts → pipeline trigger | Starting any new domain model from scratch |
| `domain-exploration` | Unconstrained SST exploration; violations are warnings, output marked `draft` | Sketching or iterating on a domain you know well |
| `sst-modeling` | Strict classification; violations are hard errors; all nodes/edges must be typed | Finalizing a model for production use |
| `disambiguation` | D-NN conflict resolution; both claims preserved until resolved | Investigating a specific divergence outside a pipeline run |
| `validation` | Read-only audit; findings report; passing model marked `verified` | Auditing an existing SST graph for compliance |

---

### Recipes

| Recipe | What it does | When to run standalone |
|--------|-------------|------------------------|
| `knowledge-pipeline` | Full end-to-end pipeline: discovery → research → dual modeling → reconciliation → 3 pauses | Starting the complete workflow from discovery output |
| `domain-discovery` | Runs only the guided interview and writes the three discovery artifacts | Re-running discovery without triggering the full pipeline |
| `sst-full-pipeline` | Research + dual modeling + D-NN investigation + reconciliation (no discovery step) | When you already have domain-context.yaml and want full Parallax quality |
| `sst-quick-sketch` | Prescriptive-only draft, no diagnostic pass | Fast sketching for well-understood domains |
| `sst-diagnostic-review` | Diagnostic-only audit of an existing SST graph | Checking an existing model for misclassifications and violations |

---

### Agents

| Agent | Tier / Role | When to invoke directly |
|-------|------------|------------------------|
| `knowledge-designer:domain-discoverer` | Discovery — interview + artifacts | Re-running the discovery interview for a domain |
| `knowledge-designer:domain-scribe` | Discovery — artifact writer | Converting a Handoff Note into the three discovery artifacts |
| `knowledge-designer:domain-researcher` | Tier 1 — Input | Gathering raw domain observations before modeling |
| `knowledge-designer:sst-prescriptive-modeler` | Tier 2 — Parallel | Forward classification of domain entities into typed SST graph |
| `knowledge-designer:sst-diagnostic-analyzer` | Tier 2 — Parallel | Independent SST audit; surfaces misclassifications and violations |
| `knowledge-designer:sst-reconciler` | Tier 3 — Reconcile | Merging prescriptive + diagnostic models; managing D-NN register |
| `knowledge-designer:sst-constraint-investigator` | Tier 3 — Resolve | Investigating one D-NN item per invocation with rule citations |
| `knowledge-designer:sst-knowledge-expert` | Tier 4 — Oracle | Full γ(3,4) spec, constraint matrix, edge vocabulary; context sink |
| `knowledge-designer:knowledge-extractor` | Generic — Extraction | Extracting structured knowledge from documents or source material |
| `knowledge-designer:knowledge-architect` | Generic — Structure | Designing taxonomies, schemas, and knowledge system structures |
| `knowledge-designer:knowledge-designer-expert` | Generic — Consultant | Methodology questions, design philosophy, knowledge engineering patterns |

---

For internals, theory, and protocol documentation, see `docs/`.

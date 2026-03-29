# Grounding Verification and DOT Representation Design

## Goal

Add a grounding verification system to the knowledge-designer pipeline that ensures all knowledge elements are traceable to evidence, detects and remediates hallucination and deviation, and establishes DOT graphs as the universal representation layer for the entire knowledge system — enabling both static and dynamic reasoning, model fitness testing, and traceable transformation chains across pipeline runs.

---

## Component Summary

| Component | Type | Purpose |
|---|---|---|
| `grounding-verifier` agent | Pipeline agent | Audits every element's evidence tier; runs feedback loop with producing agent; quarantines failures |
| `quarantine-register.yaml` | Persistent file | Records all quarantined elements with provenance, status, and attempt history |
| `grounding-refinement.yaml` | Standalone recipe | Targeted remediation of quarantined elements; composable, operates independently of main pipeline |
| `grounding` block | Schema addition | Provenance fields added to every node and edge in the model — closes the doctrine-schema mismatch |
| Evidence tier system | Validation rule set | Three tiers (`direct_evidence`, `supported_inference`, `logical_implication`) with propagation firewall |
| DOT stage artifacts | Pipeline output | One DOT file per stage; consistent legend; diff-able across runs |
| Model fitness report | Gate output | Structural, reasoning, and inference quality tests run at Pause 3 before model acceptance |

---

## Background

The knowledge-designer pipeline generates knowledge structures that guide other processes. Two problems drive this design:

**1. Structural grounding gap.** The doctrine (`sst-design-principles.md` Rule 3) mandates provenance as mandatory, but the `sst-prescriptive-modeler` output schema has zero provenance fields — a doctrine-schema mismatch. The pipeline's final unified model also carries no evidence. The intention exists; the enforcement does not.

**2. Hallucination risk.** LLMs can introduce plausible-sounding elements that are not traceable to any source. In a knowledge system that guides other processes, undetected hallucinations propagate and compound. The system needs to actively detect and remediate them, not merely document the intent.

---

## Architectural Decisions

| Decision | Choice |
|---|---|
| Evidence tier count | Three tiers with propagation firewall |
| Enforcement mechanism | Dedicated `grounding-verifier` agent with feedback loop to producing agents |
| Max feedback iterations | 2 |
| Verifier placement | At each of the three pause gates |
| Failure handling | Quarantine — excluded from canonical model, documented in register, pipeline continues |
| Refinement path | Targeted injection recipe — composable, operates on quarantined elements only |
| Implementation strategy | Verifier embedded in `knowledge-pipeline.yaml` (steps inserted before each pause gate) |

---

## Overall Architecture

Three new components are added to the pipeline: the `grounding-verifier` agent, the `quarantine-register.yaml` file, and the `grounding-refinement.yaml` recipe.

### Flow at each pause gate

```
stage output
    → grounding-verifier (audit)
    → [if violations] feedback → producing agent (max 2 iterations)
    → [if still failing] write to quarantine-register.yaml
    → pause gate displays: stage summary + quarantine count + new entries + colour-coded DOT diagram
```

### `grounding-verifier` agent

Runs before each of the three approval gates. Receives two inputs: the full stage output (elements to audit) and the accumulated evidence pool (research observations and discovery context).

Responsibilities:
- Audit every element's evidence tier claim against the evidence pool
- Trigger a structured feedback loop to the producing agent for any failing element
- After max 2 iterations, write still-failing elements to the quarantine register and exclude them from the stage output proceeding to the pause gate
- Produce a verification report and a colour-coded DOT diagram of the current model state

### `quarantine-register.yaml`

A persistent YAML file written progressively across pipeline runs. Records: the element, what it claimed, what the verifier found, which producing agent created it, and how many correction attempts were made. Surfaced at every pause gate. Persists between runs as the primary input for the refinement recipe.

### `grounding-refinement.yaml` recipe

A standalone, composable recipe. Takes the quarantine register, model path, and domain context as inputs. Runs the grounding verifier against annotated elements only. Promotes resolved elements back into the canonical model, or marks them permanently excluded. Fast by design — operates only on quarantined elements, not the full model. Can be invoked as many times as needed.

---

## Evidence Tier System and Smart Source Selection

### Three tiers

**`direct_evidence`**
Element traces directly to a named source: a verbatim quote from a discovery interview, a specific observation from domain-researcher output, a cited passage from a document, a tool result, or a named agent output. This is the only tier that can seed further derivation. Source ref must be non-empty and the quote must be traceable to the evidence pool.

**`supported_inference`**
Derived from two or more `direct_evidence` elements through explicit, named reasoning. The derivation chain must be written out. A `supported_inference` derived from another `supported_inference` is not allowed — chains must always terminate at `direct_evidence`. Visible in the model but cannot be used as a source for further derivation.

**`logical_implication`**
Follows from model structure alone, with no source citation and no explicit derivation chain. Treated as quarantined by default — present for human review but excluded from any downstream derivation.

### Four source types

All four qualify as `direct_evidence` if the ref is named and the quote is traceable:

| Source type | Examples |
|---|---|
| `document` | `read_file` on a spec, paper, or local knowledge base |
| `tool_result` | `web_search`, `web_fetch`, database query, file system query |
| `agent_output` | `perplexity:research-expert`, `sst-knowledge-expert`, `foundation:foundation-expert`, any domain-specialist agent |
| `interview` | Quote from the discovery interview transcript |

### Three-layer source selection

**Layer 1 — User hints (highest priority).** Provided at Pause 1 before research starts. The user names specific agents, preferred sources, or domains to focus on:

```yaml
user_hints:
  preferred_agents: [foundation:foundation-expert, perplexity:research-expert]
  preferred_sources: ["path/to/spec.md", "https://example.com/docs"]
  notes: "focus on the event dispatch subsystem"
```

**Layer 2 — Automatic candidate selection.** The `domain-researcher` scans available agents and tools, matches against domain focal points and keywords, ranks by source quality (`agent_expert > deep_research_tool > web_search > document`), and builds a prioritised evidence plan. User-hinted sources go to the top. The evidence plan is produced before execution — visible to the verifier and the user.

**Layer 3 — Direct tool use.** `read_file`, `web_search`, `web_fetch`, database queries — used directly when no specialist agent is needed or for raw data access.

The research phase operates as a **co-storming session**: the domain researcher orchestrates the best available sources (agents, tools, documents, user hints) into a comprehensive grounded evidence pool. This same pool becomes the reference anchor for all provenance checks and refinement cycles throughout the pipeline.

### Grounding block schema

Every node and edge in the model carries a `grounding` block:

```yaml
grounding:
  tier: direct_evidence | supported_inference | logical_implication
  sources:
    - type: document | tool_result | agent_output | interview
      ref: "path, agent name + session ID, tool call ID, or interview turn"
      quote: "exact excerpt that supports this element"
  derived_from: [list of element IDs]   # required for supported_inference
  rationale: "brief explanation"
```

This adds the missing provenance fields to the `sst-prescriptive-modeler` output schema, closing the doctrine-schema mismatch identified in `sst-design-principles.md` Rule 3.

---

## Grounding Verifier Agent

### Inputs

- `stage_output` — elements to audit (nodes and edges from the most recent pipeline stage)
- `evidence_pool` — accumulated research observations from Stage 1 and discovery context
- `iteration` — which pass (1 or 2), so the agent knows whether to give feedback or quarantine

### Audit logic

**1. Tier audit** — for every element:
- Does a `grounding` block exist with a valid tier?
- `direct_evidence`: is `source.ref` non-empty? Is `source.quote` traceable to the evidence pool?
- `supported_inference`: are `derived_from` IDs present? Do they all resolve to `direct_evidence` elements?
- `logical_implication`: automatically flagged for human review; no further checks performed

**2. Feedback loop** — for any element that fails tier audit, the verifier returns structured feedback to the producing agent containing:
- What failed (which field, which check)
- What evidence exists in the pool that could support this element
- What would need to be cited in order to pass

The producing agent then makes one additional correction attempt. Maximum 2 iterations total.

**3. Quarantine decision** — an element still failing after 2 iterations is written to the quarantine register and excluded from the stage output proceeding to the pause gate.

### Output

A verification report containing:
- Count of elements audited
- Count of elements passed
- Count of elements quarantined
- Tier downgrades applied (with rationale)
- A colour-coded DOT diagram of the current model state

---

## Pipeline Integration — Changes to `knowledge-pipeline.yaml`

Three verifier steps are inserted before each pause gate. No changes are made to any existing recipe stages — verifier steps are inserted between stages, not replacing them.

### Stage sequence

```
Stage 0: domain-review → verify-discovery → Pause 1
  Verifier audits domain-context.yaml against interview transcript.
  Catches scribe-introduced fabrications before they seed the evidence pool.

Stage 1: research
  Produces evidence_pool, passed forward as a context variable.

Stage 2: dual-modeling → verify-modeling → Pause 2
  Verifier audits prescriptive and diagnostic model outputs.

Stage 3: investigation

Stage 4: reconciliation → verify-reconciliation → Pause 3
  Verifier audits the unified model.
```

### Context variables

`evidence_pool` is accumulated during Stage 1 and passed forward to all subsequent verifier steps.

`quarantine_register` is accumulated across all three verifier steps as a context variable. Each pause gate prompt includes a compact quarantine summary:

```
Quarantine summary: 2 elements excluded
  - D-01 "ProcessingUnit": claimed direct_evidence, no traceable source found after 2 attempts
  - E-07 "SystemBus" edge: supported_inference, derived_from elements not all direct_evidence
Full register: quarantine-register.yaml
```

---

## Quarantine Register

### File: `quarantine-register.yaml`

Structured YAML, written progressively, persists between pipeline runs. Example entry:

```yaml
entries:
  - id: "QR-001"
    element_id: "ProcessingUnit"
    element_type: node
    stage: dual-modeling
    producing_agent: sst-prescriptive-modeler
    claimed_tier: direct_evidence
    claimed_source: "research_observations / entity 3"
    verifier_finding: "no quote traceable to evidence pool"
    correction_attempts: 2
    status: quarantined
    pipeline_run: "2026-03-31T10:42"
    user_annotation: null        # populated during refinement
```

### Status values

| Status | Meaning |
|---|---|
| `quarantined` | Failed after 2 iterations; excluded from current model; awaiting refinement |
| `resolved` | Resolved by the refinement recipe; promoted back into model |
| `excluded` | Permanently removed by user decision |
| `superseded` | A newer pipeline run produced a grounded version of this element |

### Pause gate display

At each pause gate, the system shows:
- Compact text summary: counts of new, previously quarantined, and resolved entries
- Colour-coded DOT diagram showing the full current model state
- Path to `quarantine-register.yaml` for full detail

The DOT file is written alongside `quarantine-register.yaml` and persists between runs, enabling diffs across pipeline passes.

---

## Grounding Refinement Recipe

**File:** `grounding-refinement.yaml`

**Type:** Standalone, composable. Operates on quarantined elements only.

**Inputs:**

| Input | Description |
|---|---|
| `quarantine_register_path` | Path to `quarantine-register.yaml` |
| `model_path` | Path to the current canonical model |
| `domain_context_path` | Path to `domain-context.yaml` |

### Stages

**Stage 1 — Load and present.** Reads the quarantine register and displays each quarantined element with: what it claimed, why it failed, and how many correction attempts have been made.

**Stage 2 — Annotation gate (Pause).** The user can act per element:
- Provide new sources or evidence
- Name agents or documents to consult
- Mark the element as permanently excluded
- Leave the element quarantined for a future run

**Stage 3 — Targeted research.** The `domain-researcher` runs only for elements the user wants to pursue. Uses user-supplied hints and the same three-layer smart source selection as the main pipeline.

**Stage 4 — Re-verification.** The `grounding-verifier` audits refined elements using the same feedback loop and 2-iteration cap:
- **Resolved** → promoted to canonical model
- **Still failing** → stays quarantined (attempt count incremented)
- **Excluded** → permanently marked in register

**Stage 5 — Model update.** The canonical model is updated with promoted elements. The quarantine register is updated with new statuses. The DOT diagram is regenerated with updated tier colouring.

---

## DOT as Universal Stage Artifact and Knowledge Representation Layer

### Stage DOT files

Every stage in the pipeline produces a named DOT file:

```
research-observations.dot
prescriptive-model.dot
diagnostic-model.dot
grounding-pass1.dot
grounding-pass2.dot          ← diff against pass1 shows corrections made
verified-model.dot           ← diff against prescriptive shows removed elements
reconciled-model.dot
refined-YYYYMMDD.dot         ← diff against verified shows restored elements
```

### Consistent visual legend

The same legend applies to every DOT file from every stage:

| Visual | Meaning |
|---|---|
| Green fill | `direct_evidence` — fully grounded |
| Amber fill | `supported_inference` — grounded, cannot propagate |
| Red-orange fill | `logical_implication` — unverified, human review required |
| Red fill + dashed border | Quarantined — excluded from canonical model |
| Solid edge | Verified relationship |
| Dashed edge | Unverified or inferred relationship |
| Double border | Element modified by the grounding feedback loop |

Any DOT file from any stage is immediately readable by any agent or human without needing to know which step produced it.

### Architectural principle — DOT as the single representation language

The DOT layer is not a visualisation convenience — it is the universal representation language for the entire knowledge design system. This approach delivers several properties:

**Sidesteps formal ontology commitment.** No OWL, RDF, or property graph schema to negotiate. Everything lives in graph space.

**Expresses both static and dynamic aspects.** Entities, types, and relationships (static structure) AND processes, state transitions, transformation sequences, and causal chains (dynamic behaviour) are all expressible using the same primitive.

**Enables transformation traceability.** Every pipeline step is a graph-to-graph function. Every agent's contribution is visible as a diff between consecutive DOT files.

**Provides tool composability.** `dot_graph(analysis="diff")`, `dot_graph(analysis="cycles")`, `dot_graph(analysis="reachability")`, and `dot_graph(analysis="stats")` work on any DOT file in the pipeline without custom integration.

**Supports reasoning about knowledge shapes.** Clusters, critical paths, orphaned nodes, and inference depth are all computable without parsing YAML or querying a database.

---

## Model Fitness Testing via Graph Queries

The final model is testable at Pause 3 before the user accepts it, using `dot_graph` analysis tools. Three categories of tests are run:

### Structural tests — is the graph well-formed?

```
dot_graph(analysis="cycles")          → circular dependencies = reasoning traps
dot_graph(analysis="unreachable")     → orphaned nodes = domain gaps
dot_graph(analysis="stats")           → density, component count = coverage indicators
```

### Reasoning tests — can the model answer expected questions?

```
dot_graph(analysis="paths", source="Event.OrderPlaced", target="Concept.Fulfilment")
→ verifies that a causal chain exists between source and target

dot_graph(analysis="reachability", source="System.Boundary")
→ verifies that everything inside the system boundary is reachable
```

### Inference quality tests — is the grounding distribution healthy?

- **Direct evidence ratio:** proportion of `direct_evidence` nodes vs `logical_implication` nodes — flags mostly-unverified models
- **Inference chain depth:** depth of `supported_inference` chains — flags over-derived models
- **Domain coverage:** are all focal points from `domain-context.yaml` represented in the model?

### Model fitness report

A model fitness report is produced at Pause 3 alongside the quarantine summary and DOT diagram. If critical structural tests fail — unreachable nodes, broken causal chains, circular dependencies — the pipeline recommends returning to the refinement recipe rather than accepting the model.

This transforms the pipeline from "produce a knowledge structure" to "produce a knowledge structure that demonstrably supports the reasoning it was built for."

---

## Error Handling

| Failure mode | Handling |
|---|---|
| Element fails tier audit on first attempt | Verifier sends structured feedback to producing agent; one additional correction attempt granted |
| Element fails tier audit after 2 attempts | Written to quarantine register; excluded from stage output; pipeline continues to pause gate |
| Quarantine register write failure | Pipeline halts; operator must resolve file system issue before proceeding |
| Evidence pool unavailable at verification step | Verifier treats all source refs as unverifiable; all non-`logical_implication` elements that lack self-contained quotes are flagged |
| Refinement recipe run with empty quarantine register | Recipe presents empty state and exits cleanly; no model changes made |

---

## Open Questions

**1. Schema migration for existing artifacts.**
`domain-context.yaml` files produced before this design lack `grounding` blocks. Two options: the pipeline auto-promotes absent grounding blocks to `logical_implication` tier, or it treats their absence as a validation error requiring re-discovery. Auto-promotion is more practical but may mask structural debt. A decision is needed before the verifier can be applied to Stage 0 (verify-discovery).

**2. Evidence pool scope.**
Does the evidence pool include only Stage 1 research observations, or also the discovery interview transcript and `domain-context.yaml`? The broader the pool, the more elements can qualify as `direct_evidence` without requiring additional research. Broader scope is likely correct but must be specified explicitly so the verifier and refinement recipe operate on the same pool definition.

**3. Fitness test specification format.**
Reasoning tests (path queries, reachability checks) are domain-specific. Where are they defined? Three options: inline in the pipeline recipe, as a separate `fitness-tests.yaml` per domain, or derived automatically from `domain-context.yaml` focal points. The automatic derivation option is lowest friction but may produce incomplete test coverage for complex domains.

**4. Quarantine register ownership.**
Does the register live in the pipeline's output directory (per-run) or in the project root (persistent across runs)? Persistent is correct for the refinement recipe — which needs entries from previous runs — but requires a naming convention to distinguish entries from different pipeline runs within the same file. This should be decided before the first pipeline run that uses verification.

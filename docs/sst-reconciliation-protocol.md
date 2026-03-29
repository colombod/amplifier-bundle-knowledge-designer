# SST Reconciliation Protocol

This document defines the reconciliation methodology for the **sst-reconciler** and **sst-constraint-investigator** agents when comparing prescriptive and diagnostic knowledge graphs in the SST Knowledge Designer pipeline.

The **sst-reconciler** agent is responsible for comparing the prescriptive model (idealised structure from design documentation) against the diagnostic model (ground-truth structure extracted from real system evidence). It applies the rules in this protocol to classify every discrepancy as a D-NN divergence record and populates the D-NN Divergence Register.

The **sst-constraint-investigator** agent receives escalated D-NN records from the register and investigates constraint violations and unresolvable divergences. It consults the user at an approval gate before any divergence may be marked resolved.

---

## D-NN Divergence Register

The D-NN Divergence Register is the canonical ledger of all discrepancies discovered during a reconciliation pass. Every divergence between the prescriptive and diagnostic graphs produces exactly one D-NN entry. No divergence may be silently resolved; all must appear in the register.

### YAML Schema

Each entry in the register conforms to the following YAML schema:

```yaml
- d_nn_id: D-01                     # Sequential identifier: D-01, D-02, … D-NN
  node_or_edge: "AuthService"        # Name or description of the element in dispute
  element_kind: node                 # One of: node | edge
  claim_prescriptive:
    type: "e"                        # SST node type (e/t/c) or edge type (ST0/ST1/ST2/ST3)
    semantic_label: "AuthService"    # The label as it appears in the prescriptive model
    evidence: >
      Architecture document describes AuthService as an ephemeral process
      that authenticates requests over time.
    source: "docs/architecture.md"   # File path or URL of prescriptive source
  claim_diagnostic:
    type: "t"                        # SST node type or edge type from diagnostic model
    semantic_label: "AuthService"    # The label as it appears in the diagnostic model
    evidence: >
      Code analysis shows AuthService is a singleton object persisting
      across requests; it is created once and never destroyed.
    source: "src/auth/service.py"    # File path or URL of diagnostic source
  category: node_type                # See D-NN Categories table
  status: open                       # See Status Definitions table
  verdict: null                      # null until resolved; then: converged | diverged
  verdict_evidence: null             # Explanation and citations supporting the verdict
  resolution_date: null              # ISO 8601 date when status reached resolved or deferred
```

All fields are required. `verdict`, `verdict_evidence`, and `resolution_date` MUST be `null` when `status` is `open` or `investigating`. `verdict` and `verdict_evidence` MUST be populated when `status` is `resolved`; they remain `null` for `deferred` records. `resolution_date` MUST be populated when `status` is `resolved` or `deferred`.

---

## D-NN Categories

Every D-NN entry is assigned exactly one category. The category determines how the sst-reconciler classifies the divergence and how the sst-constraint-investigator prioritises investigation.

| Category | What Diverged | Example |
|---|---|---|
| `node_type` | The SST node type (e/t/c) differs between prescriptive and diagnostic models for the same named node | Prescriptive: `AuthService` is an Event (e); Diagnostic: `AuthService` is a Thing (t) |
| `edge_type` | The SST edge type (ST0–ST3) differs between prescriptive and diagnostic models for the same connection | Prescriptive: `User → AuthService` is ST1 (contains); Diagnostic: `User → AuthService` is ST0 (causes) |
| `semantic_label` | Both models agree on the element's SST type but assign incompatible semantic labels | Prescriptive: edge labelled `"authenticates"`; Diagnostic: edge labelled `"delegates_to"` — labels are not synonymous |
| `constraint_violation` | An SST structural constraint is violated in one or both models (e.g. a Concept node appears as the source of a ST0 causal link, which is reserved for realized nodes) | Diagnostic model has `ConceptNode(c) —[ST0]→ Thing(t)` — violates the ST0 source-must-be-realized rule |
| `missing_element` | A node or edge present in the prescriptive model is absent in the diagnostic model, or vice versa | Prescriptive model includes `TokenCache(t)` node; no corresponding element found in diagnostic analysis |

---

## Convergence Rules

The sst-reconciler applies the following rules to determine whether a prescriptive/diagnostic pair **converges** (no D-NN produced) or **diverges** (D-NN produced).

### Node Convergence

Two representations of the same named node CONVERGE if and only if:

1. Both assign the **same SST type** (`e`, `t`, or `c`).
2. The semantic labels are **identical** or are **recognised synonyms** (see Semantic Synonym Rule below).

If either condition fails, a D-NN is produced.

### Edge Convergence

Two representations of the same directed connection CONVERGE if and only if:

1. Both assign the **same edge type** (`ST0`, `ST1`, `ST2`, or `ST3`).
2. The semantic labels are **identical or synonymous** (see Semantic Synonym Rule).

If either condition fails, a D-NN is produced. Note: edge type and semantic label are evaluated independently. A label mismatch alone (when edge types agree) produces a `semantic_label` D-NN; an edge type mismatch alone produces an `edge_type` D-NN.

### Semantic Synonym Rule

When two semantic labels differ textually, the sst-reconciler MAY determine they converge if:

- The labels share the same semantic intent (e.g. `"authenticates"` and `"verifies_identity"` may converge if domain evidence confirms equivalence).
- The sst-reconciler cites explicit domain evidence to justify the synonym determination.
- The sst-constraint-investigator confirms the synonym at the user approval gate.

Labels that are merely **similar** without domain confirmation do NOT converge — a `semantic_label` D-NN is produced and escalated.

---

## Divergence Rules

The sst-reconciler produces exactly one D-NN record for each of the following divergence triggers. There are no implicit or silent resolutions.

| # | Trigger | Category | Condition |
|---|---------|----------|-----------|
| 1 | **Type mismatch** | `node_type` | Prescriptive and diagnostic assign different SST node types (e/t/c) to the same named node |
| 2 | **Edge type mismatch** | `edge_type` | Prescriptive and diagnostic assign different SST edge types (ST0–ST3) to the same directed connection |
| 3 | **Irreconcilable labels** | `semantic_label` | Both models agree on element type but labels are not identical and no synonym justification exists |
| 4 | **Missing element** | `missing_element` | A node or edge in the prescriptive model has no counterpart in the diagnostic model, or vice versa |
| 5 | **Constraint violation** | `constraint_violation` | Either model assigns an SST type or edge type that violates an SST structural constraint |

**Invariant**: Every divergence trigger produces **exactly one D-NN**. No trigger may produce zero D-NNs (no silent resolution). No trigger may produce more than one D-NN for the same element and same disagreement (no duplicate records).

---

## Escalation Rules

**ALL D-NNs escalate to the sst-constraint-investigator.** There are no categories that are automatically resolved by the sst-reconciler alone.

### Escalation Flow

1. The sst-reconciler creates the D-NN record with `status: open`.
2. The D-NN is passed to the sst-constraint-investigator for investigation.
3. The sst-constraint-investigator sets `status: investigating` and performs evidence review.
4. The sst-constraint-investigator presents findings to the **user approval gate**.

### User Approval Gate Options

At the approval gate, the user selects one of the following options for each pending D-NN:

| Option | Effect |
|---|---|
| `approve` | Accept the sst-constraint-investigator's proposed verdict for this D-NN. Status advances to `resolved`. |
| `defer` | Postpone resolution. Status advances to `deferred`. The D-NN remains in the register and will be re-presented in a future pass. |
| `approve-all` | Accept all pending D-NN verdicts in the current batch. Each affected D-NN advances to `resolved`. |

No D-NN may be marked `resolved` without user approval at the gate.

---

## Evidence Citation Format

All claims recorded in D-NN entries, and all investigation reports from the sst-constraint-investigator, use the following evidence citation format:

```
<agent_name>: "<quoted claim>" (source: <file_or_url>, line: <N>)
```

- `<agent_name>`: The name of the agent that produced the claim.
- `"<quoted claim>"`: A verbatim or near-verbatim extract from the source material.
- `source`: A file path relative to the repository root, or a full URL.
- `line`: The line number in the source file, or `N/A` for unstructured sources.

### Examples

**From prescriptive-modeler:**
```
prescriptive-modeler: "AuthService is modelled as an ephemeral process that validates
tokens during the request lifecycle." (source: docs/architecture.md, line: 42)
```

**From diagnostic-analyzer:**
```
diagnostic-analyzer: "auth_service = AuthService() is created once at module load
and reused for all requests; no teardown observed." (source: src/auth/service.py, line: 17)
```

**From domain-researcher:**
```
domain-researcher: "In OAuth 2.0, the authorization server is a persistent endpoint,
not a per-request process." (source: https://datatracker.ietf.org/doc/html/rfc6749#section-1.1, line: N/A)
```

---

## D-NN Lifecycle

Each D-NN record transitions through the following lifecycle states:

```
                     [sst-reconciler creates record]
                                  │
                                  ▼
                              ┌──────┐
                              │ open │
                              └──────┘
                                  │
                  [sst-constraint-investigator picks up]
                                  │
                                  ▼
                         ┌───────────────┐
                         │ investigating │
                         └───────────────┘
                                  │
                    [user approval gate reached]
                          ┌───────┴────────┐
                          │                │
                    [approve /        [defer option
                    approve-all]       selected]
                          │                │
                          ▼                ▼
                     ┌──────────┐     ┌──────────┐
                     │ resolved │     │ deferred │
                     └──────────┘     └────┬─────┘
                                           │
                              [re-enters in next pass]
                                           │
                         .─────────────────┘
                         │
                         └──> investigating
```

A `deferred` record re-enters `investigating` in a subsequent reconciliation pass when the user or pipeline chooses to revisit it. `deferred` is a terminal state for the current pass only.

---

## Status Definitions

| Status | Meaning | Who Sets It |
|---|---|---|
| `open` | D-NN has been created and is awaiting investigation. No verdict has been formed. | sst-reconciler (automatically on D-NN creation) |
| `investigating` | sst-constraint-investigator has accepted the D-NN and is actively reviewing evidence. Verdict is being formed but has not yet been presented to the user. | sst-constraint-investigator |
| `resolved` | The user has approved a verdict at the approval gate. `verdict`, `verdict_evidence`, and `resolution_date` are all populated. | sst-constraint-investigator (after user approval) |
| `deferred` | The user chose to defer resolution at the approval gate. `resolution_date` records when the deferral was registered. The D-NN will re-enter the cycle in a future pass. | sst-constraint-investigator (after user selects defer) |

---

## Invariants

The following invariants are enforced for the lifetime of the D-NN Divergence Register:

1. **D-NN records are immutable once created.** The `d_nn_id`, `node_or_edge`, `element_kind`, `claim_prescriptive`, `claim_diagnostic`, and `category` fields may not be modified after the record is written. Only `status`, `verdict`, `verdict_evidence`, and `resolution_date` may be updated, and only as part of a valid status transition.

2. **Status progresses forward only.** The valid forward transitions are: `open → investigating`, `investigating → resolved`, and `investigating → deferred`. No backward transitions are permitted (e.g. `resolved → open` is not allowed).

3. **The register persists across passes.** D-NN records from previous reconciliation passes are retained in the register and inform future passes. A `deferred` record from a prior pass is not deleted; it is re-surfaced in subsequent passes until resolved.

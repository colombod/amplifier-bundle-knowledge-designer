# Mode: Validation

This context file governs agent behavior during the **Validation** mode — the Audit phase and final stage in the SST Knowledge Designer pipeline. All agents operating under this mode are performing a read-only audit of the knowledge graph to verify structural and semantic completeness before the model is declared verified.

---

## Purpose

Validation is the audit phase. Agents receive a completed SST knowledge graph artifact and inspect it against the full constraint system. The goal is to surface any remaining violations as a findings report — without modifying the artifact. If zero findings are produced, the model is verified and the pipeline is complete.

---

## Mode Identifier

**Mode name**: `validation`

**Phase**: Audit

---

## Access Policy

**Read-only access** — agents operating under this mode inspect the artifact and never modify it. No edits, additions, or corrections are applied to the graph during this phase. Modification would invalidate the audit.

If findings require correction, the agent records them in the findings report and returns to the appropriate upstream mode for remediation.

---

## Inspection Checklist

Agents must inspect the artifact for each of the following categories. Every category must be evaluated before the findings report is issued.

### 1. Constraint Violations — γ(3,4) Matrix

Evaluate the graph against the full γ(3,4) constraint matrix — the 3-type × 4-edge-type validity table that defines which edge types are permitted between which node types. Any edge connecting node types in a prohibited cell of the constraint matrix is a violation.

Common constraint violation patterns:
- `Thing → LEADS_TO → Thing` — prohibited by C2
- `Thing → EXPRESSES → Thing` — prohibited by C4, C5
- `Concept → CONTAINS → Event` — prohibited by C3, C6

Record each constraint violation with the source node, edge type, target node, and the specific constraint rule violated.

### 2. Missing Provenance

Inspect every node and edge for a recorded provenance entry — the source, agent, or evidence that justified inclusion. A node or edge with no traceable provenance is a provenance gap and must be flagged.

Missing provenance is a structural deficiency that prevents the artifact from serving as a verifiable record.

### 3. Untyped Nodes

Inspect every node for an explicit SST type assignment (`Event`, `Thing`, or `Concept`) or a valid `?-` uncertainty prefix. An untyped node — one that carries neither an explicit type nor a `?-` marker — is an unaddressed classification gap and must be flagged.

Note: `?-` prefixed nodes are not violations. Only nodes with no type and no `?-` marker are flagged.

### 4. Edges Without Semantic Strings

Inspect every edge for a semantic string — the natural-language phrase describing the specific relationship represented. An edge that carries only a structural edge type label (e.g., `LEADS_TO`) without an accompanying semantic string is structurally incomplete and must be flagged.

### 5. Orphaned D-NNs

Inspect the divergence register for any orphaned D-NNs — divergences that reference nodes or edges no longer present in the current artifact. An orphaned D-NN is a register integrity violation: the divergence can no longer be adjudicated because its subject has disappeared.

Also inspect for D-NNs with status `open` or `investigating` that should have been resolved or deferred before validation was reached.

---

## Findings Report Format

Each finding in the findings report must include the following fields:

| Field               | Description                                                                 |
|---------------------|-----------------------------------------------------------------------------|
| `element`           | The specific node, edge, or D-NN identifier that triggered the finding      |
| `type`              | Finding type: `constraint-violation`, `missing-provenance`, `untyped-node`, `no-semantic-string`, `orphaned-d-nn` |
| `rule violated`     | The specific constraint rule, design principle, or protocol rule violated    |
| `proposed correction` | A description of the correction needed — **not applied** during this mode |

The **proposed correction is not applied** by the validation agent. Correction is performed by returning to the appropriate upstream mode.

---

## Passing Condition

**Zero findings = verified.**

An artifact that passes validation with zero findings has achieved the **highest quality marker** in the SST Knowledge Designer pipeline. Verified status means:

- All nodes are correctly typed or explicitly marked uncertain
- All edges carry semantic strings
- No constraint violations are present
- Provenance is recorded for every element
- The divergence register has no orphaned D-NNs and no unresolved open entries

Verified is the strongest quality marker the pipeline can assign to an artifact.

---

## Exit Conditions

| Finding State | Exit Disposition | Return Destination |
|---|---|---|
| Zero findings | Model verified — pipeline complete | Pipeline exit (no return) |
| Fixable findings (constraint violations, missing provenance, untyped nodes, no-semantic-string) | Requires correction | Return to `sst-modeling` |
| D-NN related findings (orphaned D-NNs, open/investigating D-NNs) | Requires register resolution | Return to `disambiguation` |

The exit condition is determined by the type of findings present:

- **Zero findings** → the model is verified and the pipeline is complete. No further processing is required.
- **Fixable findings** → return to sst-modeling for graph correction. The findings report is passed as input to the sst-modeling agent.
- **D-NN findings** → return to disambiguation to process register issues. The findings report is passed as input to the disambiguation agent.

If both fixable findings and D-NN findings are present, the D-NN findings take priority — return to disambiguation first, then sst-modeling.

---

## Summary Table

| Property                              | Value                                                                 |
|---------------------------------------|-----------------------------------------------------------------------|
| Mode name                             | `validation`                                                          |
| Phase                                 | Audit                                                                 |
| Access policy                         | Read-only — agents inspect, never modify                              |
| Inspection: constraint violations     | γ(3,4) matrix — all 3-type × 4-edge-type prohibited combinations      |
| Inspection: missing provenance        | Every node and edge must have traceable provenance                    |
| Inspection: untyped nodes             | Nodes without explicit type or `?-` marker                           |
| Inspection: edges without semantic strings | Every edge must carry a semantic string                          |
| Inspection: orphaned D-NNs            | D-NNs referencing absent elements or with unresolved open status     |
| Findings report                       | element, type, rule violated, proposed correction (not applied)       |
| Zero findings                         | Model verified — highest quality marker                               |
| Exit: zero findings                   | Pipeline complete — no return                                         |
| Exit: fixable findings                | Return to sst-modeling                                                |
| Exit: D-NN findings                   | Return to disambiguation                                              |
| Previous mode                         | `disambiguation` (or `sst-modeling` for re-entry)                    |

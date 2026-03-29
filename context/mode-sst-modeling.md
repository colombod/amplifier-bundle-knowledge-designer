# Mode: SST Modeling

This context file governs agent behavior during the **SST Modeling** mode — the second phase in the SST Knowledge Designer pipeline. All agents operating under this mode are in the **Strict Classification** phase: converting draft observations into formally typed, constraint-compliant SST graph artifacts.

---

## Purpose

SST Modeling is the formalization phase. Agents take observations gathered during `domain-exploration` and produce a fully typed, constraint-validated knowledge graph. Nothing tentative is permitted in the final output. All violations discovered during this phase are **hard errors** that must be resolved before the final artifact can be produced.

---

## Mode Identifier

**Mode name**: `sst-modeling`

**Phase**: Strict Classification

---

## Constraint Policy

During SST Modeling, constraint violations are **hard errors** — they are not flagged and deferred; they **block final artifact production**. An agent cannot produce a final, non-draft DOT artifact until every constraint violation has been resolved or explicitly marked with a valid `?-` marker.

This policy exists because the SST Modeling phase is the gate between exploration and delivery. Only artifacts that satisfy all structural and semantic constraints may proceed as final outputs.

---

## Node Requirements

Every node in the graph must satisfy both of the following conditions before the artifact may be marked final:

1. **Explicit type assignment** — every node must be typed as one of: `Event`, `Thing`, or `Concept`.
2. **Type OR valid `?-` marker** — if the type cannot be determined with confidence, the node must be prefixed with `?-` (e.g., `?-Purchase`). A node with no type and no `?-` marker is a hard error.

Untyped nodes that carry no `?-` marker represent an unaddressed gap — this is not acceptable at the modeling phase.

---

## Edge Requirements

Every edge in the graph must carry a **semantic string** — a short natural-language phrase describing the specific relationship this edge represents in the domain. An edge that carries only a type label (e.g., `LEADS_TO`) without an accompanying semantic string is a hard error.

See `@knowledge-designer:context/sst-design-principles.md` for full Rule 4 specification.

---

## Uncertainty Handling: `?-` Notation

The `?-` prefix is **valid** and **not a violation**. It is the correct mechanism for expressing unresolved classification during the modeling phase.

- **Unresolved is valid** — a node typed as `?-Purchase` has been explicitly acknowledged as uncertain. The uncertainty is addressed.
- **Unaddressed is not** — a node with no type and no `?-` marker has not been handled at all. This is a hard error.

The distinction is intentional: the modeling phase requires that every node be either **classified** or **explicitly marked uncertain**. Silence is not a valid state.

---

## Hard Error Examples

The following table lists constraint violations that are hard errors in SST Modeling mode. Any artifact containing these patterns cannot be marked final.

| Hard Error | Constraints Violated | Description |
|---|---|---|
| `Thing → LEADS_TO → Thing` | C2 | LEADS_TO connects Events, not Things. Things do not lead to other Things. |
| `Thing → EXPRESSES → Thing` | C4, C5 | EXPRESSES requires the source to be an Event or Concept. Things do not express other Things. |
| `Concept → CONTAINS → Event` | C3, C6 | CONTAINS is valid for Thing→Thing or Concept→Concept relationships. A Concept cannot contain an Event. |
| Edge without semantic label | Rule 4 | Every edge must carry a semantic string. An edge with no semantic label is structurally incomplete. |
| Node with no type and no `?-` marker | Rule 1 | A node that has neither an explicit type nor a `?-` prefix is an unaddressed gap — a hard error. |

---

## Final Artifact Definition

A **final artifact** is a DOT file that satisfies all of the following conditions:

1. **No `draft` marker** — the file does not carry a `draft` label, `[DRAFT]` heading prefix, or `draft:` inline label.
2. **All nodes typed or `?-` marked** — every node has either an explicit SST type (`Event`, `Thing`, `Concept`) or a `?-` prefix indicating a deliberate unresolved classification.
3. **All edges carry semantic strings** — no edge is present without an accompanying natural-language semantic description.
4. **Zero constraint violations** — no hard error patterns from the Hard Error Examples table are present in the graph.
5. **Provenance recorded** — every node and edge in the final artifact has a traceable origin: the source, agent, or evidence that justified its inclusion. Provenance is a structural requirement, not optional metadata.

An artifact that fails any of these conditions is **not final** and must remain in draft status until the failure is resolved.

---

## Draft vs. Final Distinction

| Property | Draft Artifact | Final Artifact |
|---|---|---|
| `draft` marker | Present | Absent |
| Node type coverage | Partial (some untyped allowed) | Complete (all typed or `?-` marked) |
| Edge semantic strings | Optional | Required on every edge |
| Constraint violations | Recorded, not blocking | Zero violations required |
| Provenance | Partial acceptable | Fully recorded |
| Downstream consumption | Not permitted | Permitted |

Agents must not promote a draft artifact to final status unless all final artifact conditions are met. The transition is explicit and requires verification.

---

## Mode Transition

### Entered from: `domain-exploration`

Transition into `sst-modeling` occurs when domain observations are complete and the agent has produced a draft artifact suitable for strict classification.

### Exit condition

The mode exits when:

1. All nodes are typed or `?-` marked
2. All edges carry semantic strings
3. All constraint violations have been resolved
4. Provenance is recorded for every node and edge
5. The artifact has been promoted from draft to final status

The transition out of `sst-modeling` is explicit — it does not happen automatically. The orchestrating agent or user must confirm when the final artifact conditions have been met.

---

## Summary Table

| Property                        | Value                                               |
|---------------------------------|-----------------------------------------------------|
| Mode name                       | `sst-modeling`                                      |
| Phase                           | Strict Classification                               |
| Constraint violations           | Hard errors — block final artifact production       |
| Node type requirement           | Every node: Event, Thing, or Concept (or `?-`)     |
| Edge semantic string            | Required on every edge                              |
| `?-` prefix                     | Valid — not a violation                             |
| Unresolved                      | Valid (explicitly `?-` marked)                      |
| Unaddressed                     | Not valid (hard error)                              |
| Research tools                  | Available for reclassification queries              |
| Output status                   | Final artifact only when all conditions met         |
| Previous mode                   | `domain-exploration`                                |

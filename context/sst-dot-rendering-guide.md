# SST DOT Rendering Guide

> Full spec: @knowledge-designer:docs/sst-dot-renderer.md

---

## Core Principle

**You are rendering an abstract SST graph, not designing a DOT diagram.**

The SST model is canonical. DOT is one visualization of it. This means:

- Make every structural decision based on **SST semantics first** (node type, edge type, uncertainty).
- Then choose the DOT encoding mechanically using the tables below.
- Do not let aesthetic preferences override the encoding rules.
- A reader must be able to decode the graph without consulting external documentation.

---

## Shape Quick Reference

| SST Type | DOT Shape | Border Style |
|----------|-----------|--------------|
| Event | `ellipse` | `solid` |
| Thing | `box` | `solid` |
| Concept | `hexagon` | `dashed` |
| Uncertain (`?-`) | same shape as suspected type | `dashed` + `color=gray` |

> Full shape table with rationale and copy-ready DOT snippets: @knowledge-designer:docs/sst-dot-renderer.md

---

## Edge Quick Reference

| SST Edge | Line Style | Arrowhead | Direction |
|----------|------------|-----------|-----------|
| `NEAR` | `dotted` | `none` | `none` |
| `LEADS_TO+` | `solid` | `normal` | `forward` |
| `LEADS_TO-` | `solid` | `normal` | `back` |
| `CONTAINS` | `solid` | `diamond` | `forward` |
| `EXPRESSES` | `solid` | `open` | `forward` |

> Full edge table with rationale and copy-ready DOT snippets: @knowledge-designer:docs/sst-dot-renderer.md

---

## Mandatory Edge Label Format

Every edge **must** carry a label in this exact format:

```
TYPE:"semantic_label"
```

**Examples:**

| Label | Meaning |
|-------|---------|
| `LEADS_TO+:"causes"` | Forward causal: source caused target |
| `LEADS_TO-:"depends_on"` | Reverse: target depends on source |
| `CONTAINS:"has_part"` | Source spatially/logically contains target |
| `EXPRESSES:"has_property"` | Source node expresses a property concept |
| `NEAR:"similar_to"` | Symmetric proximity between same-category nodes |

**Bare types without semantic labels are invalid.** An edge written as just `LEADS_TO` or `CONTAINS` with no quoted semantic label is incomplete and violates the two-layer semantic contract.

> Choose semantic labels from the controlled vocabulary: @knowledge-designer:docs/sst-edge-semantics.md

---

## Uncertainty in DOT

| What's Uncertain | Notation | DOT Rendering |
|-----------------|----------|---------------|
| Node type | `?-` prefix (e.g., `?-e:label`) | Same shape as suspected type + `style=dashed` + `color=gray` |
| Edge type | `[?]` suffix on type (e.g., `CONTAINS[?]:"has_part"`) | `style=dashed` + `color=gray` |
| Semantic label | `?` prefix inside quotes (e.g., `CONTAINS:"?has_part"`) | No additional style change |

Combining both node and edge uncertainty is valid: a `?-e:` node connected by a `CONTAINS[?]:"?has_part"` edge signals that both the node classification and the edge semantics need review.

All `?-` nodes and `[?]` edges must be resolved before the graph is considered authoritative.

---

## Legend Requirement

**Every DOT file you produce MUST include the SST legend subgraph.**

- Do **not** write the legend from memory.
- Copy the `subgraph cluster_legend` block **verbatim** from the full spec: @knowledge-designer:docs/sst-dot-renderer.md
- The legend must cover all five edge styles and all four node type shapes.

This requirement is non-negotiable. A DOT file without a legend is incomplete.

---

## Workflow Checklist

Before submitting or committing a DOT file:

- [ ] Every node shape matches its SST type (Event→ellipse, Thing→box, Concept→hexagon).
- [ ] Every edge carries a `TYPE:"semantic_label"` label — no bare types.
- [ ] Uncertain nodes use `?-` prefix + dashed style; uncertain edge types use `[?]` suffix.
- [ ] The `subgraph cluster_legend` block is present and copied verbatim from the full spec.
- [ ] No aesthetic deviations from the encoding rules above.

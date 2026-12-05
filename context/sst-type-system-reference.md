# SST γ(3,4) Quick Reference

> Full reference: @knowledge-designer:docs/sst-type-system.md

## Node Types

| Type | Code | One-Line Definition |
|------|------|---------------------|
| Event | `e` | Timelike — realized, ephemeral process or occurrence that unfolds in time |
| Thing | `t` | Spacelike — realized, durable, concrete entity persisting in space |
| Concept | `c` | Virtual — unrealized abstraction, category, attribute, or role |

## Edge Types

| ST Code | Name | Direction | One-Line Definition |
|---------|------|-----------|---------------------|
| ST0 | NEAR | Undirected | Proximity, similarity, or equivalence — same node-type only |
| ST±1 | LEADS_TO | Directed | Causal/temporal sequence — source and target must both be Events |
| ST±2 | CONTAINS | Directed | Containment or membership — no Concept as source or target |
| ST±3 | EXPRESSES | Directed | Property/attribute attribution — target must always be a Concept |

## Constraint Matrix

| Source \ Edge | NEAR | LEADS_TO | CONTAINS | EXPRESSES |
|---------------|------|----------|----------|-----------|
| **Event (e)** | e↔e | e→e | e→e, e→t | e→c |
| **Thing (t)** | t↔t | ✗ | t→t | t→c |
| **Concept (c)** | c↔c | ✗ | ✗ | c→c |

*(✗ = forbidden, A→B = A to B valid, A↔B = symmetric)*

## Key Constraints

| ID | Rule | Summary |
|----|------|---------|
| C1 | NEAR is type-homogeneous | NEAR only connects same-category nodes (e↔e, t↔t, c↔c) |
| C2 | LEADS_TO exclusively links Events | Things and Concepts cannot be source or target of LEADS_TO |
| C3 | Concepts cannot contain/be contained | Concepts are expressed, not spatially nested |
| C4 | EXPRESSES always targets Concept | Events, Things, and Concepts express only Concepts |
| C5 | Things cannot be expressed | Things are autonomous agents, not attributes; ✗ EXPRESSES→Thing (CONTAINS→Thing is valid) |

## Top 5 Misclassifications

| Entity | Seems Like | Actually | Quick Test |
|--------|------------|----------|------------|
| "The library" (ambiguous) | Thing (t) | Concept (c) | Specific building at 42 Main St.? → t. General idea/category? → c. |
| "Happiness" (abstract quality) | Event (e) | Concept (c) | The experience is the event; happiness itself is the concept (C4). |
| Thing→Thing dependency | LEADS_TO | CONTAINS or NEAR | Apply C2: LEADS_TO is Events-only. File↔library = CONTAINS. |
| Concept sub-classifying Concept | CONTAINS | EXPRESSES or NEAR | Apply C3/C6: Concepts cannot contain. Use EXPRESSES (c→c) instead. |
| Session run → tool-call execution (part of the run) | LEADS_TO | CONTAINS | Both are Events: the run contains the execution. A saved session log and its entries are Things; do not confuse records with executions. |

## Disambiguation

When a node type is uncertain, prefix with `?-e:`, `?-t:`, or `?-c:` (fully uncertain: `?:`).
Mark uncertain edges as `A -[EDGE?]-> B`. Render uncertain elements with `style=dashed` in DOT.

> See @knowledge-designer:context/sst-design-principles.md Rule 1 for realized vs. unrealized disambiguation.

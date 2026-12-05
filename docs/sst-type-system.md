# SST Type System — γ(3,4) Reference

**Source authority:** Burgess, *Agent Semantics, Semantic Spacetime, and Graphical Reasoning* (arXiv:2506.07756); SST_DEFINITIONS.md; SST_ENVELOPING_SPEC_REVISED.md v0.2.0 (2025-07-16)

Semantic Spacetime (SST) is a discrete, graph-theoretic model grounded in **Promise Theory**. All knowledge is represented as labelled directed graphs where nodes are autonomous agents and links are channels for process information. The framework reduces all semantic description to **3 node types** and **4 edge types**, the **γ(3,4) representation**, postulated to be sufficient for any semantic description.

---

## Node Types

Three meta-types, denoted by lowercase letters **(e, t, c)**, are induced by the four link types and resolve modelling ambiguities.

| Type | Code | Nature | Spacetime Role | Definition |
|------|------|--------|----------------|------------|
| **Event** | `e` | Ephemeral / **realized** | Timelike (process) agent | Temporary phenomenon; persists or changes over time. A process, occurrence, or state that unfolds in time. |
| **Thing** | `t` | Persistent / **realized** | Spacelike (snapshot) agent | Physical or manifest agent, like matter; may be created or destroyed. A durable, concrete entity occupying space. |
| **Concept** | `c` | Invariant / **unrealized** | Virtual (role/intention) agent | Cannot be created or destroyed; exists in imagination or potential. An abstraction, category, attribute, or role. |

### Prototypical Examples

#### Event (e) — Timelike, Realized

Events are processes, occurrences, or states-of-being that unfold over time. Ask: *is this something that happens?*

| Example | Reasoning |
|---------|-----------|
| Mark's life | A process spanning a temporal interval; it unfolds and changes. |
| The opening of the library | A discrete occurrence with a beginning and end. |
| A hammering action | A physical process; realized and time-indexed. |
| "John was happy" (state of being) | A *realized* state of being; it occurred at a specific moment. |
| A tool call execution | A computational process with start/end timestamps. |
| A session in Amplifier | A bounded span of agent activity; realized and temporal. |

#### Thing (t) — Spacelike, Realized

Things are durable, concrete entities that occupy space. Ask: *is this a persistent object that can be pointed to?*

| Example | Reasoning |
|---------|-----------|
| Mark's body | A physical, persistent object; can be located in space. |
| A specific bicycle (serial #1234) | A particular, identified physical artifact. |
| The library building (at 42 Main St.) | A specific, located structure. |
| A file on disk (`auth.py`) | A concrete artifact with a path; persists between events. |
| A deployed container | A realized, running computational entity. |
| Fido (a specific dog) | A particular instantiated organism. |

#### Concept (c) — Virtual, Unrealized

Concepts are invariant abstractions — categories, properties, roles, or ideas. Ask: *could this exist without any particular instance?*

| Example | Reasoning |
|---------|-----------|
| Happiness | An abstract quality; cannot be pointed to in space or time. |
| Mark's character | A role/identity; not the physical body, not any single event. |
| The idea of a library (in general) | The abstract category, not a specific building. |
| "Dog" (the category) | The general type; no specific dog is implied. |
| "To run" (a verb without subject) | A dangling concept; not yet anchored to a subject or object. |
| A tool's capability | An abstract property that a thing may express. |

---

## Realized / Unrealized Distinction

A critical disambiguation in SST is whether we refer to an **actual instance** (realized) or the **idea/potential** of something (unrealized).

| Realized (e or t) | Unrealized (c) | Example pair |
|-------------------|----------------|--------------|
| "John was happy" (event) | "Happiness" (concept) | Realized vs. unrealized state of being |
| A specific dog, Fido (thing) | "Dog" in general (concept) | Realized vs. unrealized type of thing |
| The library at 42 Main St. (thing) | The idea of a library (concept) | Specific instance vs. abstract category |
| John running at 9 AM (event) | "To run" — the verb form (concept) | Anchored verb → event vs. dangling concept |
| A tool call to `bash` (event) | The `bash` tool capability (concept) | Execution vs. capability category |

> **Rule:** Concepts become **realized** by anchoring them to things or events. A concept anchored to a subject/object becomes an event or thing.

---

## Edge Types

SST defines exactly **four fundamental arrow types** (ST 0 through ST 3) derived from spacetime semantics and Promise Theory.

| ST Code | Name | Directionality | Spacetime Role | Definition |
|---------|------|----------------|----------------|------------|
| **ST0** | **NEAR** | Bidirectional / symmetric | Proximity / Similarity | Asserts equivalence, proximity, or similarity between two nodes. Neither node promises more than the other. |
| **ST±1** | **LEADS_TO** | Directed (forward: ST+1, reverse: ST−1) | Temporal / Causal order | Denotes a causal or temporal sequence. The source precedes, causes, or enables the target. |
| **ST±2** | **CONTAINS** | Directed (forward: ST+2, reverse: ST−2) | Aggregation / Membership | Denotes containment or membership. The source spatially or logically contains the target (forward); reverse = "is part of." |
| **ST±3** | **EXPRESSES** | Directed (forward: ST+3, reverse: ST−3) | Distinguishability / Attributes | Denotes property attribution. The source promises a locally held attribute expressed as the target (forward); reverse = "is a property of." |

### Direction Semantics

Each directed edge type carries distinct meaning depending on traversal direction:

#### NEAR (ST0) — Symmetric

NEAR edges are **undirected by construction**. Both nodes make equal proximity promises.

| Direction | Semantic |
|-----------|----------|
| A ↔ B | "A is close to / similar to / correlated with B" |

Examples: synonyms (`"happiness" ↔ "joy"`), correlated events, approximate equivalences, similar tool capabilities.

#### LEADS_TO (ST±1) — Causal / Temporal

| Direction | ST Code | Semantic |
|-----------|---------|----------|
| A → B | ST+1 | A *causes*, *enables*, or *precedes* B |
| B → A | ST−1 | B *depends on*, *is caused by*, or *follows from* A |

Examples: `session:start → tool_call → session:end`, workflow steps, causal chains, dependency graphs.

#### CONTAINS (ST±2) — Part-Whole

| Direction | ST Code | Semantic |
|-----------|---------|----------|
| A → B | ST+2 | A *contains*, *surrounds*, or *generalizes* B |
| B → A | ST−2 | B *is part of*, *is inside*, or *occupies* A |

Examples: a directory → files, a session → tool calls, a group → members, spatial nesting.

#### EXPRESSES (ST±3) — Attribute / Property

| Direction | ST Code | Semantic |
|-----------|---------|----------|
| A → B | ST+3 | A *has property*, *expresses attribute*, *promises* B |
| B → A | ST−3 | B *is a property of*, *is an attribute expressed by* A |

Examples: `library_building → [old, well-stocked]`, a model expressing a capability concept, a tool having a `name` concept.

---

## Constraint Matrix

Not every combination of node type → edge type → node type is valid. The γ(3,4) rules constrain meaningful paths. **Processors MUST enforce these constraints.**

Source: SST_ENVELOPING_SPEC_REVISED.md §1.2.1 (arXiv:2506.07756)

| Source \ Edge | NEAR (ST0) | LEADS_TO (ST1) | CONTAINS (ST2) | EXPRESSES (ST3) |
|--------------|-----------|----------------|----------------|-----------------|
| **Event (e)** | e ↔ e | e → e | e → e, e → t | e → c |
| **Thing (t)** | t ↔ t | **FORBIDDEN** | t → t | t → c |
| **Concept (c)** | c ↔ c | **FORBIDDEN** | **FORBIDDEN** | c → c |

> **Validation rule:** Every edge created MUST pass a constraint check against this matrix before being committed to the graph. An edge that violates the matrix is a **specification bug**, not a runtime decision.

### Allowed Transitions (Explicit)

The following transitions are explicitly valid:

| Transition | Valid? | Constraint |
|-----------|--------|------------|
| Event → LEADS_TO → Event | ✅ | Causal chain |
| Thing → CONTAINS → Thing | ✅ | Spatial nesting |
| Thing → EXPRESSES → Concept | ✅ | Attribute expression |
| Event → EXPRESSES → Concept | ✅ | Event property |
| Concept → NEAR → Concept | ✅ | Similarity |
| Event → CONTAINS → Thing | ✅ | Activity encompassing artifact |
| Concept → EXPRESSES → Concept | ✅ | Sub-classification |
| Thing → EXPRESSES → Thing | ❌ | Things are not expressed — only concepts are |
| Concept → CONTAINS → anything | ❌ | Concepts cannot spatially contain |
| Thing → LEADS_TO → anything | ❌ | Things do not propagate via LEADS_TO |

---

## Named Constraint Rules

The following nine constraints are derived directly from the γ(3,4) typing system. C1–C4 are **matrix-level rules** (structural); C5–C9 are **classification rules** (semantic).

### Matrix-Level Rules

**C1 — NEAR is type-homogeneous**

NEAR edges ONLY connect nodes of the SAME category: Event↔Event, Thing↔Thing, Concept↔Concept. Cross-category NEAR is forbidden. This preserves the symmetry semantics: proximity only makes sense between entities of the same ontological kind.

**C2 — LEADS_TO exclusively links Events**

LEADS_TO is the temporal/causal spine — it forms "snaking causal sequences of events" (Burgess). Things and Concepts do not propagate via LEADS_TO. Things cannot be sources OR targets of LEADS_TO. This is the **hardest constraint** in the system.

**C3 — CONTAINS has asymmetric reach**

Events can contain Events (subprocess nesting) and Things (an activity encompassing an artifact). Things can contain Things (a directory containing a file). Concepts cannot contain or be contained — they are expressed, not spatially nested.

**C4 — EXPRESSES targets Concepts**

Events express Concepts (an LLM call used a model). Things express Concepts (a tool has a capability). Concepts express Concepts (sub-classification). Concepts are primarily **targets** of EXPRESSES — they are the "adjectives" of the graph.

### Classification Rules

**C5 — Things may be contained but not expressed**

A thing can be the target of a CONTAINS edge (e.g., a session contains a file artifact). But a thing is never the target of an EXPRESSES edge — things are not attributes or properties; they are autonomous agents in their own right.

**C6 — Concepts may be expressed but not contained**

Concepts are properties/attributes, not spatial members. A concept can be the target of EXPRESSES edges but cannot participate in CONTAINS edges as either source or target. Concepts exist as "virtual" agents outside physical topology.

**C7 — Concepts become realized by anchoring**

When a concept is anchored to a thing or event (e.g., via an EXPRESSES edge in context), it becomes "realized" in that context. However, the concept node itself remains invariant — only its instantiation in a particular thing/event is realized. E.g., "happiness" (concept) becomes real in "John is happy" (event that EXPRESSES happiness).

**C8 — Realized vs. unrealized states**

- A **realized state of being** is an **event** — e.g., "John was happy" (a specific occurrence at a time).
- An **unrealized state of being** is a **concept** — e.g., "happiness" (the abstract quality).
- A **realized type of thing** is a **thing** — e.g., a specific dog (Fido, ID #42).
- An **unrealized type of thing** is a **concept** — e.g., "dog" (the category).

**C9 — Verbs and anchoring**

Verbs without a subject or object are **dangling concepts** — they express potential action but are not yet instantiated. When a verb is anchored to a subject or object (things or events), it becomes an **event**. E.g., "to run" (concept) → "John ran at 9 AM" (event). This is the mechanism by which concepts are instantiated into the realized world.

---

## Common Misclassifications

The following patterns are the most frequent classification errors when applying the γ(3,4) system:

| Misclassification | Incorrect Type | Correct Type | Disambiguation Rule |
|-------------------|---------------|--------------|---------------------|
| "The library" (ambiguous) assigned as Thing when context means the *idea* of a library | Thing (t) | Concept (c) | Ask: *specific building* (t) or *general category* (c)? Use C8: unrealized type → concept. |
| "Happiness" modelled as an Event because "John experienced happiness" | Event (e) | Concept (c) | The experience is the event; happiness itself is the concept expressed. Apply C4: EXPRESSES targets concepts. |
| Dependency between two Things modelled as LEADS_TO | LEADS_TO (Thing → Thing) | CONTAINS or NEAR | Apply C2: LEADS_TO exclusively links Events. A file depending on a library is CONTAINS (membership), not causal LEADS_TO. |
| "Dog" (species concept) given a CONTAINS edge pointing to "Animal" (parent concept) | CONTAINS | EXPRESSES or NEAR | Apply C3/C6: Concepts cannot CONTAIN. Sub-classification of concepts uses EXPRESSES (c→c) or NEAR for similarity. |
| A tool's name property modelled as an EXPRESSES edge to a Thing (the name string as an artifact) | EXPRESSES → Thing | EXPRESSES → Concept | Apply C4: EXPRESSES targets Concepts. A name is a concept (label/attribute), not a Thing. |
| "Mark's appearance" classified as a Thing because it is about a physical entity | Thing (t) | Event (e) or Concept (c) | Mark's appearance is a *series of events expressing observations of descriptive concepts* (Burgess). The observations are events; the descriptive qualities are concepts. |
| A session run described as causing a tool execution merely because the execution is part of it | LEADS_TO: Event → Event | CONTAINS: Event → Event | Model part–whole membership, not causation. If modeling persisted records instead, a session log (Thing) contains a tool-call record (Thing). |

---

## Disambiguation Notation

When the type of a node or edge is uncertain during graph construction or review, use the following notation to mark ambiguity explicitly rather than forcing a premature classification.

### Node Disambiguation

Prefix uncertain nodes with `?-` followed by the most likely type code:

| Notation | Meaning | Example |
|----------|---------|---------|
| `?-e:label` | Node of uncertain type; suspected Event | `?-e:mark_appearance` |
| `?-t:label` | Node of uncertain type; suspected Thing | `?-t:library_concept` |
| `?-c:label` | Node of uncertain type; suspected Concept | `?-c:running_action` |
| `?:label` | Node of completely uncertain type | `?:document` |

### Edge Disambiguation

Mark uncertain edges with the `[?]` marker adjacent to the edge label:

| Notation | Meaning | Example |
|----------|---------|---------|
| `A -[LEADS_TO?]-> B` | Edge type suspected but not confirmed | `session -[CONTAINS?]-> file` |
| `A -[?]-> B` | Edge relationship completely unclear | `concept_a -[?]-> concept_b` |

### Graph Rendering (DOT / Graphviz)

When rendering SST graphs with uncertain elements, use `style=dashed` to visually distinguish unresolved nodes and edges from confirmed ones:

```dot
// Uncertain node
"?-e:mark_appearance" [style=dashed, color=gray, label="?-e\nmark's appearance"]

// Uncertain edge
"john" -> "?-c:happiness" [style=dashed, label="EXPRESSES[?]"]

// Confirmed elements use solid style (default)
"john_ran_9am" -> "happiness" [style=solid, label="EXPRESSES"]
```

**Rendering conventions:**
- `style=dashed` — uncertain classification, needs review
- `style=dotted` — tentative relationship, may be removed
- `color=gray` — low-confidence node or edge
- `color=red` — constraint violation flagged for correction

**Workflow:** Uncertain (`?-`) nodes and `[?]` edges should be resolved before graph finalization. Unresolved ambiguities are tracked as open questions in the investigation record. Each `?-` node must be resolved to a definitive `e`, `t`, or `c` classification before the graph is considered authoritative.

---

## Quick Reference Summary

```
Node types:   e (Event, realized, timelike)
              t (Thing, realized, spacelike)
              c (Concept, unrealized, virtual)

Edge types:   ST0  NEAR       — symmetric proximity (same-category only)
              ST±1 LEADS_TO   — causal/temporal (Events only)
              ST±2 CONTAINS   — part-whole (no Concept source/target)
              ST±3 EXPRESSES  — property attribution (targets Concepts)

γ(3,4) map:  Γ(N, L) ↦ γ(3, 4)

Forbidden:    Thing → LEADS_TO → *
              Concept → LEADS_TO → *
              * → LEADS_TO → Thing
              * → LEADS_TO → Concept
              Concept → CONTAINS → *
              * → CONTAINS → Concept
              * → EXPRESSES → Event
              * → EXPRESSES → Thing
              NEAR across node categories (e ↔ t, e ↔ c, t ↔ c)
```

---

*Cross-reference: SST_DEFINITIONS.md (full 155 lines), SST_ENVELOPING_SPEC_REVISED.md §1.1–1.2.1 (lines 1–92). Constraint matrix derived from Burgess arXiv:2506.07756.*

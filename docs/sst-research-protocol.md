# SST Research Protocol

This document defines the methodology for the **domain-researcher agent** when gathering raw domain knowledge for Semantic Spacetime (SST) knowledge-graph construction. It specifies what to observe, how to query, how to structure output, and how to handle ambiguity.

---

## Grounding Principles

This protocol follows three field-tested principles from integration work (see `PROCESS_PRINCIPLES.md`):

- **P2 — Real System First**: Observe the domain as it actually behaves, not as a specification or model claims it should. Gather evidence before drawing type conclusions.
- **P3 — Inspect Actual Data**: Surface concrete examples and instances; do not rely solely on abstract descriptions or test-result summaries.
- **P5 — Extract Fixtures From Real Data**: Record verbatim examples, quotations, and real-world instances. Do not synthesize data that can be observed directly.

---

## Research Questions

For any target domain, the domain-researcher agent must produce observations across **four categories**. Each category maps to a different dimension of the SST type system.

---

### 1. Candidate Entities

Identify every named, addressable thing in the domain that could become a node in the knowledge graph. For each candidate, record preliminary type hints using SST's node classification:

| Field | Description |
|-------|-------------|
| `name` | The entity as named in the source material (use the domain's own terminology) |
| `timelike?` | Could this be an **Event (e)**? — a temporary, process-like phenomenon that unfolds over time (e.g., a race, a meeting, a policy lifecycle) |
| `spacelike?` | Could this be a **Thing (t)**? — a persistent, snapshot-like physical or manifest entity (e.g., a building, a person's body, a data record) |
| `virtual?` | Could this be a **Concept (c)**? — an invariant, unrealized role, quality, or intention that cannot be created or destroyed (e.g., authority, happiness, the idea of a category) |
| `ambiguous?` | Is the entity genuinely ambiguous across SST types depending on context? (e.g., "the library" might be a Thing or an Event depending on whether we mean the building or the service it provides) |

**Goal**: List every candidate. Do not resolve ambiguity here. Note all possibilities.

**Observation cue**: natural language often uses the same word for both a process and a thing (e.g., "the meeting" means the event of meeting *and* the abstract concept of it). Capture both uses.

---

### 2. Candidate Relationships

Identify every directional connection between entities that is meaningful in the domain. For each candidate relationship, record:

| Field | Description |
|-------|-------------|
| `source` | The entity the relationship originates from |
| `target` | The entity the relationship points to |
| `causal?` | Does the source entity cause, enable, or produce the target? (e.g., "infection causes fever") |
| `containment?` | Does the source entity contain, encompass, or scope the target? (e.g., "department contains employees") |
| `attributive?` | Does the relationship assign a property, quality, or role to the entity? (e.g., "person has role manager") |
| `symmetric?` | Is the relationship the same in both directions? (e.g., "is adjacent to") |

**Goal**: Capture directionality even if uncertain. Note whether the relationship appears causal, structural, descriptive, or definitional.

**Observation cue**: verbs in domain descriptions often signal relationship type. "causes", "contains", "is a", "has", "depends on", "precedes", "is part of" each suggest a different SST link type.

---

### 3. Temporal Markers

Identify every element in the domain that signals time, process, or change. SST's timelike (Event) nodes are defined by their temporal nature, so temporal markers help classify entities and relationships.

Observe and record:

| Sub-type | Description | Examples |
|----------|-------------|---------|
| **Events** | Named occurrences with a start, duration, or end | "the election", "project launch", "system failure" |
| **Durations** | Spans of time associated with entities or processes | "three-year term", "response latency", "contract period" |
| **Sequences** | Ordered progressions of states or steps | "onboarding stages", "approval workflow", "disease progression" |
| **State changes** | Points at which an entity transitions from one state to another | "account activation", "certification expiry", "version release" |

**Goal**: Build an explicit inventory of temporal elements. This drives the assignment of Event (e) type to nodes and the identification of process-oriented relationships.

---

### 4. Scale Boundaries

Identify where the domain naturally partitions into levels of granularity or containment hierarchies. SST models scope through containment links; scale boundaries reveal where those links are needed.

Observe and record:

| Sub-type | Description | Examples |
|----------|-------------|---------|
| **Part-whole** | One entity physically or logically composes another | "engine is part of vehicle", "chapter is part of book" |
| **Scope hierarchies** | One entity administratively, organizationally, or conceptually encompasses another | "team is within department", "subdomain within domain" |
| **Aggregation levels** | The domain uses multiple levels of abstraction (individual, group, system, ecosystem) | micro vs macro economics; cell, tissue, organ, organism |

**Goal**: Determine the natural "zoom levels" of the domain. These reveal the containment links and the hierarchy structure needed in the graph.

---

## Perplexity Query Strategy

Use **five progressive queries** to gather domain evidence systematically. Each query is targeted at a specific observation category; later queries refine what earlier queries surface.

### Query 1 — Broad Entities

**Purpose**: Discover the main participants, objects, and actors in the domain.

**Template**:
```
What are the primary entities, actors, objects, and participants in [domain]?
List the key named things — physical, abstract, and organizational.
For each, note whether it is an ongoing process/event, a persistent physical object, or an abstract concept or role.
```

**Output to capture**: Entity names, brief descriptions, initial type hints.

---

### Query 2 — Temporal Structure

**Purpose**: Surface the processes, lifecycles, and event sequences in the domain.

**Template**:
```
What processes, events, lifecycles, and time-bounded phenomena exist in [domain]?
What changes over time? What has a beginning, middle, or end?
What sequences or workflows structure activity in this domain?
```

**Output to capture**: Temporal markers (events, durations, sequences, state changes) and which entities are involved in each.

---

### Query 3 — Spatial Structure

**Purpose**: Surface the containment hierarchies, scope boundaries, and part-whole relationships.

**Template**:
```
How is [domain] organized spatially, hierarchically, or structurally?
What contains what? What is part of what?
What are the levels of scale or granularity — from the smallest unit to the largest system?
```

**Output to capture**: Scale boundaries (part-whole, scope hierarchies, aggregation levels).

---

### Query 4 — Attributes and Qualities

**Purpose**: Identify the properties, roles, and qualities that entities carry, which will become Concept (c) nodes and attributive relationships.

**Template**:
```
What properties, qualities, roles, statuses, and attributes are important in [domain]?
What makes one [entity] different from another of the same type?
What classifications, categories, or types are used to describe [domain] entities?
```

**Output to capture**: Candidate virtual/Concept nodes, attribute relationship patterns.

---

### Query 5 — Ambiguities and Edge Cases

**Purpose**: Surface domain elements whose SST type is genuinely unclear, or where the domain uses the same term in multiple senses.

**Template**:
```
In [domain], are there concepts or entities that are hard to classify?
Are there terms used both as events (things that happen) and as things (persistent objects)?
Are there entities that exist only as ideas or roles, with no physical instantiation?
What are the boundary cases or definitional disputes in [domain]?
```

**Output to capture**: Ambiguous entities, contextual factors that resolve type, multi-sense terms.

---

## Structured Output Format

The domain-researcher agent MUST return a single YAML document conforming to this schema. This document becomes the input to the SST modeling agents.

```yaml
domain:
  name: "<domain name>"
  description: "<one-paragraph summary of the domain>"
  sources:
    - "<URL or document title used as primary source>"
    - "<additional sources>"

entities:
  - name: "<entity name>"
    type_hint: "<timelike | spacelike | virtual | ambiguous>"
    type_evidence: "<quote or observation supporting the type hint>"
    ambiguity_notes: "<if ambiguous: describe both interpretations and what context determines the type>"

relationships:
  - source: "<entity name>"
    target: "<entity name>"
    type_hint: "<causal | containment | attributive | symmetric | ambiguous>"
    direction: "<forward | bidirectional>"
    semantic_hint: "<brief description of what this relationship means in the domain>"
    evidence: "<quote or observation from sources>"

temporal_markers:
  - name: "<marker name>"
    type: "<event | duration | sequence | state_change>"
    entities_involved:
      - "<entity name>"
    description: "<what this temporal element represents in the domain>"
    evidence: "<source quote or observation>"

scale_boundaries:
  - container: "<containing entity>"
    members:
      - "<contained entity or class>"
    type: "<part_whole | scope_hierarchy | aggregation_level>"
    description: "<what this boundary means in the domain>"
    evidence: "<source quote or observation>"
```

### Schema Notes

- **`type_hint`**: Always a preliminary observation. Modeling agents will apply the full SST classification criteria to finalize types.
- **`type_evidence`**: A direct quote or concrete observation, following **P3 (Inspect Actual Data)**. Do not paraphrase what you think the source means — record what it says.
- **`evidence`**: Same as above. Every relationship and temporal marker needs a grounding source.
- **`sources`**: Every source consulted must be listed under `domain.sources`, following **P5 (Extract Fixtures From Real Data)**.

---

## Handling Ambiguity

The domain-researcher agent is an **observer**, not a classifier. When the SST type of an entity or relationship is genuinely unclear, the correct action is to **flag the ambiguity** and record all interpretations — not to pick one.

**Rules for ambiguous observations:**

1. **Record all interpretations**: For each ambiguous entity, list every plausible SST type and the evidence that supports each.

2. **Note context that determines type**: Often the type depends on how the entity is being used. For example, "the library" as a building is spacelike (Thing), but "the library service" as an ongoing provision is timelike (Event). Note the contextual signals that would distinguish them.

3. **Mark with `type_hint: ambiguous`**: Do not assign a definitive type. Set `type_hint: ambiguous` and populate `ambiguity_notes` with both interpretations.

4. **Modeling agents resolve, researcher observes**: Type resolution is the responsibility of the SST modeling agents (type-assigner, relationship-mapper). The domain-researcher's job is to surface ambiguities faithfully, not to resolve them.

**Example:**
```yaml
entities:
  - name: "The Election"
    type_hint: ambiguous
    type_evidence: "Sources refer to 'the election' both as an event (the process of voting) and as an institution (the election commission as an ongoing body)."
    ambiguity_notes: >
      Interpretation 1 (timelike/Event): the election as the voting event — has a start date, end date, and outcome.
      Interpretation 2 (spacelike/Thing): the election infrastructure — the persistent set of systems, staff, and rules.
      Context that resolves: if the sentence is about what happened on election day → Event. If about the body that administers elections → Thing or Concept.
```

---

## Quality Criteria

A completed domain research document is considered **ready for modeling** only when all of the following criteria are satisfied:

| Criterion | Check |
|-----------|-------|
| Every significant entity in the domain is listed in `entities` | All entities listed |
| Every significant relationship between entities is listed in `relationships` | All relationships listed |
| Temporal markers are explicit (no temporal element left implicit or embedded in entity descriptions only) | Temporal markers explicit |
| Scale boundaries are explicit (no containment or hierarchy left implicit) | Scale boundaries explicit |
| Ambiguities are flagged with `type_hint: ambiguous` and both interpretations recorded | Ambiguities flagged |
| Sources are cited for every entity, relationship, and temporal marker | Sources cited |
| The YAML document is well-formed and validates against the schema above | YAML valid |

**A document that leaves ambiguity unrecorded is not ready.** Modeling agents will produce incorrect graphs if they are not aware of the researcher's uncertainty.

---

## Reference: SST Node Types

For quick reference during research, the three SST node types are:

| Type | Label | Nature | Examples |
|------|-------|--------|---------|
| **Event (e)** | Timelike | Temporary, realized phenomenon that unfolds or changes over time | A meeting, a policy lifecycle, a disease episode |
| **Thing (t)** | Spacelike | Persistent, realized physical or manifest entity; exists as a snapshot | A building, a person's body, a data record |
| **Concept (c)** | Virtual | Invariant, unrealized idea, role, or intention; cannot be created or destroyed | Authority, happiness, the abstract idea of a category |

The distinction between realized and unrealized is the most common source of ambiguity: are we referring to the actual object/event, or to the *idea* of it?

---

*This protocol is part of the SST Knowledge Foundation pipeline. For node classification criteria see `docs/sst-type-system.md`. For relationship typing see `docs/sst-edge-semantics.md`.*

# Knowledge Design Patterns

This document is the authoritative reference for knowledge system design patterns.
It is loaded on-demand by the `knowledge-designer-expert` agent.

> **Status**: Seed document — patterns to be populated during development.
> Reference this file during expert consultations; expand as new patterns are validated.

---

## Pattern Categories

### Structural Patterns

Patterns for organizing knowledge entities and their relationships.

#### P-001: Faceted Classification

**Problem**: Deep hierarchical taxonomies become brittle as knowledge grows. Items often
belong to multiple categories, making placement decisions painful.

**Solution**: Classify entities by multiple independent facets (dimensions) rather than
a single hierarchy. Each facet answers a different question about the entity.

**Structure**:
```yaml
facets:
  - domain: [engineering, product, operations, legal]
  - type: [decision, procedure, reference, concept]
  - audience: [engineers, managers, newcomers, experts]
  - status: [current, deprecated, draft, archived]
```

**Best for**: Documentation systems, wikis, reference libraries with diverse content
**Worst for**: Small systems (<200 items) where overhead isn't justified
**Trade-off**: More flexible than hierarchies but requires consistent facet application

---

#### P-002: Atomic Knowledge Units

**Problem**: Long monolithic documents are hard to link, reuse, and query. They mix
concepts, procedures, and context in ways that resist structured use.

**Solution**: Break knowledge into atomic units — the smallest piece that is self-contained
and independently useful. Each unit has a single clear purpose.

**Structure**:
```yaml
knowledge_atom:
  id: <slug>
  type: concept | procedure | reference | decision | example
  title: <one clear claim or topic>
  body: <explanation — ideally < 400 words>
  links:
    - target: <other-atom-id>
      relationship: supports | contradicts | elaborates | precedes | requires
  tags: [<facets>]
  created: <date>
  last_reviewed: <date>
```

**Best for**: Second brain systems, Zettelkasten, team knowledge bases, AI retrieval
**Worst for**: Long narrative content that requires sequential reading
**Trade-off**: High granularity enables linking but requires discipline to maintain atomicity

---

#### P-003: Hub-and-Spoke Maps

**Problem**: Flat lists of atomic notes become hard to navigate without clear entry points
or organizing structure above the atom level.

**Solution**: Create hub notes (Maps of Content / MOCs) that aggregate and contextualize
groups of atomic notes. Hubs don't contain knowledge themselves — they provide navigation.

**Structure**:
```
domain-hub.md
├── Links to: concept-a, concept-b, concept-c (peer concepts)
├── Links to: how-to-x, how-to-y (procedures in this domain)
├── Links to: decision-001, decision-002 (decisions that shaped this domain)
└── Links to: sub-domain-hub-a, sub-domain-hub-b (nested maps)
```

**Best for**: Personal knowledge management, research systems, large wikis
**Worst for**: Machine-queried systems where hub structure adds navigational overhead

---

### Relationship Patterns

Patterns for modeling how knowledge entities connect.

#### P-010: Typed Relationships

**Problem**: Generic "related to" links carry no semantic meaning. As a knowledge base
grows, untyped links become noise rather than signal.

**Solution**: Define a small, stable set of relationship types. Each relationship type
has a clear definition and is directional.

**Core relationship vocabulary** (start here, add only what your domain needs):
```yaml
relationship_types:
  supports: "A provides evidence or reasoning for B"
  contradicts: "A conflicts with or refutes B"
  elaborates: "A is a more detailed treatment of B"
  precedes: "A must be understood before B"
  requires: "A cannot be applied without B"
  implements: "A is a concrete instantiation of B"
  replaces: "A supersedes B (B is deprecated)"
  exemplifies: "A is an example of B"
```

**Trade-off**: More expressive but requires consistent application. Start with 4-5 types,
expand only when you find yourself adding "other" or "misc" links regularly.

---

### Evolution Patterns

Patterns for designing knowledge systems that age well.

#### P-020: Evergreen Pruning Protocol

**Problem**: Knowledge bases accumulate stale, outdated, or superseded content. Over time,
users can't distinguish current from historical, reducing trust in the whole system.

**Solution**: Treat knowledge atoms as living documents with explicit lifecycle states.
Build a review cadence into the system's operating model.

**Lifecycle states**:
```yaml
status:
  draft: "Being developed — not yet reliable"
  current: "Reviewed and trusted — use this"
  needs_review: "Flagged for verification — check before relying on"
  deprecated: "Superseded by newer content — see [replacement]"
  archived: "Historical record only — no longer operational"
```

**Operating protocol**:
- All atoms start as `draft`
- Promotion to `current` requires explicit review
- Set `needs_review` on a time trigger (e.g., 6 months for procedures, 12 months for concepts)
- Never delete — deprecate with a replacement link

---

## Anti-Patterns

### AP-001: The Taxonomy Trap

**Description**: Building a rigid hierarchical taxonomy as the first step, before
understanding the actual content and use cases. The taxonomy then constrains what can
be expressed rather than organizing what exists.

**Symptom**: Items that don't fit anywhere; debates about placement; "misc" categories
that grow unboundedly.

**Fix**: Start with flat tagging. Let taxonomy emerge from actual usage. Formalize only
the structure that proves stable over time.

---

### AP-002: Schema Overengineering

**Description**: Designing a complex schema with many required fields before any content
exists. The overhead of compliance kills adoption, and the schema doesn't match real content.

**Symptom**: Lots of empty fields; knowledge workers adding placeholder values to satisfy
required fields; templates that nobody follows.

**Fix**: Start with 3-4 fields maximum. Add fields only when you find yourself consistently
wanting the same information that isn't captured.

---

### AP-003: Siloed Islands

**Description**: Different teams or domains maintain separate knowledge bases with no
cross-linking. The same concepts are defined and maintained multiple times with increasing
drift.

**Symptom**: Conflicting definitions; "that's in the other team's wiki"; duplication
discovered only when it diverges.

**Fix**: Identify shared foundational concepts and host them in a canonical location.
Other domains reference (link to) rather than redefine.

---

## Patterns Index

| ID | Name | Category | Maturity |
|----|------|----------|---------|
| P-001 | Faceted Classification | Structural | Seed |
| P-002 | Atomic Knowledge Units | Structural | Seed |
| P-003 | Hub-and-Spoke Maps | Structural | Seed |
| P-010 | Typed Relationships | Relationship | Seed |
| P-020 | Evergreen Pruning Protocol | Evolution | Seed |
| AP-001 | The Taxonomy Trap | Anti-Pattern | Seed |
| AP-002 | Schema Overengineering | Anti-Pattern | Seed |
| AP-003 | Siloed Islands | Anti-Pattern | Seed |

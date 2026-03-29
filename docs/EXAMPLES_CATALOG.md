# Knowledge Design Examples Catalog

Working examples of knowledge systems designed using this bundle's patterns.
Used by `knowledge-designer-expert` as concrete reference material.

> **Status**: Seed document — examples to be added as the bundle matures.

---

## Example Categories

- **Personal Knowledge Management** — Second brain, research, note-taking
- **Team / Engineering Knowledge** — Runbooks, ADRs, technical wikis
- **Product Documentation** — User guides, API references, how-tos
- **Domain Ontologies** — Formal concept models for specific domains
- **Enterprise KM** — Org-wide knowledge bases, expertise directories

---

## E-001: Engineering Team Knowledge Base

**Context**: A 20-person engineering team with growing internal documentation (200+ pages),
no consistent structure, low discoverability.

**Goal**: A searchable, linkable knowledge base that new engineers can onboard from and
experienced engineers actively maintain.

**Pattern Applied**: P-001 (Faceted Classification) + P-002 (Atomic Knowledge Units)

**Structure Designed**:
```yaml
facets:
  domain: [frontend, backend, infrastructure, security, data, process]
  type: [architecture-decision, runbook, concept, how-to, reference, postmortem]
  audience: [engineer, team-lead, newcomer]
  status: [current, needs-review, deprecated]

atom_schema:
  required: [title, type, domain, status]
  optional: [audience, tags, related, supersedes]
  body_max: 800 words
```

**Outcomes**:
- New engineers find onboarding paths via audience:newcomer filter
- Postmortems linkable to runbooks via "spawned" relationship
- Architecture decisions linkable to the code they governed

**Lessons**:
- Status facet was the most valuable addition — previously unclear what was current
- "process" domain needed to be split into "team-process" and "engineering-process"
- Audience facet had low adoption — simplified to a boolean newcomer-friendly flag

---

## E-002: Personal Research Second Brain

**Context**: A researcher managing notes across multiple projects, papers, and domains.
~500 notes after 2 years, growing fragmentation, difficulty seeing connections.

**Goal**: A linked atomic note system where connections between ideas are first-class.

**Pattern Applied**: P-002 (Atomic Knowledge Units) + P-003 (Hub-and-Spoke Maps)

**Structure Designed**:
```yaml
note_types:
  literature: "Claims extracted from specific sources — linked to source"
  permanent: "Own distilled understanding — synthesized from literature notes"
  project: "Notes active in a specific project — archived when project completes"
  hub: "Maps of Content — navigation only, no original content"

link_types: [supports, contradicts, elaborates, inspires]

filing_rule:
  - All new notes start as literature or project
  - Permanent notes are written when the same idea appears in 3+ sources
  - Hub notes created when a topic accumulates 10+ permanent notes
```

**Outcomes**:
- Connections between previously siloed domains became visible
- Permanent notes formed the foundation for writing output
- Hub notes replaced the failed folder hierarchy

**Lessons**:
- "Inbox" state needed before literature/permanent distinction
- Date-based IDs (Zettelkasten-style) caused naming anxiety — switched to slugs
- Hub notes benefit from explicit "questions this map answers" metadata

---

## Template: Starting a New Knowledge System

Use this when designing from scratch:

```markdown
## Knowledge System Design Brief

### Purpose
What problem does this knowledge system solve?
Who are the primary users?

### Content Inventory (if existing)
- Rough item count:
- Current format(s):
- Biggest pain point:

### Access Patterns
How will users get to the knowledge they need?
- [ ] Search by keyword
- [ ] Browse by category
- [ ] Follow links from known items
- [ ] Structured queries (e.g., "all decisions about X")
- [ ] Onboarding paths for new users

### Growth Expectations
- Current: [N] items
- 1 year: [N] items
- Longevity: [months / years]

### Constraints
- Tools available:
- Team size maintaining it:
- Review cadence possible:

### Recommended Pattern(s)
[To be filled by knowledge-architect]
```

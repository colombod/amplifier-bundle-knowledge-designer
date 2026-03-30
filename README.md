# amplifier-bundle-knowledge-designer

AI-assisted knowledge system design — extract, structure, and architect knowledge bases
using Semantic Spacetime (SST) γ(3,4) as the formal modeling foundation.

---

## What This Provides

- **SST domain modeling pipeline** — Research a domain, produce parallel prescriptive + diagnostic
  models, reconcile with the Parallax pattern, investigate divergences, and output a validated
  SST-conformant DOT diagram + design document
- **Knowledge extraction and architecture** — Generic agents for extracting structured knowledge
  from source material and designing taxonomies, schemas, and knowledge graphs
- **Composable behavior** — Add the full capability to any bundle in one line

---

## Quick Start

### Recommended: add the behavior to your session

Installs knowledge design capability on top of your current bundle. Works with any active bundle:

```bash
# Install once
amplifier bundle add --app "git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main#subdirectory=behaviors/knowledge-designer.yaml"

# Then use in any session
amplifier
```

Your assistant now has all 9 knowledge design agents available in every session.

### Add to `~/.amplifier/settings.yaml`

```yaml
includes:
  - bundle: "git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main#subdirectory=behaviors/knowledge-designer.yaml"
```

### Full bundle (standalone)

```bash
# Install as primary bundle
amplifier bundle add --app git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main#subdirectory=behaviors/knowledge-designer.yaml
```

### Run once without installing

```bash
amplifier run --bundle git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main "Model the healthcare billing domain using SST"
```

---

## What You Can Do

**SST domain modeling:**
```
"Research the e-commerce checkout domain and model it using SST"
"Run the full SST pipeline on the supply chain logistics domain"
"Review this existing taxonomy through the SST lens — find misclassifications"
"Investigate whether 'Purchase' is an Event or a Thing in SST"
```

**Knowledge extraction and design:**
```
"Extract the key concepts and relationships from this architecture document"
"Help me design a taxonomy for my engineering team's internal knowledge base"
"Should I use a flat tag system or a hierarchy for my research notes?"
"Our docs wiki has 500 pages and poor discoverability — redesign the structure"
```

---

## Agents

### SST Pipeline (Semantic Spacetime γ(3,4))

| Agent | Tier | Purpose |
|-------|------|---------|
| `knowledge-designer:domain-researcher` | 1 — Input | Deep domain research via Perplexity + local sources → structured observations |
| `knowledge-designer:sst-prescriptive-modeler` | 2 — Parallel | Fresh classification: domain entities → Event/Thing/Concept + edge types |
| `knowledge-designer:sst-diagnostic-analyzer` | 2 — Parallel | SST lens on existing structures: surfaces misclassifications + constraint violations |
| `knowledge-designer:sst-reconciler` | 3 — Reconcile | Convergence DOT + D-NN divergence register; runs twice (pre + post investigation) |
| `knowledge-designer:sst-constraint-investigator` | 3 — Resolve | One D-NN per invocation: targeted investigation → verdict with rule citations |
| `knowledge-designer:sst-knowledge-expert` | 4 — Oracle | Full γ(3,4) spec, constraint matrix, ontology comparison; context sink |

### Generic Knowledge Design

| Agent | Purpose |
|-------|---------|
| `knowledge-designer:knowledge-extractor` | Extracts structured knowledge from documents, codebases, conversations |
| `knowledge-designer:knowledge-architect` | Designs taxonomies, schemas, and knowledge system structures |
| `knowledge-designer:knowledge-designer-expert` | Expert methodology consultant; context sink for KM patterns and examples |

---

## Recipes

| Recipe | Use When |
|--------|---------|
| `sst-full-pipeline` | Full Parallax-quality SST modeling with approval gate and D-NN investigation |
| `sst-quick-sketch` | Fast prescriptive-only draft for domains you know well |
| `sst-diagnostic-review` | Audit an existing knowledge structure against SST |

Run a recipe:
```
amplifier tool invoke recipes operation=execute \
  recipe_path=knowledge-designer:recipes/sst-full-pipeline.yaml \
  context='{"domain_topic": "healthcare billing"}'
```

---

## Modes

| Mode | Phase | Enforcement |
|------|-------|-------------|
| `domain-exploration` | Discovery | Constraint violations = warnings; output marked `draft` |
| `sst-modeling` | Classification | Constraint violations = hard errors; all nodes/edges must be typed |
| `disambiguation` | Conflict resolution | D-NNs never dropped; both claims preserved until resolved |
| `validation` | Audit | Read-only; findings report; passing model marked `verified` |

---

## Composing in Your Bundle

Add knowledge design capability to any bundle in one line:

```yaml
# In your bundle.md or behavior YAML
includes:
  - bundle: "git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main#subdirectory=behaviors/knowledge-designer.yaml"
```

All 9 agents and context files are layered on top of your existing bundle. No session config
or provider declarations are added — the behavior is purely additive.

---

## Bundle Structure

```
amplifier-bundle-knowledge-designer/
├── bundle.md                          # Root entry point (thin bundle pattern)
├── behaviors/
│   └── knowledge-designer.yaml       # Composable capability — 9 agents + awareness
├── agents/
│   ├── domain-researcher.md          # Tier 1: research
│   ├── sst-prescriptive-modeler.md   # Tier 2: forward classification
│   ├── sst-diagnostic-analyzer.md    # Tier 2: diagnostic analysis
│   ├── sst-reconciler.md             # Tier 3: dual-pass reconciliation
│   ├── sst-constraint-investigator.md # Tier 3: D-NN resolution
│   ├── sst-knowledge-expert.md       # Tier 4: context sink oracle
│   ├── knowledge-extractor.md        # Generic: extraction specialist
│   ├── knowledge-architect.md        # Generic: structure design
│   └── knowledge-designer-expert.md  # Generic: methodology expert (context sink)
├── context/
│   ├── sst-awareness.md              # Thin root-session pointer
│   ├── sst-design-principles.md      # 6 clarity-first standing rules
│   ├── sst-type-system-reference.md  # Compact γ(3,4) quick-reference
│   ├── sst-dot-rendering-guide.md    # DOT behavioral guidance
│   ├── mode-domain-exploration.md    # Discovery phase instructions
│   ├── mode-sst-modeling.md          # Strict classification instructions
│   ├── mode-disambiguation.md        # Conflict resolution instructions
│   ├── mode-validation.md            # Audit instructions
│   ├── knowledge-designer-instructions.md
│   └── knowledge-designer-awareness.md
├── docs/                             # Reference documentation (shipped)
│   ├── sst-type-system.md            # Full γ(3,4) specification
│   ├── sst-edge-semantics.md         # Controlled semantic label vocabulary
│   ├── sst-dot-renderer.md           # DOT shape vocabulary + legend template
│   ├── sst-research-protocol.md      # Domain research methodology
│   ├── sst-reconciliation-protocol.md # D-NN register and lifecycle
│   ├── KNOWLEDGE_DESIGN_PATTERNS.md  # General KM patterns
│   ├── EXAMPLES_CATALOG.md           # Working examples
│   └── GUIDE.md                      # Full usage guide
└── recipes/
    ├── sst-full-pipeline.yaml
    ├── sst-quick-sketch.yaml
    └── sst-diagnostic-review.yaml
```

---

## Design Principles

- **Thin bundle** — Root session loads only two thin awareness files (~700 tokens). Heavy docs
  load only inside expert agents (context sink pattern).
- **Abstract-first** — Agents reason in SST semantic types; DOT is a rendering, not the model.
- **Parallax quality** — Two independent modeling perspectives (prescriptive + diagnostic);
  disagreements surface as D-NN divergences for targeted investigation.
- **Clarity before completeness** — An untyped node is better than a wrongly typed node.
  An open D-NN is better than a silently resolved contradiction.
- **Composable** — The behavior adds capability without touching providers, session config,
  or your existing bundle instructions.

---

## License

MIT

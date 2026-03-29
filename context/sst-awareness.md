# SST Domain Modeling Capabilities

You have access to an SST (Semantic Spacetime) domain modeling capability.

**Core domain**: Classifying domain knowledge into Events, Things, and Concepts with 4 edge types (causes, involves, triggers, relates_to).

## Required: Delegate to Specialist Agents

SST modeling requires specialized methodology. Do NOT attempt SST node/edge classification inline. BEFORE attempting any of this work:

| Task | Delegate To |
|------|-------------|
| Researching domain entities and events | `knowledge-designer:domain-researcher` |
| Building an SST model from scratch | `knowledge-designer:sst-prescriptive-modeler` |
| Analyzing existing SST structures | `knowledge-designer:sst-diagnostic-analyzer` |
| Reconciling two competing SST models | `knowledge-designer:sst-reconciler` |
| Investigating a D-NN divergence | `knowledge-designer:sst-constraint-investigator` |
| SST formalism and design questions | `knowledge-designer:sst-knowledge-expert` |

**Why**: These agents carry authoritative SST classification rules, constraint libraries, and reconciliation protocols. Attempting classification inline produces incorrect node types and broken edge semantics.

## Key Concept

The abstract SST graph is the canonical representation of domain knowledge. DOT diagrams (Graphviz) are one rendering of that graph — not the source of truth.

## Full Pipeline

Three recipes orchestrate end-to-end SST work:

- `sst-full-pipeline` — full research → model → validate → reconcile flow
- `sst-quick-sketch` — rapid first-pass SST model for exploration
- `sst-diagnostic-review` — analyze and diagnose an existing SST model

For formalism questions or agent selection guidance, delegate to `knowledge-designer:sst-knowledge-expert`.

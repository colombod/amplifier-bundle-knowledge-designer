# amplifier-bundle-knowledge-designer

AI-assisted knowledge system design — extract, structure, and architect knowledge bases.
An [Amplifier](https://github.com/microsoft/amplifier) bundle.

> **Private bundle** — under active development.

---

## What It Does

This bundle provides three specialist AI agents for knowledge system work:

| Agent | Purpose |
|-------|---------|
| **knowledge-extractor** | Pulls structured knowledge from raw source material |
| **knowledge-architect** | Designs taxonomies, schemas, and knowledge system structures |
| **knowledge-designer-expert** | Expert methodology consultant and design validator |

---

## Load the Bundle

```bash
amplifier run --bundle git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main
```

---

## Quick Examples

```
"Extract the key concepts from this document: [doc]"
"Help me design a taxonomy for my engineering team's internal knowledge base"
"Should I use a flat tag system or a hierarchy for my research notes?"
"Our docs wiki has 500 pages and poor discoverability — help me redesign the structure"
```

---

## Structure

```
amplifier-bundle-knowledge-designer/
├── bundle.md                          # Root entry point (thin bundle)
├── behaviors/
│   └── knowledge-designer.yaml       # Composable capability
├── agents/
│   ├── knowledge-extractor.md        # Extraction specialist
│   ├── knowledge-architect.md        # Structure design specialist
│   └── knowledge-designer-expert.md  # Expert consultant (context sink)
├── context/
│   ├── knowledge-designer-instructions.md   # Root session instructions
│   └── knowledge-designer-awareness.md      # Thin awareness pointer
└── docs/                             # Product documentation (ships with bundle)
    ├── GUIDE.md                      # Full usage guide
    ├── KNOWLEDGE_DESIGN_PATTERNS.md  # Patterns reference (loaded by expert agent)
    └── EXAMPLES_CATALOG.md          # Working examples catalog
```

---

## Design Principles

- **Thin bundle** — Delegates everything through specialist agents; root session stays lean
- **Context sink** — Heavy docs only load inside the expert agent, not the root session
- **Composable** — Add knowledge design capability to any bundle via `behaviors/knowledge-designer.yaml`
- **Patterns-driven** — All design guidance backed by the patterns reference, not ad-hoc advice

---

## Development

This bundle is developed in the `amplifier-knowledge-extractor` workspace.
Design documents and plans live in `../docs/plans/` (workspace-level).
The `docs/` folder in this repo ships as product documentation.

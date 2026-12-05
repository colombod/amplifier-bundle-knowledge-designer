# Knowledge Designer — Usage Guide

`amplifier-bundle-knowledge-designer` is an Amplifier bundle that provides AI-assisted
knowledge system design capabilities. It helps you extract, structure, and architect
knowledge bases — from personal note-taking systems to enterprise knowledge graphs.

---

## Quick Start

### Load the Bundle

```bash
amplifier run --bundle git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main
```

### What You Can Do

**Extract knowledge from sources:**
```
"Extract the key concepts and relationships from this architecture document: [doc]"
"I have these 15 meeting notes — pull out the recurring decisions and action patterns"
"Parse this codebase README and extract the design decisions and constraints"
```

**Design a knowledge system:**
```
"Help me design a taxonomy for my engineering team's internal docs"
"I want to build a second brain — what structure should I use?"
"Our support knowledge base is growing — how should we restructure it for scale?"
```

**Get methodology guidance:**
```
"Should I use a flat tag system or a hierarchy for my research notes?"
"What's the difference between a taxonomy and an ontology, and which do I need?"
"How do I model bidirectional relationships in a knowledge graph?"
```

---

## Three specialists for general knowledge design

For guided SST curation, the modeling agents, modes, recipes, and workspace setup are described in the [main guide](../README.md). The three specialists below also work independently of an SST pipeline.

### knowledge-extractor

**Use when**: You have source material and want to pull structured knowledge out of it.

The extractor understands:
- Documents, articles, papers
- Codebases and technical specs
- Conversations, meeting transcripts, support tickets
- Unstructured text in any format

Output is always structured (YAML/JSON) with provenance so you know where each piece came from.

### knowledge-architect

**Use when**: You want to design or redesign the *structure* of a knowledge system — not fill it with content.

The architect will:
- Surface your access patterns and use cases before designing
- Propose multiple design options with concrete trade-offs
- Produce a schema or taxonomy outline you can implement immediately
- Design a migration path if you're restructuring existing content

### knowledge-designer-expert

**Use when**: You have methodology questions, want to validate a design, or need guidance
on which approach fits your situation.

The expert has authoritative knowledge of:
- Knowledge engineering patterns and anti-patterns
- Popular frameworks (Zettelkasten, PARA, MOC, ontology standards)
- Enterprise vs. personal knowledge management trade-offs
- Knowledge graph design and linked data modeling
- How knowledge systems fail and how to design for longevity

---

## General knowledge design files (selected)

```
amplifier-bundle-knowledge-designer/
├── bundle.md                          # Root entry point (thin)
├── behaviors/
│   └── knowledge-designer.yaml       # Composable capability
├── agents/
│   ├── knowledge-extractor.md        # Extraction specialist
│   ├── knowledge-architect.md        # Structure design specialist
│   └── knowledge-designer-expert.md  # Expert consultant (context sink)
├── context/
│   ├── knowledge-designer-instructions.md   # Root session guidance
│   └── knowledge-designer-awareness.md      # Thin awareness pointer
└── docs/                             # This folder — product documentation
    ├── GUIDE.md                      # This file
    ├── KNOWLEDGE_DESIGN_PATTERNS.md  # Patterns reference
    └── EXAMPLES_CATALOG.md          # Working examples
```

---

## Composing Into Your Own Bundle

You can add knowledge design capability to any bundle via the behavior:

```yaml
includes:
  - bundle: git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main#subdirectory=behaviors/knowledge-designer.yaml
```

This adds the general and SST specialists, modes, and recipe capability without replacing your host's root instructions.

---

## Contributing

This is a private bundle under active development. See the workspace `docs/plans/` folder
for current design documents and implementation plans.

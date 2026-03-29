# SST DOT Renderer — Visual Mapping Specification

> **Core Principle:** You are rendering an **abstract SST graph**, not designing a DOT diagram.
> Every shape, style, and attribute choice below is a *read-only encoding* of the γ(3,4) type
> system. Do not deviate from this mapping to satisfy aesthetic preferences. The visual
> vocabulary must remain stable so that any reader can decode the graph without consulting
> external documentation.

---

## Node Type → DOT Shape Mapping

| SST Type | DOT Shape | DOT Style | Rationale |
|----------|-----------|-----------|-----------|
| **Event** (e) | `ellipse` | `solid` | Ellipses suggest flow and dynamism — appropriate for temporal, process-oriented agents that unfold over time. |
| **Thing** (t) | `box` | `solid` | Rectangles suggest stability, concreteness, and clear spatial boundaries — appropriate for durable, persistent entities. |
| **Concept** (c) | `hexagon` | `dashed` | Hexagons signal multi-faceted abstraction; the dashed border encodes the **unrealized / virtual** status of concepts that exist outside physical spacetime. |

**Quick reference (copy into DOT):**

```dot
node_event   [shape=ellipse, style=solid,  label="label (e)"]
node_thing   [shape=box,     style=solid,  label="label (t)"]
node_concept [shape=hexagon, style=dashed, label="label (c)"]
```

---

## Uncertain Nodes

When the SST type of a node is not yet resolved, apply the following DOT attribute overrides.
Uncertain nodes use `color=gray` to signal they require review before the graph is authoritative.

| Uncertainty | Shape | Style | Color | Label Convention | Example |
|-------------|-------|-------|-------|-----------------|---------|
| Uncertain Event | `ellipse` | `dashed` | `gray` | `"?-e:label"` | `?-e:mark_appearance` |
| Uncertain Thing | `box` | `dashed` | `gray` | `"?-t:label"` | `?-t:library_concept` |
| Uncertain Concept | `hexagon` | `dotted` | `gray` | `"?-c:label"` | `?-c:running_action` |
| **Unknown** (type completely unclear) | `diamond` | `dashed` | `gray` | `"?:label"` | `?:document` |

**Quick reference (copy into DOT):**

```dot
"?-e:label" [shape=ellipse, style=dashed,  color=gray, fontcolor=gray, label="?-e\nlabel"]
"?-t:label" [shape=box,     style=dashed,  color=gray, fontcolor=gray, label="?-t\nlabel"]
"?-c:label" [shape=hexagon, style=dotted,  color=gray, fontcolor=gray, label="?-c\nlabel"]
"?:label"   [shape=diamond, style=dashed,  color=gray, fontcolor=gray, label="?\nlabel"]
```

> **Workflow note:** All `?-` nodes must be resolved to a definitive `e`, `t`, or `c`
> classification before the graph is considered authoritative. Unresolved ambiguities are
> tracked as open questions in the investigation record.

---

## Edge Type → DOT Style Mapping

The four SST edge types map to distinct DOT styles. `LEADS_TO` is split into forward (`+`)
and reverse (`-`) variants because they carry opposite causal semantics.

| Edge Type | Direction | DOT Style | DOT Arrowhead | DOT Dir | Rationale |
|-----------|-----------|-----------|---------------|---------|-----------|
| **NEAR** | Symmetric (ST0) | `dotted` | `none` | `none` | Dotted line with no arrowhead encodes bidirectional proximity — neither node dominates. |
| **LEADS_TO+** | Forward (ST+1) | `solid` | `normal` | `forward` | Standard solid arrow captures causal/temporal forward flow (A causes/precedes B). |
| **LEADS_TO−** | Reverse (ST−1) | `solid` | `normal` | `back` | Arrow reversed: arrowhead at source encodes dependency (B depends on A; read tail→head). |
| **CONTAINS** | Forward (ST+2) | `solid` | `diamond` | `forward` | Diamond arrowhead at target signals aggregation/membership (container→part). |
| **EXPRESSES** | Forward (ST+3) | `solid` | `open` | `forward` | Open (unfilled) arrowhead signals a "soft" property promise from source to concept target. |

**Quick reference (copy into DOT):**

```dot
A -> B [style=dotted,  arrowhead=none,    dir=none,    label="NEAR:\"semantic_label\""]
A -> B [style=solid,   arrowhead=normal,  dir=forward, label="LEADS_TO+:\"semantic_label\""]
A -> B [style=solid,   arrowhead=normal,  dir=back,    label="LEADS_TO-:\"semantic_label\""]
A -> B [style=solid,   arrowhead=diamond, dir=forward, label="CONTAINS:\"semantic_label\""]
A -> B [style=solid,   arrowhead=open,    dir=forward, label="EXPRESSES:\"semantic_label\""]
```

---

## Edge Label Format

Every edge **must** carry a label in the following mandatory format:

```
TYPE:"semantic_label"
```

The `TYPE` token is the SST edge type (optionally with direction suffix). The `semantic_label`
is a quoted domain-specific string from the controlled vocabulary in `sst-edge-semantics.md`.

**Examples:**

| Edge Label | Meaning |
|------------|---------|
| `LEADS_TO+:"caused"` | Forward causal: source caused target event |
| `LEADS_TO+:"spawned"` | Forward delegation: tool call spawned child session |
| `LEADS_TO-:"depends_on"` | Reverse: target depends on source (arrowhead at source) |
| `CONTAINS:"consumed"` | Container: tool call consumed the artifact |
| `CONTAINS:"has_part"` | Container: source spatially/logically contains target |
| `EXPRESSES:"had_outcome"` | Source event expresses an outcome concept |
| `EXPRESSES:"used_model"` | Source event expresses the model concept it used |
| `NEAR:"similar_to"` | Symmetric proximity between two same-category nodes |
| `NEAR:"synonym_of"` | Symmetric equivalence between two concept nodes |

> **Rule:** Never leave an edge without a label. An edge without `TYPE:"label"` is incomplete
> and violates the two-layer semantic contract of SST (see `sst-edge-semantics.md`).

---

## Uncertain Edges

When edge type or semantic label is not yet resolved, apply the following notation in the
DOT label string:

### Uncertain edge *type* (type is suspected but not confirmed)

Use `TYPE[?]:"semantic_label"` — the `[?]` suffix on the type token signals the classification
is tentative:

```dot
A -> B [style=dashed, color=gray, label="CONTAINS[?]:\"consumed\""]
```

| Example | Meaning |
|---------|---------|
| `CONTAINS[?]:"has_part"` | Relationship is probably CONTAINS but not confirmed |
| `EXPRESSES[?]:"has_property"` | Probably an attribute expression; needs verification |
| `LEADS_TO+[?]:"causes"` | Probably a forward causal link; constraint check pending |

### Uncertain semantic *label* (type is confirmed, meaning is unclear)

Use `TYPE:"?semantic_label"` — the `?` prefix inside the quotes signals the label itself
is tentative:

```dot
A -> B [style=dashed, color=gray, label="EXPRESSES:\"?has_attribute\""]
```

| Example | Meaning |
|---------|---------|
| `LEADS_TO+:"?causes"` | Type is confirmed forward causal; specific semantic is unclear |
| `CONTAINS:"?has_part"` | Type is confirmed containment; exact membership semantics unclear |

### Combining both uncertainties

When both type and label are uncertain, combine the markers:

```dot
A -> B [style=dotted, color=gray, label="CONTAINS[?]:\"?has_part\""]
```

> **Rendering rule for uncertain edges:** Apply `style=dashed` for uncertain type, `color=gray`
> for low-confidence edges. Reserve `color=red` for confirmed constraint violations.

---

## Mandatory Legend Block

The following `subgraph cluster_legend` block **must be included verbatim in every DOT
output**. Copy it without modification into every SST graph. The legend provides all five
edge styles and all four node type shapes so any reader can decode the graph without
external documentation.

```dot
    subgraph cluster_legend {
        label="Legend";
        style=solid;
        color=black;
        fontname="Helvetica";
        fontsize=11;
        node [fontsize=10, fontname="Helvetica"];
        edge [fontsize=9,  fontname="Helvetica"];

        // ── Node type samples ─────────────────────────────────────────────
        _legend_event   [shape=ellipse, style=solid,  label="Event (e)\nellipse / solid"];
        _legend_thing   [shape=box,     style=solid,  label="Thing (t)\nbox / solid"];
        _legend_concept [shape=hexagon, style=dashed, label="Concept (c)\nhexagon / dashed"];
        _legend_unknown [shape=diamond, style=dashed, color=gray, fontcolor=gray,
                         label="Unknown (?)\ndiamond / dashed"];

        { rank=same; _legend_event; _legend_thing; _legend_concept; _legend_unknown; }

        // ── Edge style samples (point anchors) ────────────────────────────
        _ln1 [shape=point, width=0.01, label=""];
        _ln2 [shape=point, width=0.01, label=""];
        _ll1 [shape=point, width=0.01, label=""];
        _ll2 [shape=point, width=0.01, label=""];
        _lr1 [shape=point, width=0.01, label=""];
        _lr2 [shape=point, width=0.01, label=""];
        _lc1 [shape=point, width=0.01, label=""];
        _lc2 [shape=point, width=0.01, label=""];
        _le1 [shape=point, width=0.01, label=""];
        _le2 [shape=point, width=0.01, label=""];

        _ln1 -> _ln2 [style=dotted,  arrowhead=none,    dir=none,    label="NEAR"];
        _ll1 -> _ll2 [style=solid,   arrowhead=normal,  dir=forward, label="LEADS_TO+"];
        _lr1 -> _lr2 [style=solid,   arrowhead=normal,  dir=back,    label="LEADS_TO-"];
        _lc1 -> _lc2 [style=solid,   arrowhead=diamond, dir=forward, label="CONTAINS"];
        _le1 -> _le2 [style=solid,   arrowhead=open,    dir=forward, label="EXPRESSES"];
    }
```

---

## Complete DOT Template

The following is a minimal, valid SST DOT file demonstrating all node types, all edge types
with mandatory labels, uncertain node/edge notation, and the required legend block.

```dot
digraph SST_Graph {
    // ── Graph settings ────────────────────────────────────────────────────
    rankdir=LR;
    fontname="Helvetica";
    node [fontname="Helvetica", fontsize=11];
    edge [fontname="Helvetica", fontsize=9];

    // ── EVENTS (e) — ellipse, solid ───────────────────────────────────────
    "session:start"   [shape=ellipse, style=solid, label="session:start\n(e)"];
    "tool_call:bash"  [shape=ellipse, style=solid, label="tool_call:bash\n(e)"];
    "session:end"     [shape=ellipse, style=solid, label="session:end\n(e)"];

    // ── THINGS (t) — box, solid ───────────────────────────────────────────
    "artifact:auth.py" [shape=box, style=solid, label="artifact:auth.py\n(t)"];

    // ── CONCEPTS (c) — hexagon, dashed ────────────────────────────────────
    "capability:bash"  [shape=hexagon, style=dashed, label="capability:bash\n(c)"];
    "outcome:success"  [shape=hexagon, style=dashed, label="outcome:success\n(c)"];

    // ── UNCERTAIN NODE — diamond, dashed, gray ────────────────────────────
    "?-e:mark_appearance" [shape=ellipse, style=dashed, color=gray, fontcolor=gray,
                           label="?-e\nmark_appearance"];

    // ── EDGES ─────────────────────────────────────────────────────────────

    // LEADS_TO+ (ST+1): forward causal sequence (Events only)
    "session:start"  -> "tool_call:bash"
        [style=solid, arrowhead=normal, dir=forward, label="LEADS_TO+:\"caused\""];
    "tool_call:bash" -> "session:end"
        [style=solid, arrowhead=normal, dir=forward, label="LEADS_TO+:\"followed_by\""];

    // LEADS_TO- (ST-1): reverse dependency (arrowhead at source)
    "session:end"    -> "session:start"
        [style=solid, arrowhead=normal, dir=back,    label="LEADS_TO-:\"depends_on\""];

    // CONTAINS (ST+2): containment / membership
    "tool_call:bash" -> "artifact:auth.py"
        [style=solid, arrowhead=diamond, dir=forward, label="CONTAINS:\"consumed\""];

    // EXPRESSES (ST+3): property attribution (targets Concepts)
    "tool_call:bash" -> "capability:bash"
        [style=solid, arrowhead=open, dir=forward,   label="EXPRESSES:\"invoked_tool\""];
    "tool_call:bash" -> "outcome:success"
        [style=solid, arrowhead=open, dir=forward,   label="EXPRESSES:\"had_outcome\""];

    // NEAR (ST0): symmetric proximity (same SST category)
    "capability:bash" -> "outcome:success"
        [style=dotted, arrowhead=none, dir=none,     label="NEAR:\"co_occurs_with\""];

    // UNCERTAIN EDGE — type uncertain (CONTAINS[?])
    "session:start" -> "?-e:mark_appearance"
        [style=dashed, color=gray, label="CONTAINS[?]:\"has_part\""];

    // ── LEGEND (mandatory — copy verbatim into every SST DOT output) ──────
    subgraph cluster_legend {
        label="Legend";
        style=solid;
        color=black;
        fontname="Helvetica";
        fontsize=11;
        node [fontsize=10, fontname="Helvetica"];
        edge [fontsize=9,  fontname="Helvetica"];

        // ── Node type samples ─────────────────────────────────────────────
        _legend_event   [shape=ellipse, style=solid,  label="Event (e)\nellipse / solid"];
        _legend_thing   [shape=box,     style=solid,  label="Thing (t)\nbox / solid"];
        _legend_concept [shape=hexagon, style=dashed, label="Concept (c)\nhexagon / dashed"];
        _legend_unknown [shape=diamond, style=dashed, color=gray, fontcolor=gray,
                         label="Unknown (?)\ndiamond / dashed"];

        { rank=same; _legend_event; _legend_thing; _legend_concept; _legend_unknown; }

        // ── Edge style samples (point anchors) ────────────────────────────
        _ln1 [shape=point, width=0.01, label=""];
        _ln2 [shape=point, width=0.01, label=""];
        _ll1 [shape=point, width=0.01, label=""];
        _ll2 [shape=point, width=0.01, label=""];
        _lr1 [shape=point, width=0.01, label=""];
        _lr2 [shape=point, width=0.01, label=""];
        _lc1 [shape=point, width=0.01, label=""];
        _lc2 [shape=point, width=0.01, label=""];
        _le1 [shape=point, width=0.01, label=""];
        _le2 [shape=point, width=0.01, label=""];

        _ln1 -> _ln2 [style=dotted,  arrowhead=none,    dir=none,    label="NEAR"];
        _ll1 -> _ll2 [style=solid,   arrowhead=normal,  dir=forward, label="LEADS_TO+"];
        _lr1 -> _lr2 [style=solid,   arrowhead=normal,  dir=back,    label="LEADS_TO-"];
        _lc1 -> _lc2 [style=solid,   arrowhead=diamond, dir=forward, label="CONTAINS"];
        _le1 -> _le2 [style=solid,   arrowhead=open,    dir=forward, label="EXPRESSES"];
    }
}
```

---

## Validation Notes

To validate any DOT file produced using this spec, extract the `digraph` block and pipe
through graphviz:

```bash
dot -Tsvg your_sst_graph.dot > /dev/null
```

A zero exit code with no output confirms valid DOT syntax. Any parse errors indicate
a malformed node declaration, unclosed string, or invalid attribute.

**Constraints enforced by this spec, not by graphviz:**
- Node shapes must match the γ(3,4) node type (graphviz accepts any shape).
- Edge labels must follow `TYPE:"semantic_label"` format.
- The `cluster_legend` block must be present.
- Constraint matrix violations (e.g., `Thing → LEADS_TO → *`) are semantic, not syntactic.

---

*Cross-reference: `sst-type-system.md` (γ(3,4) node and edge type definitions),
`sst-edge-semantics.md` (controlled semantic label vocabulary).*

# SST Design Principles — Standing Order

These principles are loaded by every SST agent and are non-negotiable. They govern all SST modeling decisions, from initial classification through final reconciliation. No agent may override or bypass these rules silently.

---

## Top Rule: Clarity and Disambiguation Before Completeness

> An incomplete model with correct types is always better than a complete model with guessed types.

When forced to choose between completeness and correctness, choose correctness. A model that clearly marks what is unknown is more trustworthy and more useful than one that fills gaps with plausible guesses. Guesses silently corrupt the model; explicit uncertainty preserves its integrity.

---

## The Six Rules

### Rule 1 — Untyped is better than wrongly typed

If you cannot confidently classify a node's SST type, do not assign a type. Use the `?-` prefix to mark it as an unresolved element rather than assigning a type you are uncertain about.

**Why**: A wrongly typed node propagates errors downstream. Every edge, constraint check, and inference that depends on that node will inherit the error silently. An untyped node signals "investigate this" — a wrongly typed node signals nothing.

**Example**: If it is unclear whether `Purchase` is an Event or a Thing, record it as `?-Purchase` rather than guessing `Purchase (Event)`.

---

### Rule 2 — Open D-NN is better than silently resolved contradiction

When two sources, agents, or perspectives disagree on a classification or relationship, record a D-NN (Divergence Note) and preserve both perspectives. Never silently resolve a contradiction by picking one side without evidence.

**Why**: Silent resolution destroys information. The disagreement itself is a signal — it may indicate domain ambiguity, incomplete research, or a genuine modeling conflict. Recording the D-NN keeps both perspectives alive for the knowledge-expert to resolve with full context.

All disagreements must be recorded. All D-NNs must remain open until explicitly resolved or deferred (see Deferral vs. Dropping below).

---

### Rule 3 — Provenance is mandatory

Every node and every edge in the SST model must have a traceable origin — the source, agent, or evidence that justified its inclusion.

**Why**: Without traceable origin, the model cannot be audited, corrected, or improved. A node or edge without provenance cannot be verified, cannot be challenged, and cannot be updated when new evidence arrives.

Provenance is not optional metadata — it is a structural requirement.

---

### Rule 4 — Every edge must have a semantic string

An edge that carries only a type (e.g., `LEADS_TO`) is incomplete. Every edge must also carry a semantic string — a short natural-language phrase that describes the specific relationship this edge represents in the domain.

**Example**: `LEADS_TO:"triggers payment failure"` is complete. `LEADS_TO` alone is not.

For the full vocabulary of permitted edge types and their semantic string conventions, see @knowledge-designer:docs/sst-edge-semantics.md

---

### Rule 5 — No orphaned edges

Every edge in the model must have both a valid source node and a valid target node. An edge that references a node that does not exist in the model is an orphaned edge — it must not be created or allowed to persist.

**Why**: Orphaned edges indicate a modeling error — a relationship was asserted without both participants being defined. They corrupt constraint checking and diagram rendering silently.

Before recording any edge, confirm both its source and target exist as valid model elements.

---

### Rule 6 — When in doubt, escalate; don't guess

If you are uncertain about a classification, relationship, or constraint, do not guess. Instead:

1. Mark the uncertain element with the `?-` prefix (for nodes) or `[?]` marker (for edges)
2. Record a D-NN capturing the uncertainty and available evidence
3. Delegate to `knowledge-designer:sst-knowledge-expert` for resolution

**Why**: Guessing under uncertainty compounds errors. Every downstream inference built on a guess is potentially wrong. Explicit uncertainty — marked and recorded — keeps the model honest and gives the resolution agent the full context it needs.

Escalation is not a failure. It is the correct behavior when information is insufficient.

---

## Uncertainty Notation

Two notation conventions signal unresolved classification in the model:

### `?-` prefix — Uncertain node type classification

Use the `?-` prefix when a node's SST type cannot be determined with confidence.

- **Format**: `?-NodeName`
- **Example**: `?-Purchase` (the element Purchase exists in the domain but its SST type is unresolved)
- **DOT representation**: Render with `style=dashed` to make uncertainty visually explicit
- **Semantics**: A `?-` node is a valid, explicit model element — it is not an error. It is a deliberate signal that classification is pending.

### `[?]` marker — Uncertain edge classification

Use the `[?]` marker when an edge's type or semantic string cannot be determined with confidence.

- **Format**: `EDGE_TYPE[?]:"semantic string"`
- **Example**: `LEADS_TO[?]:"triggers downstream settlement"` (the relationship exists but its SST edge type is uncertain)
- **DOT representation**: Render with `style=dashed` to signal unresolved classification
- **Semantics**: The edge is recorded with available information; the `[?]` marker signals that the type assignment requires verification.

Both notations are first-class model elements. They must appear in the final model output and must be included in the D-NN register for resolution.

---

## Deferral vs. Dropping

These two actions are fundamentally different and must never be confused:

### Deferring — Acceptable

**Definition**: Explicitly choosing not to investigate a D-NN now, with full acknowledgment that it remains unresolved.

- The D-NN **stays in the register** with `status: deferred`
- The D-NN **appears in the final model metadata**
- The deferred D-NNs are **visible in output** — any consumer of the model can see what was not resolved and why
- Deferral is **acceptable** when investigation is out of scope, time-constrained, or pending external input

### Dropping — Never Acceptable

**Definition**: Removing a D-NN from the register without resolving it — effectively making the contradiction invisible.

- A dropped D-NN **disappears from the register** with no trace
- A dropped D-NN **does not appear in the final model metadata**
- Dropping is **NEVER acceptable** — it violates Rule 2 (open D-NN is better than silently resolved contradiction)
- Dropping a D-NN is equivalent to silently resolving a contradiction

### The Key Distinction: Visibility

The only requirement that separates acceptable deferral from unacceptable dropping is **visibility**.

| State    | In Register | In Output | Acceptable |
|----------|-------------|-----------|------------|
| Deferred | Yes         | Yes       | Yes        |
| Dropped  | No          | No        | **Never**  |

Deferred D-NNs are visible — they communicate "this disagreement exists and was consciously set aside." Dropped D-NNs are invisible — they communicate nothing, because they no longer exist in the record. Invisibility is the violation.

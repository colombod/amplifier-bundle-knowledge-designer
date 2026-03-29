# SST Edge Semantics — Controlled Vocabulary

## Introduction: Two-Layer Semantics

Every edge in an SST graph carries **two-layer semantics**:

1. **`edge_type`** — one of the 4 irreducible structural types (NEAR, LEADS_TO, CONTAINS, EXPRESSES).
   This is the _broad structural category_ answering "what kind of relationship is this?"

2. **`semantic_label`** (stored as `data.semantic`) — a domain-specific string that provides the
   _precise meaning within that category_, answering "what is the specific nature of this relationship?"

This two-layer system enables both broad structural queries and precise semantic filtering:

```
# Broad: find all causal links
MATCH (a)-[r:LEADS_TO]->(b)

# Precise: find only delegation links
MATCH (a)-[r:LEADS_TO {semantic: "spawned"}]->(b)
```

The `edge_type` provides the SST guarantee (structural validity, directionality constraints);
the `semantic_label` provides the domain meaning. **Every edge must carry both layers.**

---

## NEAR (ST0) — Proximity and Similarity

NEAR is a **directionless** assertion of proximity, equivalence, or similarity. NEAR edges
**must connect nodes of the same SST category** (Event↔Event, Thing↔Thing, Concept↔Concept).
Cross-category NEAR is forbidden by the γ(3,4) constraint matrix.

Spacetime role: **Proximity / Semantic symmetrization** — "these are alike."

### Vocabulary

| Semantic Label | Use When | Example |
|----------------|----------|---------|
| `similar_to` | Two nodes share significant structural or conceptual overlap | Two tool definitions with similar signatures |
| `co_occurs_with` | Two nodes frequently appear in the same context or time window | Two concepts that appear together in knowledge graphs |
| `adjacent_to` | Two nodes are positioned near each other in a hierarchy or sequence without being in a direct parent-child relationship | Sibling nodes in an ontology |
| `related_to` | General undirected semantic relatedness when a more specific label does not apply | Two topics that share a domain |
| `synonym_of` | Two nodes denote the same concept with different names or surface forms | `"filename"` and `"file_name"` as attribute labels |
| `correlated_with` | Two nodes exhibit statistical or observational co-variation | Nodes whose values tend to change together |
| `same_model` | Two LLM call events both used the same model identifier | Two `llm_call` nodes both used `claude-sonnet-4` |
| `same_tool` | Two tool call events both invoked the same tool | Two `tool_call` nodes both invoked `bash` |
| `same_project` | Two session events share the same working directory project | Two sessions both operated in `/home/user/myapp` |
| `same_artifact` | Two tool call events both touched the same file path | Two `tool_call` nodes that both read `src/main.py` |
| `parallel_execution` | Two tool call events ran concurrently within the same parallel group | Tool calls sharing the same `parallel_group_id` |
| `similar_token_profile` | Two LLM call events show similar input/output token counts | Two `llm_call` nodes with matching token ratios |
| `similar_topology` | Two session events have similar delegation depth and breadth | Two sessions with the same agent fan-out pattern |
| `temporal_proximity` | Two events occurred close together in wall-clock time (below a configurable threshold) | Two events within a 500ms window |

---

## LEADS_TO (ST±1) — Temporal and Causal Ordering

LEADS_TO is a **directed** edge denoting a causal chain or temporal sequence. Only Events
may be sources or targets — Things and Concepts cannot appear in LEADS_TO edges.

Spacetime role: **Gradient / Direction** — "this then that."

- **Forward**: causes, enables, precedes
- **Reverse**: depends on, is caused by, follows

### Vocabulary

| Semantic Label | Use When | Example |
|----------------|----------|---------|
| `causes` | Source event directly brings about the target event | LLM decision causes tool call |
| `enables` | Source event creates the conditions required for the target event | Successful auth enables next action |
| `precedes` | Source event happens before target event with no direct causal link implied | Step A precedes Step B in a workflow |
| `triggers` | Source event activates the target event via a conditional or reactive mechanism | Threshold crossing triggers alert |
| `produces` | Source event generates the target event as its output (causal output — for containment of produced artifacts, see CONTAINS:`produced`) | Processing step produces result event |
| `depends_on` | Target event requires source event to have completed first. **Edge direction: dependency → dependent** (e.g., `tests_passing → deployment`). The label reads from the target's perspective: the target depends on the source, not the reverse. | `tests_passing → deployment` (deployment depends on tests) |
| `follows` | Target event happens after source event (reverse of precedes) | Recovery step follows failure event |
| `caused` | Past-tense causal link: source event decided to invoke target (Amplifier-specific; prefer `causes` for generic causal links) | `llm_call` → `tool_call` via LLM decision |
| `followed_by` | Generic temporal sequence: source event is immediately followed by target in the same scope | Any event → next event on the temporal spine |
| `spawned` | Delegation: a tool call event in a parent session created a child session | `tool_call:parent` → `session:child` |
| `returned` | Delegation: child session completed and control returned to parent tool call | `session:child` → `tool_call:parent` |
| `forked` | Session fork (not delegation): parent session branched into a child session | `session:parent` → `session:child` via `session:fork` |
| `resumed` | Session was resumed after a prior end (self-loop on the same session node) | `session:a1b2` → `session:a1b2` on resume |
| `triggered` | Approval gate resolved positively, allowing the next tool call to proceed (for approval gates only — for reactive mechanisms, see `triggers`) | `approval_gate` → `tool_call` after grant |
| `blocked` | Approval gate denied, preventing the target tool call from executing | `approval_gate` → `tool_call` after denial |
| `retried` | LLM call was retried by the provider after a transient failure | `llm_call:n` → `llm_call:n+1` via `provider:retry` |
| `continued` | LLM response was incomplete; a follow-up call continued it | `llm_call:n` → `llm_call:n+1` via `provider:incomplete_continuation` |
| `advanced` | Recipe progressed to the next step | `recipe_step:n` → `recipe_step:n+1` |
| `began_recipe` | Session initiated a recipe run | `session` → `recipe_run` via `recipe:start` |

---

## CONTAINS (ST±2) — Spatial Containment and Membership

CONTAINS is a **directed** edge (container → part) denoting spatial containment, aggregation,
or membership. Events can contain Events and Things. Things can contain Things.
Concepts cannot contain or be contained.

Spacetime role: **Aggregate / Membership** — "this is inside that."

- **Forward**: contains, surrounds, generalizes
- **Reverse**: is a part of, inside, exemplifies

### Vocabulary

| Semantic Label | Use When | Example |
|----------------|----------|---------|
| `has_part` | Container holds a component part (generic) | Module has_part submodule |
| `has_member` | Container holds a member of a set or group | Team has_member individual |
| `has_instance` | Class or type contains a specific instantiation | Concept has_instance concrete node |
| `encompasses` | Source event contains the target as part of its work scope | Tool call encompasses a file it operated on |
| `nested_in` | Target is structurally embedded within the source boundary | Child node nested_in parent container |
| `part_of` | Reverse containment: target is a component of source | Step is part_of a workflow |
| `has_execution` | Session contains an orchestrator turn (execution node) | `session` → `execution` |
| `has_llm_call` | Scope (session or execution) contains an LLM invocation | `execution` → `llm_call` |
| `has_tool_call` | Scope (session or execution) contains a tool invocation | `execution` → `tool_call` |
| `has_compaction` | Session contains a context compaction event | `session` → `compaction` |
| `has_approval` | Scope contains an approval gate event | `execution` → `approval_gate` |
| `has_child_session` | Parent session contains a delegated or forked child session | `session:parent` → `session:child` |
| `has_recipe` | Session contains a recipe execution | `session` → `recipe_run` |
| `has_step` | Recipe run contains a recipe step | `recipe_run` → `recipe_step` |
| `consumed` | Tool call event encompasses an artifact as consumed input (read) | `tool_call` → `artifact:/path/to/file` via `artifact:read` |
| `produced` | Tool call event encompasses an artifact as produced output (write) (containment only — for causal output events, see LEADS_TO:`produces`) | `tool_call` → `artifact:/path/to/file` via `artifact:write` |

---

## EXPRESSES (ST±3) — Properties and Attributes

EXPRESSES is a **directed** edge denoting a locally promised attribute or distinguishing mark.
The target is always a Concept node — Events and Things express Concepts.

Spacetime role: **Distinguishability** — "this has that quality."

- **Forward**: has property, expresses attribute, has name/value, promises
- **Reverse**: is a property of, is an attribute expressed by

### Vocabulary

| Semantic Label | Use When | Example |
|----------------|----------|---------|
| `has_property` | Source node carries a named property whose value is the target concept | Node has_property an enumerated quality |
| `has_attribute` | Source node expresses a distinguishing characteristic as a concept | Session has_attribute a complexity level concept |
| `manifests_as` | Source node realizes itself as the target concept | Abstraction manifests_as a concrete concept |
| `promises` | Source makes a cooperative promise (in Promise Theory sense) that the target describes | Agent promises a capability concept |
| `describes` | Target concept describes or annotates the source node | Label describes the entity |
| `has_name` | Source node's identity is expressed by the target concept name | Entity has_name a name concept |
| `has_state` | Source node's current operational state is expressed as the target concept | Process has_state a lifecycle state concept |
| `classified_as` | Source node belongs to the category expressed by the target concept | Entity classified_as a type concept |
| `used_model` | LLM call event used a specific model concept | `llm_call` → `model:claude-sonnet-4` |
| `used_provider` | LLM call event was routed through a specific provider concept | `llm_call` → `provider:anthropic` |
| `invoked_tool` | Tool call event used a specific tool type concept | `tool_call` → `tool_type:bash` |
| `delegated_to` | Tool call event targeted a specific agent identity concept | `tool_call` → `agent:foundation:explorer` |
| `run_by_agent` | Session was executed by a specific agent identity concept | `session:child` → `agent:foundation:explorer` |
| `in_project` | Session's working directory is expressed as a project concept | `session` → `project:/home/user/myapp` |
| `had_outcome` | Event's final outcome is expressed as an outcome concept | `tool_call` → `outcome:success` |
| `had_risk` | Approval gate's risk classification is expressed as a risk level concept | `approval_gate` → `risk:high` |
| `used_strategy` | Compaction event used a specific strategy level concept | `compaction` → `strategy:3` |

---

## Selection Protocol

When adding a semantic label to an edge, follow these steps in order:

1. **Check the vocabulary first.** Look up the edge type section above (NEAR, LEADS_TO,
   CONTAINS, or EXPRESSES). Scan all rows in the "Semantic Label" column for an exact or
   near-exact match.

2. **Pick the most specific label.** If multiple labels could apply, choose the one that
   most precisely captures the relationship. Prefer domain-specific labels (e.g., `spawned`)
   over generic ones (e.g., `causes`) when the specific meaning is known.

3. **Verify structural validity.** Confirm the label is used with the correct edge type.
   A CONTAINS label (e.g., `has_part`) must not appear on a LEADS_TO edge. The edge type
   and semantic label must agree.

4. **Coin a new label if nothing fits.** If no existing label captures the meaning, coin
   a new one following the Extension Protocol below. Do not stretch an existing label
   beyond its documented meaning.

5. **Never leave an edge without a label.** An edge without a `semantic_label` is
   incomplete. Every committed edge must carry both `edge_type` and `data.semantic`.

6. **Document new labels.** If you coin a new label, follow the **Extension Protocol** below
   to add it to this vocabulary file with a definition, use-when condition, and example.

---

## Extension Protocol

When no existing semantic label fits and you need to coin a new one:

### Naming Conventions

- **Use snake_case.** All semantic labels are lowercase with underscores as word separators.
  `has_execution` ✓ — `hasExecution` ✗ — `has-execution` ✗ — `HAS_EXECUTION` ✗

- **Use verb phrases.** Labels should describe the relationship as an action or state the
  source node performs or holds. `caused`, `produces`, `has_part`, `in_project` ✓ —
  `causal_relation`, `production`, `part` ✗

- **Be specific.** Prefer precise, scoped labels over vague generic ones. `consumed` (tool
  read a file) is better than `related_to` (vague). Specificity makes queries useful.

- **No abbreviations.** Write the full word. `has_tool_call` ✓ — `has_tc` ✗ —
  `invoked_tool` ✓ — `inv_t` ✗

- **No redundancy with edge type.** The label should add meaning beyond what the edge type
  already states. For a CONTAINS edge, `has_part` is acceptable; `contains_part` is
  redundant (CONTAINS already means "contains"). For a LEADS_TO edge, `causes` is
  acceptable; `leads_to_cause` is redundant.

- **Prefer past or present tense consistently within a section.** The Amplifier-specific
  labels in LEADS_TO use past tense (`caused`, `spawned`, `returned`). New labels for
  event-to-event causal sequences should match this convention. Generic vocabulary uses
  present tense (`causes`, `enables`). Match the section convention.

### Process

1. Draft a candidate label following the naming conventions above.
2. Check that no existing label covers the same meaning (avoid synonymous labels).
3. Write a one-sentence definition, a use-when condition, and an example.
4. Add the row to the appropriate section table in this file.
5. Open a pull request to add the new row to this vocabulary file.

---

## Anti-Patterns

Avoid these common mistakes when assigning semantic labels:

| Bad Label | Why It's Wrong | Use Instead |
|-----------|---------------|-------------|
| `related` | Too vague — conveys no specific meaning; nearly any edge would qualify | `related_to` (if truly general) or a more specific label |
| `link` | Not a verb phrase; describes the structure, not the relationship | Choose a label that describes _what_ the relationship is |
| `hasTC` | Abbreviation; unreadable and inconsistent | `has_tool_call` |
| `CAUSED_BY` | Uppercase; does not follow snake_case convention | `caused` or `depends_on` |
| `leads-to-result` | Hyphens instead of underscores; also redundant with LEADS_TO edge type | `produces` or `triggered` |
| `containsExecution` | camelCase; also redundant with CONTAINS edge type | `has_execution` |
| `used` | Too generic — used what? model? tool? strategy? | `used_model`, `invoked_tool`, or `used_strategy` |
| `node_relationship` | Meta-label describing graph structure, not semantic content | Any domain-specific label from the vocabulary above |
| `similar` | Incomplete — similar in what way? | `similar_to`, `similar_token_profile`, or `similar_topology` |
| `part` | Noun, not a verb phrase; also too short | `has_part` or `part_of` |

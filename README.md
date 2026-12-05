# SST Knowledge Designer

Turn a domain expert’s account and a set of sources into a Semantic Spacetime (SST) graph. The graph distinguishes events, things, and concepts. Two modelers independently classify the domain; disagreements and unsupported claims stay visible for review rather than silently becoming facts.

## Use it in Amplifier Unified

Choose **New workspace → SST Knowledge Curation**. Use a separate workspace for each domain; the bundle checkout supplies the tools, not the working directory for your model. This starter selects the optional **SST Knowledge Designer** bundle, not a new app-wide default.

1. Point the interviewer at a repository, name files in the workspace, or supply facts in chat. Example: *“Use this repository to model what opens and closes a loan. Check the return policy as well as the README. Use no outside sources.”* The interviewer reads those sources first, cites a passage, and asks about what remains unclear. You can add a file or request deeper research later without restarting.
2. Ask to start **domain-discovery** mode (or `/mode domain-discovery`). The interview happens in the main conversation, one question at a time. The scribe turns the handoff into `discovery/domain-brief.md`, `domain-model.dot`, and `domain-context.yaml`. Resolve `[INCOMPLETE]` markers before launching the post-discovery pipeline.
3. Review the scope **before research**. After independent modeling and grounding checks, select which disagreements to investigate: approve with `all`, `none`, or a JSON array such as `["D-01"]`.
4. Review the filtered candidate graph, quarantine register, and fitness findings. At the final gate, approve with the message `accept` to publish `discovery/sst-model.yaml`, `sst-model.dot`, `evidence-pool.json`, and `quarantine-register.yaml`. Denial leaves the accepted files alone. To address quarantined items later, run **grounding-refinement** separately; `refine` is not an automatic loop.

**Choose the starting point.** From scratch, start with your account and any source passages, rows, nodes or edges you want to discuss. For a derived domain, name the new target question, pin the existing model/dialect, and select the relationships and records it should depend on. Bring your own domain-specific evidence. You don't have to rebuild the raw layer. If you only want to check the existing graph itself, ask for a diagnostic review. For a quick draft, `sst-quick-sketch` accepts `run_research="false"`; a sketch is not a reviewed model.

For example, original Microsoft Context Intelligence builds an [L2 ToolCall and its Iteration containment and ContentBlock causal relationships](https://github.com/microsoft/amplifier-context-intelligence/blob/886f63111281b5bb5a68dbc75d2ded2f23127ce2/context_intelligence_server/handlers/data_layer_2/tool_call.py#L87-L106) from L1 events. Its [L3 delegation handler](https://github.com/microsoft/amplifier-context-intelligence/blob/886f63111281b5bb5a68dbc75d2ded2f23127ce2/context_intelligence_server/handlers/data_layer_3/delegation.py#L196-L206) links the specific ToolCall to Delegation via `TRIGGERED`, using the spawn event, not merely the existence of the ToolCall type. These are rules, not evidence that a particular delegation happened.

A different target, **Build Verification**, asks “Did revision R pass the designated check in environment E?” Select a witnessed invocation **and its directed link to the result** from the base. Add the target project's versioned criterion and evidence of the actual revision and environment. Only claim a pass when those inputs match the criterion. Exit zero for the wrong revision or an unrelated check is not a pass; a missing result is unknown. The target graph need not contain ToolCall, Iteration or every row you selected.

For a visual interview from scratch, open **Knowledge Creation → open_interview** in Unified’s Smart Tools. If you already named sources in chat, ask instead: *“Read these files, then open Knowledge Creation with proposed answers and citations.”* For external research, try: *“Use Deep Research on this public question, check its sources, and bring the supported findings into my interview for review.”* This path needs a seed-capable launcher. Opening a blank app does not transfer the conversation. A research brief is a lead, not a substitute for the source or a decision you made.

Review proposals before accepting them. To explore tabular evidence, paste a small CSV, TSV, or JSON sample, map two columns and select a node or edge to see its source cells. Pass the eight-field export as `handoff_note` to `domain-discovery`. When your tool offers `export_evidence`, pass its separate `interview-evidence/v1` object as `evidence_companion`; the scribe preserves it in `domain-context.yaml`, not in the target graph. An older tool's handoff still works but cannot carry selected-edge comments or citations. Use the chat interview to retain these if needed. Exporting does **not** run the pipeline or approve a model. The optional Smart Tool runs separately from the bundle. Use only material appropriate for the destination: Unified retains app call inputs and results, and a private repository is not an input to public web research.

### Setting up another installation

In the account running Unified, link the repaired checkout once so the starter can find its modes from any domain workspace. From the bundle repository root:

```bash
mkdir -p ~/.amplifier/bundles
ln -s "$PWD" ~/.amplifier/bundles/sst-curation-checkout
```

If that name already exists, verify it points at the intended checkout; do not replace it blindly. Register [`unified.yaml`](unified.yaml) from the checkout as an optional bundle (for example `sst-knowledge-designer`). It composes Anchors with the curation behavior. Create a workspace starter that selects that bundle and instructs it to keep sources, discoveries and approvals specific to one domain. Keep the checkout at its registered path. In a new chat with that starter, `/modes` should include `domain-discovery`. The link exposes the five modes only to roots that select that search path, not to every chat. A submodule alone does not register a bundle or starter in a different installation.

To add only the reusable behavior to an existing Amplifier CLI configuration:

```bash
amplifier bundle add --app "git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main#subdirectory=behaviors/knowledge-designer.yaml"
```

[`bundle.md`](bundle.md) is the Foundation-based root for consumers that choose it. Remote `@main` references, including schema-v2 recipe agent dependencies, resolve the published upstream revision. Selecting a local Unified root does not by itself replace those dependencies with unpublished edits.

## Recipe reference

Call recipes as `@knowledge-designer:recipes/<name>.yaml`.

| Recipe | Use it for |
| --- | --- |
| `domain-discovery` | Produce the three discovery artifacts from a completed eight-field `handoff_note`. This batch recipe does not interview the user. |
| `knowledge-pipeline` | Research, independent modeling, investigation, reconciliation, and gated publication from a discovery directory. |
| `grounding-refinement` | Revisit quarantined claims in an accepted model with new evidence, re-audit them, then approve or reject the proposed update. |
| `sst-full-pipeline` | Compare two modeling lenses starting with a `domain_topic` rather than a discovery handoff. |
| `sst-quick-sketch` | Produce a prescriptive draft from supplied facts, with optional research. |
| `sst-diagnostic-review` | Audit the supplied content of an `existing_structure` and report violations and disagreements. |

Interactive modes: `domain-discovery`, `domain-exploration`, `sst-modeling`, `disambiguation`, and `validation`. See the [SST type system](docs/sst-type-system.md), [DOT notation](docs/sst-dot-renderer.md), and [guide to extraction and knowledge design](docs/GUIDE.md).
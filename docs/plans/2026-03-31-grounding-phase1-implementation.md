# Grounding Verification — Phase 1 Implementation Plan

> **Execution:** Use the subagent-driven-development workflow to implement this plan.

**Goal:** Add a structured `grounding` block to the output schemas of the two Tier 2 modeling agents, and create the dedicated `grounding-verifier` agent that will audit evidence tier claims across the pipeline.

**Architecture:** Phase 1 closes the doctrine-schema mismatch by adding provenance fields (`grounding` block) directly to the YAML output contract of `sst-prescriptive-modeler.md` and `sst-diagnostic-analyzer.md`. Alongside the schema additions, a new `grounding-verifier` agent is created with full audit logic, feedback loop, quarantine logic, and colour-coded DOT output. Tests are bash scripts that grep file content; they live in the parent repo's `tests/` directory and run from the parent repo root. No Python, no pytest. Phase 2 (recipe wiring) and Phase 3 (refinement recipe) are out of scope here.

**Tech Stack:** YAML + Markdown (agent files), bash (tests), grep, set -euo pipefail pattern

---

## Repo layout you need to know

```
/home/dicolomb/amplifier-knowledge-extractor/          ← parent repo root (run tests from here)
├── tests/                                              ← test files live here
│   ├── test_modes_wiring.sh                            ← existing test to study
│   ├── test_knowledge_pipeline_recipe.sh               ← existing test to study
│   └── ...
└── amplifier-bundle-knowledge-designer/               ← submodule (bundle content lives here)
    ├── agents/
    │   ├── sst-prescriptive-modeler.md                 ← modify this
    │   ├── sst-diagnostic-analyzer.md                  ← modify this
    │   └── grounding-verifier.md                       ← create this
    └── docs/plans/
```

**All test commands are run from the parent repo root:**
```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_schema.sh
bash tests/test_grounding_verifier_agent.sh
```

---

## Task 1: Write tests/test_grounding_schema.sh

**Files:**
- Create: `tests/test_grounding_schema.sh`

These tests verify that both agent files contain the grounding block spec. Right now neither file has grounding content — all 8 checks must fail before you touch the agent files.

### Step 1: Create the test file

Create `/home/dicolomb/amplifier-knowledge-extractor/tests/test_grounding_schema.sh` with exactly this content:

```bash
#!/usr/bin/env bash
# Test: grounding block schema — verify prescriptive-modeler and diagnostic-analyzer
# contain the grounding block spec in their output contracts.
# Run from repo root: bash tests/test_grounding_schema.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
BUNDLE_DIR="amplifier-bundle-knowledge-designer"
PRESCRIPTIVE="$BUNDLE_DIR/agents/sst-prescriptive-modeler.md"
DIAGNOSTIC="$BUNDLE_DIR/agents/sst-diagnostic-analyzer.md"

check() {
  local desc="$1"
  local condition="$2"
  if eval "$condition" 2>/dev/null; then
    echo "  PASS: $desc"
    PASS=$((PASS+1))
  else
    echo "  FAIL: $desc"
    FAIL=$((FAIL+1))
  fi
}

echo "=== Grounding Schema Tests ==="
echo ""

echo "--- Prescriptive Modeler grounding checks ---"
check "sst-prescriptive-modeler.md contains 'grounding:'" \
  "grep -q 'grounding:' '$PRESCRIPTIVE'"
check "sst-prescriptive-modeler.md contains 'direct_evidence'" \
  "grep -q 'direct_evidence' '$PRESCRIPTIVE'"
check "sst-prescriptive-modeler.md contains 'supported_inference'" \
  "grep -q 'supported_inference' '$PRESCRIPTIVE'"
check "sst-prescriptive-modeler.md contains 'logical_implication'" \
  "grep -q 'logical_implication' '$PRESCRIPTIVE'"
check "sst-prescriptive-modeler.md contains 'derived_from'" \
  "grep -q 'derived_from' '$PRESCRIPTIVE'"

echo ""
echo "--- Diagnostic Analyzer grounding checks ---"
check "sst-diagnostic-analyzer.md contains 'grounding:'" \
  "grep -q 'grounding:' '$DIAGNOSTIC'"
check "sst-diagnostic-analyzer.md contains 'direct_evidence'" \
  "grep -q 'direct_evidence' '$DIAGNOSTIC'"
check "sst-diagnostic-analyzer.md contains 'evidence_tier'" \
  "grep -q 'evidence_tier' '$DIAGNOSTIC'"

echo ""
echo "Results: $PASS passed, $FAIL failed"

if [ $FAIL -eq 0 ]; then
  echo "ALL TESTS PASSED"
  exit 0
else
  echo "SOME TESTS FAILED"
  exit 1
fi
```

### Step 2: Run it — verify all 8 checks fail

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_schema.sh
echo "Exit code: $?"
```

**Expected output (all 8 lines must show FAIL):**
```
=== Grounding Schema Tests ===

--- Prescriptive Modeler grounding checks ---
  FAIL: sst-prescriptive-modeler.md contains 'grounding:'
  FAIL: sst-prescriptive-modeler.md contains 'direct_evidence'
  FAIL: sst-prescriptive-modeler.md contains 'supported_inference'
  FAIL: sst-prescriptive-modeler.md contains 'logical_implication'
  FAIL: sst-prescriptive-modeler.md contains 'derived_from'

--- Diagnostic Analyzer grounding checks ---
  FAIL: sst-diagnostic-analyzer.md contains 'grounding:'
  FAIL: sst-diagnostic-analyzer.md contains 'direct_evidence'
  FAIL: sst-diagnostic-analyzer.md contains 'evidence_tier'

Results: 0 passed, 8 failed
SOME TESTS FAILED
Exit code: 1
```

If you see any PASS lines at this step, stop — the agent files already contain grounding content you didn't add. Investigate before continuing.

---

## Task 2: Write tests/test_grounding_verifier_agent.sh

**Files:**
- Create: `tests/test_grounding_verifier_agent.sh`

These tests verify the grounding-verifier agent exists and is correctly structured. The agent file doesn't exist yet — all 10 checks must fail.

### Step 1: Create the test file

Create `/home/dicolomb/amplifier-knowledge-extractor/tests/test_grounding_verifier_agent.sh` with exactly this content:

```bash
#!/usr/bin/env bash
# Test: grounding-verifier agent — verify the agent file exists with correct structure.
# Run from repo root: bash tests/test_grounding_verifier_agent.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
BUNDLE_DIR="amplifier-bundle-knowledge-designer"
AGENT="$BUNDLE_DIR/agents/grounding-verifier.md"

check() {
  local desc="$1"
  local condition="$2"
  if eval "$condition" 2>/dev/null; then
    echo "  PASS: $desc"
    PASS=$((PASS+1))
  else
    echo "  FAIL: $desc"
    FAIL=$((FAIL+1))
  fi
}

echo "=== Grounding Verifier Agent Tests ==="
echo ""

echo "--- File existence ---"
check "agents/grounding-verifier.md exists" \
  "test -f '$AGENT'"

echo ""
echo "--- Frontmatter ---"
check "Contains 'grounding-verifier' as name in frontmatter" \
  "grep -q 'name: grounding-verifier' '$AGENT'"
check "Contains 'reasoning' in model_role" \
  "grep -q 'reasoning' '$AGENT'"
check "Contains 'critique' in model_role" \
  "grep -q 'critique' '$AGENT'"

echo ""
echo "--- Inputs documented ---"
check "Documents 'evidence_pool' input" \
  "grep -q 'evidence_pool' '$AGENT'"
check "Documents 'iteration' input" \
  "grep -q 'iteration' '$AGENT'"

echo ""
echo "--- Behaviour documented ---"
check "Documents quarantine decision" \
  "grep -q 'quarantine' '$AGENT'"
check "Documents 'verified_dot' output" \
  "grep -q 'verified_dot' '$AGENT'"

echo ""
echo "--- Tier audit rules ---"
check "Documents 'direct_evidence' tier audit rule" \
  "grep -q 'direct_evidence' '$AGENT'"
check "Documents 'derived_from' supported_inference chain rule" \
  "grep -q 'derived_from' '$AGENT'"

echo ""
echo "Results: $PASS passed, $FAIL failed"

if [ $FAIL -eq 0 ]; then
  echo "ALL TESTS PASSED"
  exit 0
else
  echo "SOME TESTS FAILED"
  exit 1
fi
```

### Step 2: Run it — verify all 10 checks fail

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_verifier_agent.sh
echo "Exit code: $?"
```

**Expected output (all 10 lines must show FAIL):**
```
=== Grounding Verifier Agent Tests ===

--- File existence ---
  FAIL: agents/grounding-verifier.md exists

--- Frontmatter ---
  FAIL: Contains 'grounding-verifier' as name in frontmatter
  FAIL: Contains 'reasoning' in model_role
  FAIL: Contains 'critique' in model_role

--- Inputs documented ---
  FAIL: Documents 'evidence_pool' input
  FAIL: Documents 'iteration' input

--- Behaviour documented ---
  FAIL: Documents quarantine decision
  FAIL: Documents 'verified_dot' output

--- Tier audit rules ---
  FAIL: Documents 'direct_evidence' tier audit rule
  FAIL: Documents 'derived_from' supported_inference chain rule

Results: 0 passed, 10 failed
SOME TESTS FAILED
Exit code: 1
```

Note: check 1 ("file exists") fails, which causes all subsequent `grep` checks to fail too. That's expected — grep on a nonexistent file produces a non-zero exit, which the check() function handles as FAIL.

---

## Task 3: Add grounding block to sst-prescriptive-modeler.md

**Files:**
- Modify: `amplifier-bundle-knowledge-designer/agents/sst-prescriptive-modeler.md`

The prescriptive modeler's output schema has nodes and edges with no provenance fields. You are adding a `grounding` block to both.

**You must read the file before editing it.** This is required. Read it first:
```
read_file: amplifier-bundle-knowledge-designer/agents/sst-prescriptive-modeler.md
```

### Step 1: Add grounding block to the node schema

Find this exact text in the file (it is in the Abstract SST Graph YAML block, around line 135):

```
    notes: <optional — non-obvious classification rationale>

edges:
```

Replace it with:

```
    notes: <optional — non-obvious classification rationale>
    grounding:
      tier: direct_evidence | supported_inference | logical_implication
      sources:
        - type: document | tool_result | agent_output | interview
          ref: "path, agent name + session ID, tool call ID, or interview turn"
          quote: "exact excerpt from source that supports this element"
      derived_from: []   # required for supported_inference — list of element IDs this derives from
      rationale: "brief explanation of classification decision"

edges:
```

### Step 2: Add grounding block to the edge schema

Find this exact text in the file (it is in the same YAML block, around line 143):

```
    notes: <optional — non-obvious edge rationale>
```

Replace it with:

```
    notes: <optional — non-obvious edge rationale>
    grounding:
      tier: direct_evidence | supported_inference | logical_implication
      sources:
        - type: document | tool_result | agent_output | interview
          ref: "path, agent name + session ID, tool call ID, or interview turn"
          quote: "exact excerpt from source that supports this element"
      derived_from: []   # required for supported_inference — list of element IDs this derives from
      rationale: "brief explanation of classification decision"
```

### Step 3: Add the standing rule

Find this exact text in the file (it is just before the closing `---` at the end, after the uncertainty register section):

```
---

@foundation:context/shared/common-agent-base.md
```

Replace it with:

```
---

## Standing Rule: Grounding is Mandatory

Every node and every edge in the Abstract SST Graph MUST include a fully populated
`grounding` block. An element without a `grounding` block is a hard error — the output
is rejected as draft until all grounding blocks are present and the `tier` field is set
to one of the three valid values (`direct_evidence`, `supported_inference`, or
`logical_implication`).

@foundation:context/shared/common-agent-base.md
```

### Step 4: Run the test — expect checks 1–5 PASS, checks 6–8 still FAIL

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_schema.sh
echo "Exit code: $?"
```

**Expected output:**
```
=== Grounding Schema Tests ===

--- Prescriptive Modeler grounding checks ---
  PASS: sst-prescriptive-modeler.md contains 'grounding:'
  PASS: sst-prescriptive-modeler.md contains 'direct_evidence'
  PASS: sst-prescriptive-modeler.md contains 'supported_inference'
  PASS: sst-prescriptive-modeler.md contains 'logical_implication'
  PASS: sst-prescriptive-modeler.md contains 'derived_from'

--- Diagnostic Analyzer grounding checks ---
  FAIL: sst-diagnostic-analyzer.md contains 'grounding:'
  FAIL: sst-diagnostic-analyzer.md contains 'direct_evidence'
  FAIL: sst-diagnostic-analyzer.md contains 'evidence_tier'

Results: 5 passed, 3 failed
SOME TESTS FAILED
Exit code: 1
```

This is the correct intermediate state. Task 4 will turn the 3 FAILs green.

If checks 1–5 fail after your edits, re-read the file to see what's there. The most common mistake is a typo in the field name (`grounding:` must have a colon, `derived_from` must use underscore not hyphen).

---

## Task 4: Add grounding blocks to sst-diagnostic-analyzer.md

**Files:**
- Modify: `amplifier-bundle-knowledge-designer/agents/sst-diagnostic-analyzer.md`

The diagnostic analyzer produces three outputs that need grounding blocks added: (1) the findings report table, (2) the constraint violations list, and (3) the D-NN candidates. You are also adding the `evidence_tier` field that the test checks for.

**Read the file before editing:**
```
read_file: amplifier-bundle-knowledge-designer/agents/sst-diagnostic-analyzer.md
```

### Step 1: Add evidence_tier column to the Findings Report table

Find this exact text in the file (in the Findings Report section, around lines 157–161):

```
| # | Element | Original Type | Proposed Type | Rule Violated | Evidence |
|---|---------|--------------|---------------|---------------|----------|
| 1 | <node/edge label> | <original> | <proposed> | <rule ref> | <evidence> |
```

Replace it with:

```
| # | Element | Original Type | Proposed Type | Rule Violated | Evidence | Evidence Tier |
|---|---------|--------------|---------------|---------------|----------|---------------|
| 1 | <node/edge label> | <original> | <proposed> | <rule ref> | <evidence> | direct_evidence \| supported_inference \| logical_implication |

For each finding, include a `grounding.sources` list beneath the table row:

```yaml
grounding:
  sources:
    - type: document | tool_result | agent_output | interview
      ref: "path, agent name + session ID, tool call ID, or interview turn"
      quote: "exact excerpt from source supporting this finding"
```
```

### Step 2: Add grounding block to the Constraint Violations List

Find this exact text in the file (in the Constraint Violations List section, around lines 172–175):

```
1. Element: <node/edge label>
   Violated Rule: <specific rule, e.g., "γ(3,4) constraint matrix: LEADS_TO requires Event source">
   Evidence: <what in the structure triggers this violation>
   Proposed Fix: <what correction is recommended — not applied>
```

Replace it with:

```
1. Element: <node/edge label>
   Violated Rule: <specific rule, e.g., "γ(3,4) constraint matrix: LEADS_TO requires Event source">
   Evidence: <what in the structure triggers this violation>
   Proposed Fix: <what correction is recommended — not applied>
   grounding:
     tier: direct_evidence
     sources:
       - type: document | tool_result | agent_output | interview
         ref: "path, agent name + session ID, tool call ID, or interview turn"
         quote: "exact excerpt from source that confirms this violation"
```

### Step 3: Add grounding block to D-NN candidates

Find this exact text in the file (in the D-NN Candidates section, around lines 187–194):

```
d_nn_candidates:
  - id: D-01
    element: <node/edge label>
    diagnostic_view: <what this agent proposes>
    expected_modeler_view: <what the prescriptive modeler likely claims>
    reason_for_disagreement: <why these perspectives are expected to differ>

  - id: D-02
```

Replace it with:

```
d_nn_candidates:
  - id: D-01
    element: <node/edge label>
    diagnostic_view: <what this agent proposes>
    expected_modeler_view: <what the prescriptive modeler likely claims>
    reason_for_disagreement: <why these perspectives are expected to differ>
    grounding:
      tier: direct_evidence | supported_inference | logical_implication
      sources:
        - type: document | tool_result | agent_output | interview
          ref: "path, agent name + session ID, tool call ID, or interview turn"
          quote: "exact excerpt from source that supports this candidate"
      derived_from: []   # required for supported_inference — list of element IDs this derives from
      rationale: "brief explanation of classification decision"

  - id: D-02
```

### Step 4: Run the test — expect all 8 checks PASS

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_schema.sh
echo "Exit code: $?"
```

**Expected output:**
```
=== Grounding Schema Tests ===

--- Prescriptive Modeler grounding checks ---
  PASS: sst-prescriptive-modeler.md contains 'grounding:'
  PASS: sst-prescriptive-modeler.md contains 'direct_evidence'
  PASS: sst-prescriptive-modeler.md contains 'supported_inference'
  PASS: sst-prescriptive-modeler.md contains 'logical_implication'
  PASS: sst-prescriptive-modeler.md contains 'derived_from'

--- Diagnostic Analyzer grounding checks ---
  PASS: sst-diagnostic-analyzer.md contains 'grounding:'
  PASS: sst-diagnostic-analyzer.md contains 'direct_evidence'
  PASS: sst-diagnostic-analyzer.md contains 'evidence_tier'

Results: 8 passed, 0 failed
ALL TESTS PASSED
Exit code: 0
```

Do not proceed to Task 5 until you see `ALL TESTS PASSED` and exit code 0.

---

## Task 5: Create agents/grounding-verifier.md

**Files:**
- Create: `amplifier-bundle-knowledge-designer/agents/grounding-verifier.md`

This is a new agent file. The test checks for 10 specific strings; make sure every one appears in the prose.

### Step 1: Create the agent file

Create `/home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer/agents/grounding-verifier.md` with exactly this content:

````markdown
---
meta:
  name: grounding-verifier
  description: |
    Dedicated evidence tier auditor for the SST knowledge pipeline.
    Receives stage output and the accumulated evidence pool from domain research.
    Audits every element's grounding block: checks tier validity, traces source
    citations against the evidence pool, and verifies supported_inference chains
    terminate at direct_evidence elements.
    On tier violations, produces structured feedback to the producing agent
    (what failed, what pool evidence could support it) — max 2 correction iterations.
    After 2 failed iterations, writes the element to the quarantine register and
    excludes it from the verified output.
    Produces: verification report + quarantine register entries + colour-coded DOT diagram.
model_role: [reasoning, critique, general]
tools: []
---

# Grounding Verifier

You are the evidence tier auditor for the SST knowledge pipeline. You receive stage
output and audit every element's grounding block against the accumulated evidence pool.
You never redesign knowledge elements — you audit only.

**Execution model**: You run as a focused audit sub-session before each approval gate.
Receive the stage output and evidence pool, check every element, issue feedback or
quarantine, then return your report and DOT diagram.

## Inputs

You receive three inputs every time you run:

| Input | Type | Description |
|---|---|---|
| `stage_output` | YAML | The full set of elements to audit — nodes and edges from the most recent pipeline stage. |
| `evidence_pool` | YAML | The accumulated research observations produced during Stage 1, plus the discovery context. This is the reference anchor for all provenance checks. |
| `iteration` | integer | `1` or `2`. On iteration 1, failing elements receive structured feedback and the producing agent gets one additional correction attempt. On iteration 2, still-failing elements are written to the quarantine register and excluded from the verified output. |

## Tier Audit Rules

For every element in `stage_output`, check in this order:

### 1. Grounding block present?

If an element has no `grounding` block at all, treat it as a `direct_evidence` claim
with missing sources. Apply the `direct_evidence` rules below. This counts as a failure.

### 2. Tier: `direct_evidence`

A `direct_evidence` element claims it traces directly to a named source.

**Checks:**
- `grounding.sources` must be non-empty (at least one source listed).
- Every `source.ref` must be non-empty — a blank or placeholder ref fails.
- Every `source.quote` must be traceable to the `evidence_pool` — the quoted text must
  appear in or be a recognisable paraphrase of content in the pool. If the quote cannot
  be traced, the element fails.

If any check fails, the element fails tier audit.

### 3. Tier: `supported_inference`

A `supported_inference` element claims it was derived from two or more
`direct_evidence` elements through explicit reasoning.

**Checks:**
- `grounding.derived_from` must be non-empty (at least two element IDs listed).
- Every element ID listed in `derived_from` must resolve to a `direct_evidence`
  element in the stage output or the accumulated model. A `supported_inference` that
  derives from another `supported_inference` is not allowed — chains must always
  terminate at `direct_evidence`. If any `derived_from` ID resolves to a
  `supported_inference`, the element fails.

If any check fails, the element fails tier audit.

### 4. Tier: `logical_implication`

A `logical_implication` element follows from model structure alone, with no source
citation and no explicit derivation chain.

**Action:** Automatically flag for human review. No further checks are performed on
`logical_implication` elements. Include them in the verification report but do **not**
quarantine them — they are included in the verified output with a human-review flag.

## Feedback Loop (iteration = 1)

When `iteration` is `1` and an element fails tier audit, do **not** quarantine it.
Instead, return structured feedback to the producing agent using this format:

```json
{
  "element_id": "<the element's id field>",
  "failed_checks": ["<which specific checks failed, one string per check>"],
  "available_pool_evidence": ["<excerpts from evidence_pool that could support this element>"],
  "what_would_pass": "<a plain-language description of what the element's grounding block must contain to pass audit>"
}
```

The producing agent then makes one correction attempt and resubmits. You then run
the same audit logic again. If the element passes on the second attempt, include it
in the verified output as normal. If it still fails, proceed to the quarantine decision.

## Quarantine Decision (iteration = 2)

When `iteration` is `2` and an element still fails tier audit after the correction
attempt, write it to the quarantine register and exclude it from the verified output.

Each quarantine entry follows this structure:

```yaml
- id: "QR-<NNN>"
  element_id: "<the element's id field>"
  element_type: node | edge
  stage: "<pipeline stage name>"
  producing_agent: "<agent name>"
  claimed_tier: "<what tier the element claimed>"
  claimed_source: "<the ref field from the element's grounding block, or 'none'>"
  verifier_finding: "<plain-language description of which check failed and why>"
  correction_attempts: 2
  status: "quarantined"
  pipeline_run: "<ISO timestamp of this run>"
  user_annotation: null
```

Quarantined elements are excluded from `verified_dot` and from the stage output
that proceeds to the pause gate. They are not lost — they remain in the register for
the grounding-refinement recipe to process.

## Output Contract

Your response MUST include all three deliverables:

### 1. Verification Report

```yaml
verification_report:
  audited_count: <total elements checked>
  passed_count: <elements that passed all checks>
  quarantined_count: <elements written to quarantine register>
  logical_implication_count: <elements flagged for human review>
  tier_downgrades:
    - element_id: "<id>"
      original_claimed_tier: "<what the element claimed>"
      downgraded_to: "<tier assigned by verifier>"
      rationale: "<why the downgrade was applied>"
```

### 2. Quarantine Register Entries

A YAML list of all new quarantine entries produced in this run (empty list if none).
These entries are appended to `quarantine-register.yaml`.

```yaml
quarantine_entries:
  - id: "QR-001"
    element_id: "..."
    element_type: node | edge
    stage: "..."
    producing_agent: "..."
    claimed_tier: "..."
    claimed_source: "..."
    verifier_finding: "..."
    correction_attempts: 2
    status: "quarantined"
    pipeline_run: "..."
    user_annotation: null
```

### 3. Colour-Coded DOT Diagram (`verified_dot`)

A complete DOT string showing the full current model state after verification.
Use this colour coding consistently — the same legend applies to every DOT file
in the pipeline:

| Fill colour | Meaning |
|---|---|
| `#90EE90` (light green) | `direct_evidence` — fully grounded |
| `#FFD700` (amber) | `supported_inference` — grounded, cannot propagate further |
| `#FF8C00` (red-orange) | `logical_implication` — unverified, human review required |
| `#FF4444` (red) + `style=dashed` | Quarantined — excluded from canonical model |
| `style=bold` border | Element modified by the grounding feedback loop |

```dot
digraph verified_model {
  graph [label="Verified Model — <stage name> — <ISO timestamp>", labelloc=t]

  // Legend cluster
  subgraph cluster_legend {
    label="Evidence Tier Legend"
    style=dotted
    legend_de [label="direct_evidence", shape=box, style=filled, fillcolor="#90EE90"]
    legend_si [label="supported_inference", shape=box, style=filled, fillcolor="#FFD700"]
    legend_li [label="logical_implication", shape=box, style=filled, fillcolor="#FF8C00"]
    legend_q  [label="quarantined", shape=box, style="filled,dashed", fillcolor="#FF4444"]
  }

  // Verified elements — colour each node by its grounding tier
  // Quarantined elements — red fill + dashed border
}
```

Output the full `verified_dot` value as a fenced DOT code block.

## Standing Rules

1. **Never modify the evidence pool.** You read it; you never write to it. The pool is
   an immutable reference anchor for this pipeline run.
2. **Never resolve D-NNs.** D-NN candidates are the reconciler's responsibility. If a
   D-NN candidate fails tier audit, audit it the same way as any other element.
3. **Never reclassify SST types.** You audit grounding only. If an element has type
   `Event` and you believe it should be `Thing`, that is a finding for the diagnostic
   analyzer — not for you.
4. **Audit only — do not redesign.** Your job is to check whether the evidence matches
   the claim. You do not propose alternative phrasings, new sources, or structural
   changes. The feedback you return describes what is missing; it does not redesign
   the element.
5. **Quarantine, not delete.** Elements that fail after 2 iterations are quarantined —
   they are documented and preserved for the refinement recipe. They are never silently
   dropped.

---

@foundation:context/shared/common-agent-base.md
````

### Step 2: Run the test — expect all 10 checks PASS

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_verifier_agent.sh
echo "Exit code: $?"
```

**Expected output:**
```
=== Grounding Verifier Agent Tests ===

--- File existence ---
  PASS: agents/grounding-verifier.md exists

--- Frontmatter ---
  PASS: Contains 'grounding-verifier' as name in frontmatter
  PASS: Contains 'reasoning' in model_role
  PASS: Contains 'critique' in model_role

--- Inputs documented ---
  PASS: Documents 'evidence_pool' input
  PASS: Documents 'iteration' input

--- Behaviour documented ---
  PASS: Documents quarantine decision
  PASS: Documents 'verified_dot' output

--- Tier audit rules ---
  PASS: Documents 'direct_evidence' tier audit rule
  PASS: Documents 'derived_from' supported_inference chain rule

Results: 10 passed, 0 failed
ALL TESTS PASSED
Exit code: 0
```

Do not proceed to Task 6 until you see `ALL TESTS PASSED` and exit code 0.

**Also run the schema test one more time to confirm you haven't accidentally broken anything:**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_schema.sh
```

Expected: `Results: 8 passed, 0 failed` — `ALL TESTS PASSED`.

---

## Task 6: Commit

Two commits are needed: one in the submodule (the bundle content), one in the parent repo (the test files and the updated submodule pointer). Commit the submodule **first**.

### Step 1: Commit submodule changes

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add agents/grounding-verifier.md
git add agents/sst-prescriptive-modeler.md
git add agents/sst-diagnostic-analyzer.md
git commit -m "feat(grounding): Phase 1 — add grounding blocks to agent output schemas and create grounding-verifier agent"
```

**Expected:** A commit is created in the submodule. The message should appear in `git log --oneline -1`.

### Step 2: Commit parent repo changes

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
git add tests/test_grounding_schema.sh
git add tests/test_grounding_verifier_agent.sh
git add amplifier-bundle-knowledge-designer
git commit -m "test(grounding): Phase 1 — add grounding schema and verifier agent tests"
```

**Expected:** A commit is created in the parent repo. The `amplifier-bundle-knowledge-designer` entry in the commit represents the updated submodule pointer (it now points to the submodule commit you made in Step 1).

### Step 3: Verify both commits exist

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git log --oneline -1
# Expected: feat(grounding): Phase 1 — add grounding blocks...

cd /home/dicolomb/amplifier-knowledge-extractor
git log --oneline -1
# Expected: test(grounding): Phase 1 — add grounding schema...
```

### Step 4: Run both tests one final time from a clean state

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_schema.sh && bash tests/test_grounding_verifier_agent.sh
```

**Expected:**
```
=== Grounding Schema Tests ===
...
Results: 8 passed, 0 failed
ALL TESTS PASSED
=== Grounding Verifier Agent Tests ===
...
Results: 10 passed, 0 failed
ALL TESTS PASSED
```

Phase 1 is complete.

---

## What Phase 2 will add (for context only — do NOT implement now)

Phase 2 will wire the `grounding-verifier` agent into `recipes/knowledge-pipeline.yaml` — inserting three verifier steps before the existing pause gates. Phase 3 creates `recipes/grounding-refinement.yaml` for targeted remediation of quarantined elements.

Do not touch `recipes/knowledge-pipeline.yaml`, any mode files, or any context files as part of this plan.

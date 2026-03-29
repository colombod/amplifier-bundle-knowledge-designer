# Knowledge Pipeline Implementation Plan

> **Execution:** Use the subagent-driven-development workflow to implement this plan.

**Goal:** Add a gate-and-pipeline instruction block to `domain-discovery` mode, create a new `knowledge-pipeline.yaml` recipe that automates the full post-discovery SST workflow, and rewrite `README.md` as a user-facing how-to guide.

**Architecture:** The `domain-discovery` mode prose gets a gate checklist and a literal instruction block that fires `knowledge-pipeline.yaml` once all conditions are met. The recipe runs four stages automatically — domain review (Gate 0), research, dual modeling (Gate 1), D-NN investigation, and final reconciliation (Gate 2) — pausing at three approval gates with 300s auto-proceed. The README is rewritten around the user journey, not the internals.

**Tech Stack:** Bash (tests), YAML (recipe), Markdown (mode prose + README). No Python, no pytest. Tests are bash scripts in the parent repo's `tests/` directory.

---

## Repo layout you need to know

This is a Git **submodule** inside a parent repo. Two directories matter:

| Directory | What it is | Git operations |
|-----------|-----------|----------------|
| `/home/dicolomb/amplifier-knowledge-extractor/` | Parent repo (repo root) | `git` commands for test files |
| `/home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer/` | Bundle submodule | `git` commands for bundle files |

**Tests** live in the **parent repo** at `tests/`. Run all test scripts from the parent repo root:
```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_modes_wiring.sh
```

**Bundle files** (modes/, recipes/, README.md) live in the **submodule**. Paths in this document use the submodule-relative form (`modes/domain-discovery.md`) unless otherwise stated.

---

## Task 1: Add Failing Tests for Component 1 (Gate Checklist in domain-discovery.md)

**Files:**
- Modify: `tests/test_modes_wiring.sh` *(in the parent repo, not the submodule)*

**Step 1: Read the current test file so you know exactly what to append**

```bash
cat -n /home/dicolomb/amplifier-knowledge-extractor/tests/test_modes_wiring.sh | tail -20
```

The file ends with a results + exit block. You will insert new checks BEFORE the final `echo "Results:..."` block.

**Step 2: Add Section 11 to the test file**

Open `tests/test_modes_wiring.sh` and add the following block immediately before the line `echo "Results: $PASS passed, $FAIL failed"`:

```bash
echo ""
echo "--- 11. domain-discovery.md pipeline gate ---"
check "modes/domain-discovery.md has gate checklist heading" \
  "grep -q '## Gate: Firing the pipeline' '$MODES_DIR/domain-discovery.md'"
check "modes/domain-discovery.md references knowledge-pipeline.yaml" \
  "grep -q 'knowledge-pipeline.yaml' '$MODES_DIR/domain-discovery.md'"
check "modes/domain-discovery.md references discovery_output_dir" \
  "grep -q 'discovery_output_dir' '$MODES_DIR/domain-discovery.md'"
check "modes/domain-discovery.md references mode(operation=\"clear\")" \
  "grep -q 'mode(operation=\"clear\")' '$MODES_DIR/domain-discovery.md'"
```

**Step 3: Run the tests to verify the 4 new checks fail**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_modes_wiring.sh
```

Expected output — the existing checks still pass, and 4 new `FAIL` lines appear:
```
  FAIL: modes/domain-discovery.md has gate checklist heading
  FAIL: modes/domain-discovery.md references knowledge-pipeline.yaml
  FAIL: modes/domain-discovery.md references discovery_output_dir
  FAIL: modes/domain-discovery.md references mode(operation="clear")
...
SOME TESTS FAILED
```

If ANY of the original checks fail (they all passed before), stop — something is wrong with your edit. The 4 new failures are the only acceptable new failures.

---

## Task 2: Implement Gate Section in modes/domain-discovery.md → Verify → Commit

**Files:**
- Modify: `modes/domain-discovery.md` *(in the submodule)*

**Step 1: Read the current file**

```bash
cat -n /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer/modes/domain-discovery.md
```

The file currently ends at line 63 with:
```
See `@knowledge-designer:context/mode-domain-discovery.md` for the full Handoff Note format and detailed stage protocol.
```

**Step 2: Add the gate section**

Insert the following block BEFORE that closing "See..." line (between the current line 62 content and line 63):

```markdown

## Gate: Firing the pipeline

Before firing the pipeline, verify all four conditions are true:

1. **Two-stage interview complete** — both Stage 1 (domain dimensions: Intent, Boundaries, Focal points, Principles) and Stage 2 (SST hints: type hints and relationship hints) are fully collected
2. **Handoff Note produced** — `HANDOFF_NOTE:` JSON is present with all 8 required fields populated (no empty strings or empty arrays unless genuinely empty for that field)
3. **All three artifacts written by domain-scribe** — confirm these files exist:
   - `{discovery_output_dir}/domain-brief.md`
   - `{discovery_output_dir}/domain-model.dot`
   - `{discovery_output_dir}/domain-context.yaml`
4. **No incomplete markers** — `{discovery_output_dir}/domain-context.yaml` contains no `[INCOMPLETE]` markers on required fields (`domain`, `intent`, `scope_in`, `scope_out`, `principles`, `entities`, `relationships`)

When all gate conditions are met, execute exactly:

```python
recipes(
  operation="execute",
  recipe_path="@knowledge-designer:recipes/knowledge-pipeline.yaml",
  context={
    "discovery_output_dir": "{discovery_output_dir}",
    "domain_name": "{domain}"
  }
)
mode(operation="clear")
```

If any gate condition is not met, surface which condition failed and return the user to the interview to resolve it. Do not fire the pipeline on a partial `domain-context.yaml`.

```

The final file should end with the gate section followed by the existing "See..." line. The gate section is the second-to-last section.

**Step 3: Run tests to verify all checks pass**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_modes_wiring.sh
```

Expected output:
```
Results: <N> passed, 0 failed
ALL TESTS PASSED
```

Zero failures. If any check fails, read the error, look at the file you edited, and fix the mismatch — the checks are exact string matches.

**Step 4: Commit — two separate commits (test file in parent repo, mode file in submodule)**

```bash
# Commit the test addition in the parent repo
cd /home/dicolomb/amplifier-knowledge-extractor
git add tests/test_modes_wiring.sh
git commit -m "test: add gate checklist checks for domain-discovery.md"

# Commit the mode file change in the submodule
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add modes/domain-discovery.md
git commit -m "feat(modes): add pipeline gate checklist and instruction block to domain-discovery"
```

---

## Task 3: Create Failing Recipe Structural Tests

**Files:**
- Create: `tests/test_knowledge_pipeline_recipe.sh` *(in the parent repo)*

**Step 1: Create the test file**

Create `/home/dicolomb/amplifier-knowledge-extractor/tests/test_knowledge_pipeline_recipe.sh` with this exact content:

```bash
#!/usr/bin/env bash
# Test: knowledge-pipeline.yaml — recipe existence and structural validation
# Run from repo root: bash tests/test_knowledge_pipeline_recipe.sh

set -euo pipefail
PASS=0
FAIL=0
RECIPE="amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml"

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

echo "=== Knowledge Pipeline Recipe Tests ==="
echo ""

echo "--- 1. Recipe file exists ---"
check "knowledge-pipeline.yaml exists at recipes/knowledge-pipeline.yaml" \
  "test -f '$RECIPE'"

echo ""
echo "--- 2. Recipe header fields ---"
check "Recipe declares name: knowledge-pipeline" \
  "grep -q 'name: \"knowledge-pipeline\"' '$RECIPE'"
check "Recipe declares version" \
  "grep -q 'version:' '$RECIPE'"
check "Recipe has sst tag" \
  "grep -q 'sst' '$RECIPE'"

echo ""
echo "--- 3. Context variables ---"
check "Recipe declares discovery_output_dir context variable" \
  "grep -q 'discovery_output_dir' '$RECIPE'"
check "Recipe declares domain_name context variable" \
  "grep -q 'domain_name' '$RECIPE'"

echo ""
echo "--- 4. Required agents referenced ---"
check "Recipe references domain-researcher" \
  "grep -q 'domain-researcher' '$RECIPE'"
check "Recipe references sst-prescriptive-modeler" \
  "grep -q 'sst-prescriptive-modeler' '$RECIPE'"
check "Recipe references sst-diagnostic-analyzer" \
  "grep -q 'sst-diagnostic-analyzer' '$RECIPE'"
check "Recipe references sst-constraint-investigator" \
  "grep -q 'sst-constraint-investigator' '$RECIPE'"
check "Recipe references sst-reconciler" \
  "grep -q 'sst-reconciler' '$RECIPE'"

echo ""
echo "--- 5. Required stages ---"
check "Recipe has domain-review stage" \
  "grep -q 'domain-review' '$RECIPE'"
check "Recipe has research stage" \
  "grep -q 'name: \"research\"' '$RECIPE'"
check "Recipe has dual-modeling stage" \
  "grep -q 'dual-modeling' '$RECIPE'"
check "Recipe has investigation stage" \
  "grep -q 'name: \"investigation\"' '$RECIPE'"
check "Recipe has reconciliation stage" \
  "grep -q 'name: \"reconciliation\"' '$RECIPE'"

echo ""
echo "--- 6. Approval gates ---"
check "Recipe has at least two approval gates" \
  "test \$(grep -c 'approval:' '$RECIPE') -ge 2"
check "Recipe gates use 300s timeout" \
  "grep -q 'timeout: 300' '$RECIPE'"
check "Recipe gates do NOT default to deny (default is proceed/done/all)" \
  "! grep -q 'default: \"deny\"' '$RECIPE'"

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

**Step 2: Make the script executable**

```bash
chmod +x /home/dicolomb/amplifier-knowledge-extractor/tests/test_knowledge_pipeline_recipe.sh
```

**Step 3: Run to verify it fails (recipe doesn't exist yet)**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_recipe.sh
```

Expected output — everything fails because the recipe file doesn't exist:
```
  FAIL: knowledge-pipeline.yaml exists at recipes/knowledge-pipeline.yaml
  FAIL: Recipe declares name: knowledge-pipeline
  ...
SOME TESTS FAILED
```

This is correct. Do not implement the recipe yet.

---

## Task 4: Create recipes/knowledge-pipeline.yaml → Verify Tests → Commit

**Files:**
- Create: `recipes/knowledge-pipeline.yaml` *(in the submodule)*

**Step 1: Read the reference recipe to understand the YAML structure**

```bash
cat -n /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer/recipes/sst-full-pipeline.yaml | head -60
```

Note the pattern: header comment block → `name`/`description`/`version`/`tags` → `context:` with defaults → `stages:` with each stage containing `steps:` and optional `approval:`.

**Step 2: Create the recipe file**

Create `/home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml` with this exact content:

```yaml
# =============================================================================
# Knowledge Pipeline — Discovery-to-Model Automation
# =============================================================================
#
# Full post-discovery pipeline: domain review gate → research →
# dual modeling (prescriptive + diagnostic) → D-NN investigation →
# final reconciliation. Triggered automatically by the domain-discovery mode
# after discovery artifacts are produced.
#
# Requires agents (knowledge-designer bundle):
#   - knowledge-designer:domain-researcher
#   - knowledge-designer:sst-prescriptive-modeler
#   - knowledge-designer:sst-diagnostic-analyzer
#   - knowledge-designer:sst-reconciler
#   - knowledge-designer:sst-constraint-investigator
#
# Usage (called by domain-discovery mode prose):
#   recipes(
#     operation="execute",
#     recipe_path="@knowledge-designer:recipes/knowledge-pipeline.yaml",
#     context={
#       "discovery_output_dir": "<path to discovery artifacts>",
#       "domain_name": "<domain name from interview>"
#     }
#   )
#
# Context variables:
#   - discovery_output_dir (required): path where domain-scribe wrote artifacts
#   - domain_name (required): domain name captured during the interview
#
# Typical runtime: 45–90 minutes (depends on domain complexity and D-NN count)
#
# Design notes:
#   - Stage "dual-modeling" runs prescriptive + diagnostic as sequential steps
#     within one stage. Both agents receive the same research observations and
#     operate independently — neither sees the other's output.
#     For true wall-clock parallelism, extract each into a sub-recipe and use
#     foreach+parallel over a dispatch list (not yet supported natively).
#   - Gate 0 (domain-review): fires before research. User confirms accuracy
#     of the domain brief. Auto-proceeds after 300s.
#   - Gate 1 (dual-modeling): user selects D-NNs to investigate.
#     Reply "all", "none", or space-separated IDs (e.g. "D-01 D-03").
#     Auto-proceeds with "all" after 300s.
#   - Gate 2 (reconciliation): user accepts the unified model.
#     Reply "done" to finish. Auto-proceeds after 300s.
#   - Additive — does not replace sst-full-pipeline.yaml or any other recipe.
#
# =============================================================================
# CHANGELOG
# =============================================================================
#
# v1.0.0 (2026-03-31):
#   - Initial recipe implementation
#   - Four-stage pipeline: domain-review (gate 0), research, dual-modeling
#     (gate 1), investigation, reconciliation (gate 2)
#   - All gates default to proceed after 300s timeout
#   - Additive — does not replace any existing recipe
#
# =============================================================================

name: "knowledge-pipeline"
description: "Post-discovery automation pipeline: domain review → research → dual SST modeling → D-NN investigation → unified model. Triggered by domain-discovery mode after discovery artifacts are produced."
version: "1.0.0"
tags: ["sst", "domain-modeling", "knowledge-pipeline", "parallax", "staged", "discovery"]

context:
  discovery_output_dir: "discovery"  # Required: path to domain-scribe artifacts
  domain_name: ""                    # Required: domain name from interview
  _approval_message: "proceed"       # Runtime: set by approval gates

stages:
  # ---------------------------------------------------------------------------
  # Stage 0: Domain Review (Gate 0 — Pause 1)
  # User reviews the discovery artifacts before the pipeline starts.
  # The step reads and summarizes the domain brief; the gate asks for confirmation.
  # ---------------------------------------------------------------------------
  - name: "domain-review"
    steps:
      - id: "read-discovery"
        agent: "knowledge-designer:domain-researcher"
        prompt: |
          Read and summarize the domain discovery artifacts so the user can
          confirm the domain has been captured correctly before the pipeline starts.

          Read the following files:
          - {{discovery_output_dir}}/domain-brief.md
          - {{discovery_output_dir}}/domain-context.yaml

          Produce a 3–5 sentence plain-text summary covering:
          1. The domain name and its primary purpose
          2. The key entities and scope boundaries (what is inside and outside)
          3. Any SST-relevant hints observed (temporal, stable, virtual, or ambiguous)

          Also note the path to the DOT sketch: {{discovery_output_dir}}/domain-model.dot

          Return the summary as plain text only. No JSON, no headers.
        output: "domain_summary"
        timeout: 300
    approval:
      required: true
      prompt: |
        === DOMAIN REVIEW — CONFIRM BEFORE PIPELINE STARTS ===

        Domain: {{domain_name}}

        The domain-scribe has produced three discovery artifacts:
          - {{discovery_output_dir}}/domain-brief.md
          - {{discovery_output_dir}}/domain-model.dot (DOT sketch — render to inspect visually)
          - {{discovery_output_dir}}/domain-context.yaml

        Summary of what was captured:
        {{domain_summary}}

        Does this capture your domain accurately?

        Reply `proceed` to start the research and modeling pipeline.
        Or describe what is missing or incorrect. If you request a refinement,
        return to the discovery interview to fill the gaps before proceeding.

        Auto-proceeds with `proceed` after 5 minutes if no reply.
      timeout: 300
      default: "proceed"

  # ---------------------------------------------------------------------------
  # Stage 1: Domain Research
  # Reads domain-context.yaml and produces structured research observations.
  # ---------------------------------------------------------------------------
  - name: "research"
    steps:
      - id: "deep-research"
        agent: "knowledge-designer:domain-researcher"
        prompt: |
          Perform deep research on the domain described in the discovery context file.

          Domain: {{domain_name}}

          Read the full contents of {{discovery_output_dir}}/domain-context.yaml.
          Use it as the primary source for understanding the domain's intent, scope,
          focal points, entities, relationships, and principles.
          Extend your research with external sources where evidence would strengthen
          the SST model.

          Produce structured YAML observations covering:
          - "candidate_entities": list of entities with descriptions and type hints
            (each entry: name, description, type_hint: temporal|stable|virtual|ambiguous)
          - "candidate_relationships": relationships between entities with semantic hints
            (each entry: from, to, semantic_hint: causes|contains|describes|proximity)
          - "temporal_markers": time-based patterns, events, or processes observed
          - "scale_boundaries": scope and system-environment boundaries
          - "evidence": source citations and key supporting observations

          Return ONLY the YAML observations document. No commentary.
        output: "research_observations"
        timeout: 900

  # ---------------------------------------------------------------------------
  # Stage 2: Dual Modeling (Gate 1 — Pause 2)
  # Two independent modeling perspectives run sequentially on the same research
  # observations. Neither agent sees the other's output — fully independent lenses.
  # The approval gate fires after both steps complete and asks the user which
  # D-NN divergences to investigate.
  # ---------------------------------------------------------------------------
  - name: "dual-modeling"
    steps:
      - id: "prescriptive-modeling"
        agent: "knowledge-designer:sst-prescriptive-modeler"
        prompt: |
          Using the research observations below, classify all discovered entities
          into SST types from scratch (fresh classification — no prior model).

          Domain: {{domain_name}}

          Research Observations:
          {{research_observations}}

          Produce a prescriptive SST model as JSON with:
          - "entity_classifications": each entity with its SST type assignment
            (System, Sub-system, Component, Element, Environment) and rationale
          - "vsm_structure": Viable System Model recursive structure
          - "system_boundaries": system-environment boundary definitions
          - "variety_assessments": requisite variety analysis per system level
          - "regulatory_mechanisms": identified regulatory/control mechanisms

          Return ONLY the structured JSON model.
        output: "prescriptive_model"
        parse_json: true
        timeout: 900

      - id: "diagnostic-modeling"
        agent: "knowledge-designer:sst-diagnostic-analyzer"
        prompt: |
          Apply the SST diagnostic lens to find structural problems in the
          researched domain. Focus on what is WRONG or MISSING, not what the
          ideal model should be.

          Domain: {{domain_name}}

          Research Observations:
          {{research_observations}}

          Produce a diagnostic analysis as JSON with:
          - "constraint_violations": SST constraints that are violated
          - "misclassifications": entities likely misclassified in existing structures
          - "variety_imbalances": where requisite variety is not met
          - "regulatory_gaps": missing or broken regulatory mechanisms
          - "dnn_candidates": preliminary D-NN divergence candidates with assigned IDs
            (each entry: id, label, prescriptive_view, diagnostic_view, severity)
            Use sequential IDs starting at D-01: D-01, D-02, D-03, ...

          Return ONLY the structured JSON analysis.
        output: "diagnostic_analysis"
        parse_json: true
        timeout: 900
    approval:
      required: true
      prompt: |
        === DUAL MODELING COMPLETE — D-NN INVESTIGATION DECISION ===

        Domain: {{domain_name}}

        Both SST modeling lenses have completed:
          - Prescriptive model: fresh entity classifications + VSM structure
          - Diagnostic model: constraint violations + D-NN divergence candidates

        Review the modeling outputs (prescriptive_model and diagnostic_analysis
        in context), then decide which D-NNs to investigate in depth.

        Reply with ONE of:
          - `all`       — investigate every D-NN divergence candidate (recommended)
          - `none`      — skip investigation, proceed directly to reconciliation
          - `D-01 D-03` — space-separated list of specific D-NN IDs to investigate

        Deny to stop the pipeline here.

        Auto-proceeds with `all` after 5 minutes if no reply.
      timeout: 300
      default: "all"

  # ---------------------------------------------------------------------------
  # Stage 3: Constraint Investigation (foreach over selected D-NNs)
  # The select-divergences step filters based on the user's gate reply.
  # If the user replied "none", selected_divergences is empty and the foreach
  # step runs zero iterations (skipped entirely).
  # ---------------------------------------------------------------------------
  - name: "investigation"
    steps:
      - id: "select-divergences"
        agent: "knowledge-designer:sst-reconciler"
        prompt: |
          Filter the D-NN divergence candidates based on the user's selection.

          D-NN Candidates from Diagnostic Analysis:
          {{diagnostic_analysis.dnn_candidates}}

          User Selection: {{_approval_message}}

          Rules:
          - If the selection is "all" or empty, return the ENTIRE candidates list
          - If the selection is "none", return an empty JSON array []
          - If the selection is a space-separated list of D-NN IDs (e.g. "D-01 D-03"),
            return ONLY the entries whose "id" matches one of those IDs

          Return ONLY a JSON array of the selected D-NN records. No commentary.
        output: "selected_divergences"
        parse_json: true
        timeout: 300

      - id: "investigate-each"
        foreach: "{{selected_divergences}}"
        as: "divergence"
        agent: "knowledge-designer:sst-constraint-investigator"
        prompt: |
          Investigate this D-NN divergence in depth.

          Domain: {{domain_name}}

          D-NN Record:
          {{divergence}}

          Prescriptive Model (for context):
          {{prescriptive_model}}

          Diagnostic Analysis (for context):
          {{diagnostic_analysis}}

          Conduct a thorough constraint investigation:
          1. Root cause of the divergence
          2. Which lens (prescriptive or diagnostic) is more accurate and why
          3. Recommended resolution with justification
          4. Confidence level (high/medium/low) in the verdict
          5. Impact on the overall SST model if this resolution is adopted

          Return a JSON verdict object with keys:
          "dnn_id", "root_cause", "preferred_lens", "resolution",
          "confidence", "impact_assessment"
        collect: "investigation_verdicts"
        parse_json: true
        timeout: 600
        max_iterations: 50

  # ---------------------------------------------------------------------------
  # Stage 4: Final Reconciliation (Gate 2 — Pause 3)
  # Produces the unified model incorporating all investigation verdicts.
  # The approval gate fires after reconciliation and asks the user to accept.
  # ---------------------------------------------------------------------------
  - name: "reconciliation"
    steps:
      - id: "reconcile-final"
        agent: "knowledge-designer:sst-reconciler"
        prompt: |
          Perform final reconciliation incorporating all investigation verdicts
          to produce the unified SST model.

          Domain: {{domain_name}}

          Prescriptive Model:
          {{prescriptive_model}}

          Diagnostic Analysis:
          {{diagnostic_analysis}}

          Investigation Verdicts:
          {{investigation_verdicts}}

          Produce the final output as a JSON object with:

          "unified_model": The complete, unified SST model with all entity
          classifications resolved based on investigation verdicts.

          "verified_dot": Final DOT graph incorporating all resolutions.
          Nodes reflect final SST types. Edges show verified relationships.
          Annotate formerly-divergent elements to show they were resolved.

          "resolution_log": Array of objects summarizing each D-NN resolution:
          { "dnn_id", "resolution", "confidence", "impact" }

          "unresolved": Array of any remaining unresolved or deferred divergences.

          "uncertainty_count": Integer count of unresolved or deferred items.

          "confidence_assessment": Overall model confidence narrative (2–3 sentences).

          Return ONLY the JSON object.
        output: "final_output"
        parse_json: true
        timeout: 900
    approval:
      required: true
      prompt: |
        === FINAL MODEL COMPLETE — REVIEW AND ACCEPT ===

        Domain: {{domain_name}}

        The unified SST model has been produced incorporating all investigation
        verdicts. Key outputs are in context as final_output:

          - final_output.unified_model    — complete entity classifications
          - final_output.verified_dot     — final DOT graph (render to inspect visually)
          - final_output.resolution_log   — summary of all D-NN resolutions
          - final_output.uncertainty_count — number of unresolved or deferred items

        Reply `done` to accept this model and conclude the pipeline.
        Or describe which nodes or relationships to refine. If you request
        refinement, update the discovery artifacts and restart the pipeline.

        Auto-proceeds with `done` after 5 minutes if no reply.
      timeout: 300
      default: "done"
```

**Step 3: Run the recipe tests to verify they all pass**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_recipe.sh
```

Expected output:
```
Results: <N> passed, 0 failed
ALL TESTS PASSED
```

If any check fails, re-read the failing check, look at your YAML file, and fix the mismatch. The checks are simple grep patterns — they just need the string to be present.

**Step 4: Commit both files**

```bash
# Commit the recipe in the submodule
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add recipes/knowledge-pipeline.yaml
git commit -m "feat(recipes): add knowledge-pipeline — post-discovery automation with 3 gates"

# Commit the test file in the parent repo
cd /home/dicolomb/amplifier-knowledge-extractor
git add tests/test_knowledge_pipeline_recipe.sh
git commit -m "test: add structural validation tests for knowledge-pipeline.yaml"
```

---

## Task 5: Create Failing README Accuracy Tests

**Files:**
- Create: `tests/test_readme_accuracy.sh` *(in the parent repo)*

**Step 1: Create the test file**

Create `/home/dicolomb/amplifier-knowledge-extractor/tests/test_readme_accuracy.sh` with this exact content:

```bash
#!/usr/bin/env bash
# Test: README.md accuracy — installation command, primary flow, agents, recipes, modes
# Run from repo root: bash tests/test_readme_accuracy.sh

set -euo pipefail
PASS=0
FAIL=0
README="amplifier-bundle-knowledge-designer/README.md"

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

echo "=== README Accuracy Tests ==="
echo ""

echo "--- 1. Installation command ---"
check "README has amplifier bundle add --app command" \
  "grep -q 'amplifier bundle add --app' '$README'"
check "README installation URL references colombod/amplifier-bundle-knowledge-designer" \
  "grep -q 'colombod/amplifier-bundle-knowledge-designer' '$README'"
check "README installation URL references behaviors/knowledge-designer.yaml" \
  "grep -q 'behaviors/knowledge-designer.yaml' '$README'"

echo ""
echo "--- 2. Primary flow documented (3 pauses) ---"
check "README documents /mode domain-discovery activation" \
  "grep -q 'domain-discovery' '$README'"
check "README documents Pause 1" \
  "grep -qi 'pause 1' '$README'"
check "README documents Pause 2" \
  "grep -qi 'pause 2' '$README'"
check "README documents Pause 3" \
  "grep -qi 'pause 3' '$README'"

echo ""
echo "--- 3. All 11 agents documented ---"
check "README documents domain-discoverer" \
  "grep -q 'domain-discoverer' '$README'"
check "README documents domain-scribe" \
  "grep -q 'domain-scribe' '$README'"
check "README documents domain-researcher" \
  "grep -q 'domain-researcher' '$README'"
check "README documents sst-prescriptive-modeler" \
  "grep -q 'sst-prescriptive-modeler' '$README'"
check "README documents sst-diagnostic-analyzer" \
  "grep -q 'sst-diagnostic-analyzer' '$README'"
check "README documents sst-reconciler" \
  "grep -q 'sst-reconciler' '$README'"
check "README documents sst-constraint-investigator" \
  "grep -q 'sst-constraint-investigator' '$README'"
check "README documents sst-knowledge-expert" \
  "grep -q 'sst-knowledge-expert' '$README'"
check "README documents knowledge-extractor" \
  "grep -q 'knowledge-extractor' '$README'"
check "README documents knowledge-architect" \
  "grep -q 'knowledge-architect' '$README'"
check "README documents knowledge-designer-expert" \
  "grep -q 'knowledge-designer-expert' '$README'"

echo ""
echo "--- 4. All 5 recipes documented ---"
check "README documents knowledge-pipeline recipe" \
  "grep -q 'knowledge-pipeline' '$README'"
check "README documents domain-discovery recipe" \
  "grep -q 'domain-discovery' '$README'"
check "README documents sst-full-pipeline recipe" \
  "grep -q 'sst-full-pipeline' '$README'"
check "README documents sst-quick-sketch recipe" \
  "grep -q 'sst-quick-sketch' '$README'"
check "README documents sst-diagnostic-review recipe" \
  "grep -q 'sst-diagnostic-review' '$README'"

echo ""
echo "--- 5. All 5 modes documented ---"
check "README documents domain-discovery mode" \
  "grep -q 'domain-discovery' '$README'"
check "README documents domain-exploration mode" \
  "grep -q 'domain-exploration' '$README'"
check "README documents sst-modeling mode" \
  "grep -q 'sst-modeling' '$README'"
check "README documents disambiguation mode" \
  "grep -q 'disambiguation' '$README'"
check "README documents validation mode" \
  "grep -q 'validation' '$README'"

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

**Step 2: Make the script executable**

```bash
chmod +x /home/dicolomb/amplifier-knowledge-extractor/tests/test_readme_accuracy.sh
```

**Step 3: Run to verify which checks fail**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_readme_accuracy.sh
```

The current README is missing several things the tests require (it doesn't document `domain-discoverer`, `domain-scribe`, `knowledge-pipeline` recipe, the three Pause steps, or the correct installation command). Expect at least 10 failures. This is correct — the tests are failing because the README needs to be rewritten.

---

## Task 6: Rewrite README.md → Verify Tests → Commit

**Files:**
- Modify: `README.md` *(in the submodule — full rewrite)*

**Step 1: Read the current README so the tool allows you to overwrite it**

```bash
cat -n /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer/README.md
```

**Step 2: Replace the entire file contents with the following**

Write `/home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer/README.md` with this exact content:

```markdown
# knowledge-designer

Domain modeling and knowledge design — guided by Semantic Spacetime (SST) γ(3,4).

---

## Installation

```bash
amplifier bundle add --app "git+https://github.com/colombod/amplifier-bundle-knowledge-designer@main#subdirectory=behaviors/knowledge-designer.yaml"
```

---

## How to Use

Start a session in your project directory, then follow these steps.

### Step 1 — Activate discovery mode

```
/mode domain-discovery
```

### Step 2 — Answer the interviewer's questions

The interviewer asks open-ended questions about your domain. Answer naturally — no SST knowledge required. The interviewer does not model or classify anything at this stage.

### Step 3 — Wait for discovery artifacts to be written

When the interview concludes, the system produces three artifacts automatically:

- `discovery/domain-brief.md` — a structured narrative of your domain
- `discovery/domain-model.dot` — a draft DOT sketch
- `discovery/domain-context.yaml` — the pipeline handoff file

### Step 4 — The pipeline fires

Once the artifacts pass the gate checklist, the pipeline launches automatically. You do not need to run any command.

### Step 5 — Pause 1: Review your domain brief

The pipeline pauses and shows you a summary of what was captured. Confirm accuracy, or describe what to refine. Reply `proceed` when satisfied.

### Step 6 — Research and dual modeling run automatically

The pipeline runs domain research, then produces two independent SST models (prescriptive and diagnostic). This takes 20–40 minutes — no action needed.

### Step 7 — Pause 2: D-NN investigation decision

The pipeline pauses and shows both model summaries plus the list of D-NN divergences — points where the two models disagree. Decide which to investigate:

- `all` — investigate every divergence (recommended)
- `D-01 D-03` — space-separated list of specific IDs
- `none` — skip investigation, proceed directly to reconciliation

### Step 8 — Investigation and reconciliation run automatically

The constraint investigator resolves each selected D-NN, then the reconciler produces the unified model. This takes 10–30 minutes — no action needed.

### Step 9 — Pause 3: Accept or refine the final model

The pipeline pauses and shows the unified model summary, the path to the final DOT diagram, and the uncertainty count. Reply `done` to finish, or describe which nodes to refine.

---

## Power-User Reference

### Modes

| Mode | Purpose | Activate directly when... |
|------|---------|--------------------------|
| `domain-discovery` | Guided interview + discovery artifacts + pipeline launch | Starting a new domain from scratch |
| `domain-exploration` | Free-form domain exploration with SST hints allowed | Reviewing or extending an existing domain without committing to a model |
| `sst-modeling` | Strict SST classification — constraint violations are hard errors | Classifying entities with high confidence using the full γ(3,4) rule set |
| `disambiguation` | D-NN conflict resolution — every open divergence must reach `resolved` or `deferred` | Working through an open divergence register |
| `validation` | Read-only audit against the γ(3,4) constraint system | Verifying a completed model — zero findings = verified |

### Recipes

| Recipe | What it does | Run standalone when... |
|--------|-------------|------------------------|
| `knowledge-pipeline` | Full post-discovery pipeline: domain review → research → dual modeling → D-NN investigation → unified model | You have discovery artifacts and want to run the pipeline without going through mode-driven discovery |
| `domain-discovery` | Interview + scribe artifact production only (no pipeline) | You want discovery artifacts without automatically triggering the pipeline |
| `sst-full-pipeline` | Full SST pipeline starting from a plain domain topic string | You already know the domain well and want to skip discovery |
| `sst-quick-sketch` | Fast prescriptive-only draft, no D-NN investigation | You want a quick sketch of a domain you know well |
| `sst-diagnostic-review` | Audit an existing knowledge structure against SST; produces a formal D-NN register | You have an existing taxonomy or model to review |

### Agents

| Agent | Tier / Role | Invoke directly when... |
|-------|------------|------------------------|
| `knowledge-designer:domain-discoverer` | Discovery / Interview | You want the interview step only, without producing artifacts |
| `knowledge-designer:domain-scribe` | Discovery / Artifact production | You have a completed handoff note and want to produce artifacts without re-running the interview |
| `knowledge-designer:domain-researcher` | Tier 1 / Domain research | You want structured domain observations from a context file, without triggering modeling |
| `knowledge-designer:sst-prescriptive-modeler` | Tier 2 / Prescriptive classification | You want a fresh prescriptive SST model from research observations |
| `knowledge-designer:sst-diagnostic-analyzer` | Tier 2 / Diagnostic analysis | You want to audit existing structures for SST constraint violations |
| `knowledge-designer:sst-reconciler` | Tier 3 / Reconciliation | You want to merge two models or produce a D-NN divergence register |
| `knowledge-designer:sst-constraint-investigator` | Tier 3 / D-NN investigation | You want to resolve a single specific D-NN divergence with a verdict and rule citation |
| `knowledge-designer:sst-knowledge-expert` | Tier 4 / SST formalism oracle | You have a γ(3,4) formalism question, need specific rule citations, or want to compare SST to another ontology |
| `knowledge-designer:knowledge-extractor` | Generic / Extraction | You want structured knowledge extracted from documents, codebases, or conversations |
| `knowledge-designer:knowledge-architect` | Generic / Structure design | You want to design a taxonomy, schema, or knowledge graph from scratch |
| `knowledge-designer:knowledge-designer-expert` | Generic / KM methodology | You have a knowledge management design pattern question or need a methodology consultation |

---

For internals, theory, and protocol documentation, see `docs/`.
```

**Step 3: Run the README accuracy tests**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_readme_accuracy.sh
```

Expected output:
```
Results: <N> passed, 0 failed
ALL TESTS PASSED
```

If any check fails, find the failing check description, search the README for the missing string, and add it. The checks are simple substring matches — if `domain-discoverer` is missing, it needs to appear somewhere in the file.

**Step 4: Also confirm the existing mode wiring tests still pass**

```bash
bash tests/test_modes_wiring.sh
```

Expected: ALL TESTS PASSED. The README rewrite must not have accidentally affected any mode files.

**Step 5: Commit**

```bash
# Commit the README rewrite in the submodule
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add README.md
git commit -m "docs: rewrite README as user-facing how-to guide with power-user reference tables"

# Commit the README test file in the parent repo
cd /home/dicolomb/amplifier-knowledge-extractor
git add tests/test_readme_accuracy.sh
git commit -m "test: add README accuracy tests for all agents, recipes, modes, and install command"
```

---

## Final Verification

After all 6 tasks are complete, run the full test suite from the parent repo root:

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_modes_wiring.sh
bash tests/test_knowledge_pipeline_recipe.sh
bash tests/test_readme_accuracy.sh
```

All three scripts must exit with `ALL TESTS PASSED`. If any script exits with failures, read the FAIL lines and fix the root cause before considering the work done.

---

## What Was NOT Changed

The following files were intentionally left unchanged. Do not touch them:

- `behaviors/knowledge-designer.yaml` — already correct (commit `2150a54`)
- `modes/domain-exploration.md`
- `modes/sst-modeling.md`
- `modes/disambiguation.md`
- `modes/validation.md`
- `recipes/domain-discovery.yaml`
- `recipes/sst-full-pipeline.yaml`
- `recipes/sst-quick-sketch.yaml`
- `recipes/sst-diagnostic-review.yaml`
- All files in `agents/`, `context/`, `docs/`

If you find yourself editing any of these, stop — you are outside the scope of this plan.

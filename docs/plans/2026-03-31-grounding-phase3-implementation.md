# Grounding Verification Phase 3 Implementation Plan

> **Execution:** Use the subagent-driven-development workflow to implement this plan.

**Goal:** Add a standalone `grounding-refinement.yaml` recipe and a model fitness-testing step to `knowledge-pipeline.yaml` before Pause 3.

**Architecture:** Phase 3 adds two deliverables. First, a new standalone recipe that lets users target quarantined elements from any prior pipeline run — it reads the quarantine register, collects per-element user decisions (supply evidence / consult an agent / exclude / skip), runs the domain-researcher and grounding-verifier against the selected elements only, then promotes resolved elements back into the canonical model. Second, a fitness-testing step is inserted into the pipeline's reconciliation stage (before Pause 3), which runs structural, reasoning, and inference-quality checks against the final unified model and surfaces a fitness verdict at the gate.

**Tech Stack:** YAML (recipes), Bash (tests). No Python, no pytest. TDD cycle: write bash check → verify it fails → implement YAML → verify it passes → commit.

---

## Repo layout — read this before touching anything

There are **two separate git repositories** involved. They look like one directory tree, but each has its own independent git history.

| Directory | What it is | Git commands go here |
|---|---|---|
| `/home/dicolomb/amplifier-knowledge-extractor/` | **Parent repo** — owns `tests/` | `cd` here before committing test files |
| `/home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer/` | **Bundle submodule** — owns `recipes/` | `cd` here before committing recipe files |

**Tests always run from the parent repo root:**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_refinement_recipe.sh
```

**File paths in tests are relative to that parent root**, so `amplifier-bundle-knowledge-designer/recipes/grounding-refinement.yaml` is correct.

---

## What Phases 1 and 2 already delivered (do NOT touch these)

Phase 1 created the `grounding-verifier` agent at `agents/grounding-verifier.md`.  
Phase 2 added three verifier steps to `knowledge-pipeline.yaml` (before each pause gate) and added `evidence_pool` as a context variable that accumulates during Stage 1.

Phase 3 builds on those — it needs `grounding-verifier` to exist and `evidence_pool` to be available.

---

## Task 1: Write the failing test script

**Files:**
- Create: `tests/test_grounding_refinement_recipe.sh` *(in parent repo)*

### Step 1: Write the test file

Create `/home/dicolomb/amplifier-knowledge-extractor/tests/test_grounding_refinement_recipe.sh` with this exact content:

```bash
#!/usr/bin/env bash
# Test: grounding-refinement.yaml — structural validation
# Run from repo root: bash tests/test_grounding_refinement_recipe.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
RECIPE="amplifier-bundle-knowledge-designer/recipes/grounding-refinement.yaml"
PIPELINE="amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml"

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

echo "=== Recipe: grounding-refinement Tests ==="
echo ""

# Section 1: File exists
echo "-- Section 1: File exists --"
check "grounding-refinement.yaml exists at expected path" \
  "test -f '$RECIPE'"

# Section 2: Recipe header
echo ""
echo "-- Section 2: Recipe header --"
check "Declares name: \"grounding-refinement\"" \
  "grep -qE 'name:[[:space:]]+.?grounding-refinement.?' '$RECIPE'"

# Section 3: Context variables
echo ""
echo "-- Section 3: Context variables --"
check "Declares quarantine_register_path" \
  "grep -q 'quarantine_register_path' '$RECIPE'"
check "Declares model_path" \
  "grep -q 'model_path' '$RECIPE'"
check "Declares domain_context_path" \
  "grep -q 'domain_context_path' '$RECIPE'"

# Section 4: Required stages
echo ""
echo "-- Section 4: Required stages --"
check "Has load-and-present stage" \
  "grep -q 'load-and-present' '$RECIPE'"
check "Has targeted-research stage" \
  "grep -q 'targeted-research' '$RECIPE'"
check "Has re-verification stage" \
  "grep -q 're-verification' '$RECIPE'"
check "Has model-update stage" \
  "grep -q 'model-update' '$RECIPE'"

# Section 5: Required agents
echo ""
echo "-- Section 5: Required agents --"
check "References grounding-verifier agent" \
  "grep -q 'grounding-verifier' '$RECIPE'"
check "References domain-researcher agent" \
  "grep -q 'domain-researcher' '$RECIPE'"

# Section 6: Approval gates
echo ""
echo "-- Section 6: Approval gates --"
check "At least 2 approval: occurrences" \
  "[ \"\$(grep -c 'approval:' '$RECIPE')\" -ge 2 ]"
check "Does NOT contain default: \"deny\"" \
  "! grep -q 'default:.*deny' '$RECIPE'"

# Section 7: knowledge-pipeline.yaml fitness testing
echo ""
echo "-- Section 7: knowledge-pipeline.yaml fitness testing --"
check "knowledge-pipeline.yaml contains fitness-testing step" \
  "grep -q 'fitness-testing' '$PIPELINE'"
check "knowledge-pipeline.yaml contains fitness_report output key" \
  "grep -q 'fitness_report' '$PIPELINE'"
check "knowledge-pipeline.yaml Pause 3 gate prompt contains overall_verdict" \
  "grep -q 'overall_verdict' '$PIPELINE'"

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

### Step 2: Run the test — verify all 16 checks fail

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_refinement_recipe.sh
```

Expected: 0 passed, **16 failed**, exit code 1. All failures are expected — neither file exists yet.

If you see fewer than 16 FAILs, read the output carefully. The check for `Does NOT contain default: "deny"` will PASS even now (because the file doesn't exist, `grep` can't find "deny" in it). That's fine — it means 15 FAILs and 1 PASS.

### Step 3: Commit the test to the parent repo

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
git add tests/test_grounding_refinement_recipe.sh
git commit -m "test: add structural validation tests for grounding-refinement recipe (Phase 3)"
```

---

## Task 2: Add fitness-testing step to knowledge-pipeline.yaml

**Files:**
- Modify: `amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml` *(in submodule)*

### Step 1: Read the file before editing

This is mandatory. The editing tool will refuse to modify a file you haven't read in the current session.

```bash
cat -n /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml
```

The file is 403 lines. The `reconciliation` stage occupies roughly lines 337–403. The `reconcile-final` step ends at:

```yaml
        output: "final_output"
        parse_json: true
        timeout: 900
```

The `approval:` block for Pause 3 starts immediately after that.

### Step 2: Insert the fitness-testing step

In the `reconciliation` stage's `steps:` list, add the following **after** the `reconcile-final` step (after its `timeout: 900` line) and **before** the `approval:` block. The YAML indentation is 6 spaces (matching the other step under `steps:`).

The exact `old_string` to locate the insertion point:

```yaml
        output: "final_output"
        parse_json: true
        timeout: 900

    approval:
```

Replace it with:

```yaml
        output: "final_output"
        parse_json: true
        timeout: 900

      - id: "fitness-testing"
        agent: "knowledge-designer:sst-knowledge-expert"
        prompt: |
          Run model fitness tests against the unified SST model.

          Domain: {{domain_name}}
          Unified model: {{final_output.unified_model}}
          DOT path: {{reconciliation_dot_path}}

          Run three categories of tests:

          STRUCTURAL TESTS:
          1. Orphaned nodes — nodes with no incoming or outgoing edges (domain gaps)
          2. Circular dependencies — cycles in causal/derivation chains (reasoning traps)
          3. Connectivity — is the graph connected? How many components?

          REASONING TESTS — check these specific paths exist:
          - Can you trace from any focal point entity to at least one boundary entity?
          - Does every temporal marker connect to at least one event-type entity?
          - Are all scope_in entities from domain-context.yaml represented as nodes?

          INFERENCE QUALITY TESTS:
          - Ratio of direct_evidence nodes to logical_implication nodes (flag if <50% direct)
          - Maximum depth of supported_inference chains (flag if >3 hops from direct_evidence)
          - Coverage: are all domain focal points from domain-context.yaml present?

          Return a fitness report JSON:
          {
            "structural": {"orphaned_count": 0, "cycle_count": 0, "component_count": 1, "structural_pass": true},
            "reasoning": {"focal_to_boundary": true, "temporal_connected": true, "scope_coverage_pct": 100, "reasoning_pass": true},
            "inference_quality": {"direct_evidence_ratio": 0.8, "max_inference_depth": 2, "focal_coverage_pct": 100, "quality_pass": true},
            "overall_verdict": "PASS | WARN | FAIL",
            "recommendation": "accept | refine | return_to_discovery"
          }
        output: "fitness_report"
        timeout: 600

    approval:
```

### Step 3: Update the Pause 3 gate prompt

The existing Pause 3 `approval:` block ends the file (lines ~388–403). Its current `prompt:` section is:

```yaml
      prompt: |
        === RECONCILIATION COMPLETE ===

        The final unified SST model has been produced. Review:
          - The verified_dot graph for structural correctness
          - The resolution_log to confirm each D-NN was resolved as expected
          - The unresolved list for any outstanding divergences
          - The confidence_assessment narrative

        Approve with "done" to accept the final model.
        Approve with "refine" to request a refinement pass (pipeline will loop).
        Deny to stop here without finalising.
```

Replace it with:

```yaml
      prompt: |
        === RECONCILIATION COMPLETE ===

        The final unified SST model has been produced. Review:
          - The verified_dot graph for structural correctness
          - The resolution_log to confirm each D-NN was resolved as expected
          - The unresolved list for any outstanding divergences
          - The confidence_assessment narrative

        Model fitness: {{fitness_report.overall_verdict}}
          Structural: {{fitness_report.structural.structural_pass}}
          Reasoning: {{fitness_report.reasoning.reasoning_pass}}
          Inference quality: {{fitness_report.inference_quality.quality_pass}}
          Recommendation: {{fitness_report.recommendation}}

        Approve with "done" to accept the final model.
        Approve with "refine" to request a refinement pass (pipeline will loop).
        Deny to stop here without finalising.
```

### Step 4: Also update the CHANGELOG comment near the top of the file

The existing changelog block ends with:

```yaml
# v1.0.0 (2026-03-31):
#   - Initial recipe implementation
#   - Five-stage pipeline: domain-review, research, dual-modeling, investigation, reconciliation
#   - Three approval gates (domain confirm, D-NN selection, final accept)
#   - Foreach loop over approved D-NN divergences (max_iterations: 50)
```

Add a new entry after it:

```yaml
# v1.3.0 (2026-03-31):
#   - Phase 3: Add fitness-testing step before Pause 3 (sst-knowledge-expert)
#   - Update Pause 3 gate prompt to display fitness_report summary
#   - fitness_report output: structural, reasoning, inference_quality, overall_verdict
```

### Step 5: Run the test — verify checks 14–16 now pass

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_refinement_recipe.sh
```

Expected: Checks 14, 15, 16 **PASS** (fitness-testing, fitness_report, overall_verdict). Checks 1–13 still **FAIL** (grounding-refinement.yaml does not exist yet). Total: 3 passed, 13 failed.

### Step 6: Commit to the submodule

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add recipes/knowledge-pipeline.yaml
git commit -m "feat: add model fitness-testing step to knowledge-pipeline before Pause 3 (Phase 3)"
```

---

## Task 3: Create grounding-refinement.yaml

**Files:**
- Create: `amplifier-bundle-knowledge-designer/recipes/grounding-refinement.yaml` *(in submodule)*

### Step 1: Create the recipe file

Create `/home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer/recipes/grounding-refinement.yaml` with this exact content:

```yaml
# =============================================================================
# Grounding Refinement — Targeted Remediation of Quarantined Elements
# =============================================================================
#
# What it does: targeted remediation of quarantined elements from a previous
# knowledge-pipeline run. Reads the quarantine register, presents each entry
# with what it claimed and why it failed, collects per-element user decisions,
# runs targeted research via domain-researcher, re-verifies with the
# grounding-verifier (two-pass, 2-iteration feedback loop), and promotes
# resolved elements back into the canonical model. Operates on quarantined
# elements only — does not re-run the full pipeline.
#
# How to invoke:
#   recipes(operation="execute",
#           recipe_path="@knowledge-designer:recipes/grounding-refinement.yaml",
#           context={
#             "quarantine_register_path": "quarantine-register.yaml",
#             "model_path": "path/to/canonical-model.yaml",
#             "domain_context_path": "discovery/domain-context.yaml"
#           })
#
# When to use: after a knowledge-pipeline run that produced quarantined
# elements. Can be run as many times as needed until the register is empty or
# remaining elements are permanently excluded.
#
# =============================================================================
# CHANGELOG
# =============================================================================
#
# v1.0.0 (2026-03-31):
#   - Initial recipe implementation
#   - Four stages: load-and-present, targeted-research, re-verification, model-update
#   - Two approval gates: annotation gate (per-element user decisions) + results gate
#   - Two-pass grounding-verifier with 2-iteration feedback loop
#
# =============================================================================

name: "grounding-refinement"
description: "Targeted remediation of quarantined elements from a previous knowledge-pipeline run. Operates on quarantined elements only — does not re-run the full pipeline."
version: "1.0.0"
tags: ["sst", "grounding", "quarantine", "remediation", "staged"]

context:
  quarantine_register_path: "quarantine-register.yaml"
  model_path: ""           # required: path to canonical model to update
  domain_context_path: ""  # required: domain context for research agent reference
  _approval_message: "proceed"
  evidence_pool: ""        # built during targeted research stage

stages:
  # ---------------------------------------------------------------------------
  # Stage 1: Load and Present — Read register, display quarantined elements
  # ---------------------------------------------------------------------------
  - name: "load-and-present"
    steps:
      - id: "load-register"
        agent: "knowledge-designer:sst-reconciler"
        prompt: |
          Read the quarantine register at {{quarantine_register_path}}.
          Produce a structured summary of every entry with status=quarantined:
          id, element_id, what it claimed, why it failed, how many correction_attempts.
          Format as a clear table.
        output: "quarantine_summary"
        timeout: 300

    approval:
      required: true
      prompt: |
        === QUARANTINED ELEMENTS ===

        {{quarantine_summary}}

        For each quarantined element, choose an action:
          - Supply new evidence: `QR-001: source=<ref>, quote=<exact text>`
          - Name an agent to consult: `QR-001: agent=foundation:foundation-expert`
          - Permanently exclude: `QR-001: exclude`
          - Leave for later: `QR-001: skip`

        Reply with one line per element you want to act on.
        Elements you skip stay quarantined.
      timeout: 600
      default: "skip"

  # ---------------------------------------------------------------------------
  # Stage 2: Targeted Research — Parse decisions, gather evidence
  # ---------------------------------------------------------------------------
  - name: "targeted-research"
    steps:
      - id: "annotate-selections"
        agent: "knowledge-designer:sst-reconciler"
        prompt: |
          Parse {{_approval_message}} to extract user decisions per quarantine ID.
          Return a JSON list of objects with fields:
            qr_id: the quarantine register ID (e.g. "QR-001")
            action: one of supply | agent | exclude | skip
            value: the source_ref string, agent_name string, or null
        output: "user_decisions"
        timeout: 300

      - id: "targeted-research"
        agent: "knowledge-designer:domain-researcher"
        prompt: |
          For each element where action=supply or action=agent in user_decisions,
          gather evidence to support that element's grounding claim.

          For action=agent: invoke the named agent and capture its output as
          source type agent_output.

          For action=supply: validate the supplied reference is traceable — confirm
          the quoted excerpt exists in the cited source.

          Build a targeted evidence pool from all gathered sources.

          Domain context: {{domain_context_path}}.
        output: "refinement_evidence_pool"
        timeout: 900

  # ---------------------------------------------------------------------------
  # Stage 3: Re-Verification — Two-pass audit of refined elements
  # ---------------------------------------------------------------------------
  - name: "re-verification"
    steps:
      - id: "verify-refined"
        agent: "knowledge-designer:grounding-verifier"
        prompt: |
          Re-audit only the elements in user_decisions where action=supply or
          action=agent. Use the evidence pool: {{refinement_evidence_pool}}.
          This is iteration 1. Apply the standard 2-iteration feedback loop:
          send structured feedback to the producing agent for any failing element;
          grant one additional correction attempt.
        output: "refinement_verification_pass1"
        timeout: 600

      - id: "verify-refined-pass2"
        agent: "knowledge-designer:grounding-verifier"
        prompt: |
          Re-audit elements that failed pass1 from {{refinement_verification_pass1}}.
          This is iteration 2 — the final pass. Quarantine anything still failing.
          Do not issue further feedback.
        output: "refinement_verification_pass2"
        timeout: 600

  # ---------------------------------------------------------------------------
  # Stage 4: Model Update — Promote resolved elements, update register
  # ---------------------------------------------------------------------------
  - name: "model-update"
    steps:
      - id: "update-model"
        agent: "knowledge-designer:sst-reconciler"
        prompt: |
          Update the canonical model at {{model_path}} by promoting resolved
          elements (those that passed re-verification) back into the model with
          their verified grounding blocks.

          Mark excluded elements as permanently excluded in the quarantine
          register (set status: excluded).

          Increment correction_attempts on elements that still failed after
          pass2 (leave status: quarantined).

          Produce an updated quarantine register reflecting all status changes.

          Regenerate the DOT diagram with updated tier colouring using the
          standard grounding legend:
            - Green fill: direct_evidence
            - Amber fill: supported_inference
            - Red-orange fill: logical_implication
            - Red fill + dashed border: quarantined

          Return a summary with resolved count, excluded count,
          still-quarantined count, and DOT diagram path.
        output: "update_summary"
        timeout: 600

    approval:
      required: true
      prompt: |
        === REFINEMENT COMPLETE ===

        {{update_summary}}

        Refinement complete. Reply `done` to accept, or describe further
        refinements needed.
      timeout: 300
      default: "done"
```

### Step 2: Run the test — verify all 16 checks pass

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_grounding_refinement_recipe.sh
```

Expected: **16 passed, 0 failed**, `ALL TESTS PASSED`, exit code 0.

If any check fails, compare the output carefully:

| Failing check | What to look for |
|---|---|
| `name: "grounding-refinement"` | The `name:` line must use double quotes exactly: `name: "grounding-refinement"` |
| `At least 2 approval: occurrences` | Count `approval:` in the file: `grep -c 'approval:' grounding-refinement.yaml` — needs ≥ 2 |
| `Does NOT contain default: "deny"` | Means it found `deny` somewhere — check for typos |
| Any stage name check | The stage `name:` values must be exactly `load-and-present`, `targeted-research`, `re-verification`, `model-update` |

### Step 3: Commit to the submodule

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add recipes/grounding-refinement.yaml
git commit -m "feat: add grounding-refinement recipe for targeted quarantine remediation (Phase 3)"
```

---

## Task 4: Run the full test suite and commit all

### Step 1: Run all tests from parent repo root

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
for f in tests/test_*.sh; do
  echo "--- $f ---"
  bash "$f"
  echo ""
done
```

Expected: every script exits `ALL TESTS PASSED`. The new `test_grounding_refinement_recipe.sh` must pass. All pre-existing tests must still pass — Phase 3 only adds a new step to the reconciliation stage and does not touch any agent files, modes, or existing test targets.

If a pre-existing test fails, compare the failure message to the change you made. The most likely cause is an indentation or whitespace error introduced to `knowledge-pipeline.yaml` during the fitness-testing insertion. Re-read the file and confirm the YAML structure is valid.

### Step 2: Update the parent repo's submodule pointer

The parent repo tracks the submodule at a specific commit SHA. After committing in the submodule, the parent repo will show the submodule as modified. Record that updated pointer.

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
git add amplifier-bundle-knowledge-designer
git commit -m "chore: update knowledge-designer submodule — Phase 3 grounding refinement + fitness testing"
```

### Step 3: Verify the final state

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
git log --oneline -5
```

You should see (newest first):
1. `chore: update knowledge-designer submodule — Phase 3 ...`
2. `test: add structural validation tests for grounding-refinement recipe (Phase 3)`
3. Prior commits unchanged

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git log --oneline -5
```

You should see (newest first):
1. `feat: add grounding-refinement recipe for targeted quarantine remediation (Phase 3)`
2. `feat: add model fitness-testing step to knowledge-pipeline before Pause 3 (Phase 3)`
3. Prior commits unchanged

---

## Quick reference: what Phase 3 delivers

| File | Change |
|---|---|
| `tests/test_grounding_refinement_recipe.sh` | New — 16 structural checks (parent repo) |
| `recipes/grounding-refinement.yaml` | New — standalone targeted remediation recipe |
| `recipes/knowledge-pipeline.yaml` | Modified — `fitness-testing` step added before Pause 3; Pause 3 gate prompt updated |

### Checks that stay green throughout

The following existing tests must continue to pass without any changes:
- `tests/test_knowledge_pipeline_recipe.sh` — the new fitness-testing step does not break any existing check (no `deny` defaults introduced, approval count still ≥ 3, all existing agent references unchanged)
- All agent tests — Phase 3 does not touch any `agents/` files
- All mode tests — Phase 3 does not touch any `modes/` files

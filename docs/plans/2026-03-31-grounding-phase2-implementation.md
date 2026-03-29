# Grounding Verification — Phase 2 Implementation Plan

> **Execution:** Use the subagent-driven-development workflow to implement this plan.

**Goal:** Integrate the grounding verification system into `knowledge-pipeline.yaml` by inserting three verifier steps (one before each pause gate), adding `evidence_pool` and `quarantine_register` context variables, adding DOT output steps, and updating all gate prompts to surface quarantine summaries.

**Architecture:** All changes are confined to a single file (`recipes/knowledge-pipeline.yaml`) in the bundle submodule. A new bash test file (`tests/test_knowledge_pipeline_grounding.sh`) in the parent repo drives TDD. Every recipe edit is verified by running the bash test suite before committing. No agent `.md` files, no new recipe files, no mode files — those are Phase 1 and Phase 3 concerns.

**Tech Stack:** YAML recipe file, bash test scripts. TDD cycle: write bash check → verify it fails → edit YAML → verify it passes → commit.

---

## Repository Layout

```
/home/dicolomb/amplifier-knowledge-extractor/          ← parent repo (run tests here)
  tests/
    test_knowledge_pipeline_recipe.sh                  ← existing test (do not touch)
    test_knowledge_pipeline_grounding.sh               ← NEW (you create this)
  amplifier-bundle-knowledge-designer/                 ← git submodule
    recipes/
      knowledge-pipeline.yaml                          ← the only recipe file you edit
    agents/
      grounding-verifier.md                            ← exists (Phase 1 created it)
```

**Run tests from the parent repo root only:**
```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_grounding.sh
```

---

## Assumptions

- Phase 1 is complete: `agents/grounding-verifier.md` exists in the bundle submodule.
- You are not creating or modifying any agent `.md` files, mode files, or context files.
- You are not creating `recipes/grounding-refinement.yaml` — that is Phase 3.
- The `grounding-verifier` agent handles the feedback loop and quarantine logic internally; the recipe step just invokes it with a prompt.

---

## TDD Cycle for This Plan

Each task follows this exact sequence:
1. **Write the bash check** (or the YAML) — one step
2. **Run the test** — one command
3. **Verify the expected result** (FAIL before implementation, PASS after)
4. **Commit** — one command

Never skip the "run test to verify it fails" step. That verification proves the test is real.

---

## Intermediate Commit Strategy

- **Test file commits** go to the **parent repo** (`/home/dicolomb/amplifier-knowledge-extractor`)
- **Recipe change commits** go to the **bundle submodule** (`amplifier-bundle-knowledge-designer/`)
- After all recipe changes are committed in the submodule, Task 11 updates the parent repo's submodule pointer

---

### Task 1: Create the Failing Test Suite

**Files:**
- Create: `tests/test_knowledge_pipeline_grounding.sh` (in parent repo)

**Step 1: Write the test file**

Create `/home/dicolomb/amplifier-knowledge-extractor/tests/test_knowledge_pipeline_grounding.sh` with this exact content:

```bash
#!/usr/bin/env bash
# Test: knowledge-pipeline.yaml — grounding verification integration checks
# Run from repo root: bash tests/test_knowledge_pipeline_grounding.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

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

echo "=== Recipe: knowledge-pipeline Grounding Integration Tests ==="
echo ""

# Section 1: Grounding context variables
echo "-- Section 1: Grounding context variables --"
check "Declares evidence_pool context variable" \
  "grep -q 'evidence_pool' '$RECIPE'"
check "Declares quarantine_register context variable" \
  "grep -q 'quarantine_register' '$RECIPE'"

# Section 2: Grounding agent references
echo ""
echo "-- Section 2: Grounding agent references --"
check "References grounding-verifier agent" \
  "grep -q 'grounding-verifier' '$RECIPE'"
check "At least 3 references to grounding-verifier (one per gate)" \
  "[ \"\$(grep -c 'grounding-verifier' '$RECIPE')\" -ge 3 ]"

# Section 3: Verifier steps
echo ""
echo "-- Section 3: Verifier steps --"
check "Has verify-discovery step" \
  "grep -q 'verify-discovery' '$RECIPE'"
check "Has verify-modeling step" \
  "grep -q 'verify-modeling' '$RECIPE'"
check "Has verify-reconciliation step" \
  "grep -q 'verify-reconciliation' '$RECIPE'"
check "Has capture-evidence-pool step" \
  "grep -q 'capture-evidence-pool' '$RECIPE'"

# Section 4: Gate prompt content
echo ""
echo "-- Section 4: Gate prompt content --"
check "References quarantine-register.yaml in gate prompts" \
  "grep -q 'quarantine-register.yaml' '$RECIPE'"
check "References grounding.dot file in gate prompts or step prompts" \
  "grep -q 'grounding.dot' '$RECIPE'"

# Section 5: Stage prompt grounding requirements
echo ""
echo "-- Section 5: Stage prompt grounding requirements --"
check "Requests grounding: block in stage 2 prompts" \
  "grep -q 'grounding:' '$RECIPE'"
check "Passes {{evidence_pool}} to stage 2 modeling prompts" \
  "grep -q '{{evidence_pool}}' '$RECIPE'"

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

**Step 2: Run the test to verify all 12 checks fail**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_grounding.sh
```

Expected output: 12 lines starting with `FAIL:`, ending with `SOME TESTS FAILED` and exit code 1.

If any check passes unexpectedly, stop and re-read the RECIPE path — the existing recipe may already contain that string.

**Step 3: Commit the test file (parent repo)**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
git add tests/test_knowledge_pipeline_grounding.sh
git commit -m "test: add grounding verification integration checks for knowledge-pipeline (all failing)"
```

---

### Task 2: Read the Recipe File Before Editing

**Files:**
- Read: `amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml`

**Step 1: Read the file**

Use the `read_file` tool on `amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml`.

This is not optional. The `edit_file` tool refuses to run unless you have read the file in the current session. Do this before any of Tasks 3–9.

No commit needed — this task has no output.

---

### Task 3: Add Grounding Context Variables

**Files:**
- Modify: `amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml`

**Step 1: Write the edit**

Find this exact block in the recipe (lines 66–69):

```yaml
context:
  discovery_output_dir: "discovery"   # Directory holding prior discovery artifacts
  domain_name: ""                      # Domain name for context; optional
  _approval_message: "proceed"         # Gate 0 default; each gate overrides at runtime
```

Replace it with:

```yaml
context:
  discovery_output_dir: "discovery"   # Directory holding prior discovery artifacts
  domain_name: ""                      # Domain name for context; optional
  _approval_message: "proceed"         # Gate 0 default; each gate overrides at runtime
  evidence_pool: ""                    # populated after Stage 1 research, passed forward
  quarantine_register: []              # accumulated across all 3 verifier steps
```

**Step 2: Run tests to verify checks 1–2 pass**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_grounding.sh
```

Expected: `evidence_pool` check PASSES, `quarantine_register` check PASSES. 10 checks still FAIL.

**Step 3: Commit (submodule)**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add recipes/knowledge-pipeline.yaml
git commit -m "feat(grounding): add evidence_pool and quarantine_register context variables"
```

---

### Task 4: Add the capture-evidence-pool Step to Stage 1

**Files:**
- Modify: `amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml`

**Step 1: Write the edit**

Find this exact block (the end of Stage 1's `deep-research` step and the comment opening Stage 2):

```yaml
        output: "research_observations"
        parse_json: true
        timeout: 900

  # ---------------------------------------------------------------------------
  # Stage 2: Dual Modeling + Gate 1
```

Replace it with:

```yaml
        output: "research_observations"
        parse_json: true
        timeout: 900

      - id: "capture-evidence-pool"
        agent: "knowledge-designer:domain-researcher"
        prompt: |
          Produce a compact evidence pool summary from the research observations
          gathered in the previous step. This pool is the reference anchor for all
          grounding provenance checks throughout the remainder of the pipeline.

          Research Observations:
          {{research_observations}}

          Discovery artifacts directory: {{discovery_output_dir}}
          Domain name: {{domain_name}}

          1. Produce a compact evidence pool as a JSON array of source objects.
             Each source object must have:
               - "type": "document" | "tool_result" | "agent_output" | "interview"
               - "ref": path, agent name + session ID, tool call ID, or interview turn
               - "quote": exact excerpt that supports this element

          2. Write a DOT file to {{discovery_output_dir}}/research-observations.dot
             representing the evidence graph. Apply the grounding tier colour legend:
               - Green fill: direct_evidence (fully traceable source)
               - Amber fill: supported_inference (derived, cannot propagate)
               - Red-orange fill: logical_implication (unverified, human review)

          Return a JSON object with exactly these keys:
          - "evidence_pool": array of source objects as described above
          - "dot_path": the path where research-observations.dot was written
        output: "evidence_pool"
        parse_json: true
        timeout: 600

  # ---------------------------------------------------------------------------
  # Stage 2: Dual Modeling + Gate 1
```

**Step 2: Run tests to verify check 7 passes**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_grounding.sh
```

Expected: `capture-evidence-pool` check PASSES. 9 checks still FAIL.

**Step 3: Commit (submodule)**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add recipes/knowledge-pipeline.yaml
git commit -m "feat(grounding): add capture-evidence-pool step to Stage 1"
```

---

### Task 5: Update Stage 2 Prompts with Grounding Block Requirements

**Files:**
- Modify: `amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml`

This task makes two separate edits — one per modeling step.

**Step 1a: Update the prescriptive-modeling prompt**

Find this exact text (at the end of the `prescriptive-modeling` step's prompt, before the `output:` line):

```yaml
          Return ONLY the structured JSON model.
        output: "prescriptive_model"
```

Replace it with:

```yaml
          Every node and every edge MUST include a populated grounding block:
            grounding:
              tier: direct_evidence | supported_inference | logical_implication
              sources: [{type, ref, quote}]
              derived_from: []   # for supported_inference only
              rationale: "..."
          Evidence pool for citation: {{evidence_pool}}

          Return ONLY the structured JSON model.
        output: "prescriptive_model"
```

**Step 1b: Update the diagnostic-modeling prompt**

Find this exact text (at the end of the `diagnostic-modeling` step's prompt, before the `output:` line):

```yaml
          Return ONLY the structured JSON analysis.
        output: "diagnostic_analysis"
```

Replace it with:

```yaml
          Every node, edge, and identified issue MUST include a populated grounding block:
            grounding:
              tier: direct_evidence | supported_inference | logical_implication
              sources: [{type, ref, quote}]
              derived_from: []   # for supported_inference only
              rationale: "..."
          Evidence pool for citation: {{evidence_pool}}

          Return ONLY the structured JSON analysis.
        output: "diagnostic_analysis"
```

**Step 2: Run tests to verify checks 10–11 pass**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_grounding.sh
```

Expected: `grounding:` check PASSES, `{{evidence_pool}}` check PASSES. 7 checks still FAIL.

**Step 3: Commit (submodule)**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add recipes/knowledge-pipeline.yaml
git commit -m "feat(grounding): add grounding block requirements to Stage 2 modeling prompts"
```

---

### Task 6: Add verify-discovery Step to Stage 0

**Files:**
- Modify: `amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml`

**Step 1: Write the edit**

Find this exact block (end of the `read-discovery` step and start of the Stage 0 approval gate):

```yaml
        output: "domain_summary"
        timeout: 600

    approval:
      required: true
      prompt: |
        === DOMAIN REVIEW COMPLETE ===
```

Replace it with:

```yaml
        output: "domain_summary"
        timeout: 600

      - id: "verify-discovery"
        agent: "knowledge-designer:grounding-verifier"
        prompt: |
          Audit the domain-context.yaml grounding blocks against the discovery
          interview transcript. This is iteration 1 of grounding verification.

          Domain Summary (from discovery artifacts):
          {{domain_summary}}

          Discovery artifacts directory: {{discovery_output_dir}}

          The evidence pool for this stage is the discovery interview transcript
          and any user-supplied sources captured in {{discovery_output_dir}}.

          Audit every element in domain-context.yaml:
          - Does each element have a populated grounding block with a valid tier?
          - For direct_evidence: is source.ref non-empty? Is source.quote traceable
            to the interview transcript or user-supplied sources?
          - For supported_inference: are derived_from IDs present and valid?
          - For logical_implication: flag for human review; no further checks.

          For any failing elements, apply structured feedback and allow one
          correction attempt. After a maximum of 2 iterations total, quarantine
          still-failing elements and write them to quarantine-register.yaml.

          Write a colour-coded DOT diagram of the current domain model state to
          {{discovery_output_dir}}/discovery-grounding.dot using the grounding
          tier colour legend:
            - Green fill: direct_evidence
            - Amber fill: supported_inference
            - Red-orange fill: logical_implication
            - Red fill + dashed border: quarantined

          Produce a verification report as a JSON object with:
          - "audited_count": total elements audited
          - "passed_count": elements that passed
          - "quarantined_count": elements quarantined after 2 iterations
          - "quarantined_elements": array of quarantined element details
          - "tier_downgrades": array of tier downgrades applied with rationale
          - "dot_path": "{{discovery_output_dir}}/discovery-grounding.dot"

          Return ONLY the JSON verification report.
        output: "discovery_verification"
        parse_json: true
        timeout: 600

    approval:
      required: true
      prompt: |
        === DOMAIN REVIEW COMPLETE ===
```

**Step 2: Run tests to verify check 4 passes**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_grounding.sh
```

Expected: `verify-discovery` check PASSES. 6 checks still FAIL.

**Step 3: Commit (submodule)**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add recipes/knowledge-pipeline.yaml
git commit -m "feat(grounding): add verify-discovery step to Stage 0"
```

---

### Task 7: Add verify-modeling and verify-modeling-pass2 Steps to Stage 2

**Files:**
- Modify: `amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml`

**Step 1: Write the edit**

Find this exact block (end of the `diagnostic-modeling` step and start of the Stage 2 approval gate):

```yaml
        output: "diagnostic_analysis"
        parse_json: true
        timeout: 900

    approval:
      required: true
      prompt: |
        === DUAL MODELING COMPLETE ===
```

Replace it with:

```yaml
        output: "diagnostic_analysis"
        parse_json: true
        timeout: 900

      - id: "verify-modeling"
        agent: "knowledge-designer:grounding-verifier"
        prompt: |
          Audit the prescriptive model and diagnostic analysis grounding blocks
          against the evidence pool. This is iteration 1 of grounding verification
          for the dual-modeling stage.

          Prescriptive Model:
          {{prescriptive_model}}

          Diagnostic Analysis:
          {{diagnostic_analysis}}

          Evidence Pool:
          {{evidence_pool}}

          Audit every node and edge in both outputs:
          - Does each element have a populated grounding block with a valid tier?
          - For direct_evidence: is source.ref non-empty? Is source.quote traceable
            to the evidence pool?
          - For supported_inference: are derived_from IDs present? Do they all
            resolve to direct_evidence elements?
          - For logical_implication: flag for human review.

          For any failing elements, return structured feedback describing:
          - What field failed and which check
          - What evidence exists in the pool that could support this element
          - What must be cited in order to pass

          The producing agents will make one additional correction attempt using
          this feedback. Do NOT quarantine on this pass.

          Produce a verification report as a JSON object with:
          - "audited_count": total elements audited
          - "passed_count": elements that passed
          - "quarantined_count": 0 (no quarantine on iteration 1)
          - "violations": array of objects with fields
              "element_id", "element_type", "failed_check", "feedback",
              "evidence_hint"

          Return ONLY the JSON verification report.
        output: "modeling_verification_pass1"
        parse_json: true
        timeout: 600

      - id: "verify-modeling-pass2"
        agent: "knowledge-designer:grounding-verifier"
        prompt: |
          Re-audit elements that failed grounding verification in pass 1.
          The producing agents have had one opportunity to apply corrections.
          This is iteration 2 — quarantine anything still failing.

          Pass 1 Violations (elements that need re-auditing):
          {{modeling_verification_pass1.violations}}

          Prescriptive Model (with corrections incorporated):
          {{prescriptive_model}}

          Diagnostic Analysis (with corrections incorporated):
          {{diagnostic_analysis}}

          Evidence Pool:
          {{evidence_pool}}

          For each element that failed in pass 1:
          - Re-audit against the same grounding rules.
          - If now passing: mark as resolved.
          - If still failing: quarantine — write the entry to quarantine-register.yaml
            and exclude this element from the stage output proceeding to the gate.

          Append all quarantined elements to the quarantine_register context variable.

          Write a colour-coded DOT diagram to modeling-grounding.dot showing the
          full dual-modeling output with grounding tier colours applied:
            - Green fill: direct_evidence
            - Amber fill: supported_inference
            - Red-orange fill: logical_implication
            - Red fill + dashed border: quarantined
            - Double border: element modified by the grounding feedback loop

          Produce a verification report as a JSON object with:
          - "audited_count": total elements re-audited on this pass
          - "passed_count": elements that passed on second attempt
          - "quarantined_count": elements quarantined after 2 iterations
          - "quarantined_elements": array of quarantined element details
          - "dot_path": "modeling-grounding.dot"

          Return ONLY the JSON verification report.
        output: "modeling_verification_pass2"
        parse_json: true
        timeout: 600

    approval:
      required: true
      prompt: |
        === DUAL MODELING COMPLETE ===
```

**Step 2: Run tests to verify checks 3, 5, and 12 pass**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_grounding.sh
```

Expected: `grounding-verifier` check PASSES, `verify-modeling` check PASSES, `at least 3 references` check PASSES. 3 checks still FAIL (verify-reconciliation, quarantine-register.yaml, grounding.dot).

Note: At this point `grounding-verifier` appears 3 times (verify-discovery + verify-modeling + verify-modeling-pass2), so the count check passes.

**Step 3: Commit (submodule)**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add recipes/knowledge-pipeline.yaml
git commit -m "feat(grounding): add verify-modeling and verify-modeling-pass2 steps to Stage 2"
```

---

### Task 8: Add verify-reconciliation and write-reconciliation-dot to Stage 4

**Files:**
- Modify: `amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml`

**Step 1: Write the edit**

Find this exact block (end of the `reconcile-final` step and start of the Stage 4 approval gate):

```yaml
        output: "final_output"
        parse_json: true
        timeout: 900

    approval:
      required: true
      prompt: |
        === RECONCILIATION COMPLETE ===
```

Replace it with:

```yaml
        output: "final_output"
        parse_json: true
        timeout: 900

      - id: "verify-reconciliation"
        agent: "knowledge-designer:grounding-verifier"
        prompt: |
          Audit the final unified model grounding blocks against the evidence pool.
          This is iteration 1 of grounding verification for the reconciled output.

          Final Unified Model:
          {{final_output.unified_model}}

          Evidence Pool:
          {{evidence_pool}}

          Audit every node and edge in the unified model:
          - Does each element have a populated grounding block with a valid tier?
          - For direct_evidence: is source.ref non-empty? Is source.quote traceable
            to the evidence pool?
          - For supported_inference: are derived_from IDs present? Do they all
            resolve to direct_evidence elements?
          - For logical_implication: flag for human review; quarantine any
            logical_implication elements in the final model that lack a human
            annotation confirming acceptance.

          Quarantine any ungrounded elements. Append all quarantined elements
          to the quarantine_register context variable and write entries to
          quarantine-register.yaml.

          Produce a verification report as a JSON object with:
          - "audited_count": total elements audited
          - "passed_count": elements that passed
          - "quarantined_count": elements quarantined
          - "quarantined_elements": array of quarantined element details
          - "tier_distribution": object with counts keyed by tier name
              {"direct_evidence": N, "supported_inference": N, "logical_implication": N}

          Return ONLY the JSON verification report.
        output: "reconciliation_verification"
        parse_json: true
        timeout: 600

      - id: "write-reconciliation-dot"
        agent: "knowledge-designer:sst-reconciler"
        prompt: |
          Produce the final colour-coded DOT diagram of the unified model with
          grounding tier colours applied. Write to reconciliation-grounding.dot.

          Final Unified Model:
          {{final_output.unified_model}}

          Reconciliation Verification:
          {{reconciliation_verification}}

          Apply the grounding tier colour legend consistently to every node and edge:
            - Green fill: direct_evidence — fully grounded
            - Amber fill: supported_inference — grounded, cannot propagate
            - Red-orange fill: logical_implication — unverified, human review required
            - Red fill + dashed border: quarantined — excluded from canonical model
            - Double border: element modified by the grounding feedback loop
            - Dashed edge: unverified or inferred relationship

          Write the DOT file to reconciliation-grounding.dot.

          Return a JSON object with:
          - "dot_path": "reconciliation-grounding.dot"
          - "node_count": total nodes in the diagram
          - "edge_count": total edges in the diagram
        output: "reconciliation_dot_path"
        parse_json: true
        timeout: 300

    approval:
      required: true
      prompt: |
        === RECONCILIATION COMPLETE ===
```

**Step 2: Run tests to verify check 6 passes**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_grounding.sh
```

Expected: `verify-reconciliation` check PASSES. 2 checks still FAIL (quarantine-register.yaml, grounding.dot).

**Step 3: Commit (submodule)**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add recipes/knowledge-pipeline.yaml
git commit -m "feat(grounding): add verify-reconciliation and write-reconciliation-dot to Stage 4"
```

---

### Task 9: Update All Three Gate Prompts

**Files:**
- Modify: `amplifier-bundle-knowledge-designer/recipes/knowledge-pipeline.yaml`

This task makes three separate edits — one per gate. Do them in order.

**Step 1a: Update the Pause 1 gate prompt (Stage 0)**

Find this exact block:

```yaml
        === DOMAIN REVIEW COMPLETE ===

        The discovery artifacts have been read and summarised.

        Review the domain summary above and confirm it accurately represents
        the domain you want to model. Pay particular attention to:
          - Focal points and key entities
          - Scope boundaries
          - Any gaps flagged as "gaps_found"

        Approve with "proceed" to continue to deep SST research.
        Deny to stop here and revisit the discovery artifacts.
```

Replace it with:

```yaml
        === DOMAIN REVIEW COMPLETE ===

        The discovery artifacts have been read, summarised, and grounding-verified.

        Review the domain summary above and confirm it accurately represents
        the domain you want to model. Pay particular attention to:
          - Focal points and key entities
          - Scope boundaries
          - Any gaps flagged as "gaps_found"

        Grounding verification: {{discovery_verification.quarantined_count}} elements quarantined.
        Grounding map: {{discovery_output_dir}}/discovery-grounding.dot
        Full quarantine register: quarantine-register.yaml

        Approve with "proceed" to continue to deep SST research.
        Deny to stop here and revisit the discovery artifacts.
```

**Step 1b: Update the Pause 2 gate prompt (Stage 2)**

Find this exact block:

```yaml
        === DUAL MODELING COMPLETE ===

        Both the prescriptive SST model and the diagnostic analysis have been
        produced. The D-NN divergence candidates are listed in the diagnostic
        analysis above.

        Review the D-NN candidates and decide which divergences to investigate
        in depth via constraint investigation.

        Approve with one of:
          - "all"  — investigate every D-NN candidate
          - "none" — skip constraint investigation, proceed straight to reconciliation
          - A JSON array of D-NN IDs, e.g. ["D-NN-001", "D-NN-003"]

        Approve to continue. Deny to stop the pipeline here.
```

Replace it with:

```yaml
        === DUAL MODELING COMPLETE ===

        Both the prescriptive SST model and the diagnostic analysis have been
        produced and grounding-verified. The D-NN divergence candidates are listed
        in the diagnostic analysis above.

        Grounding verification: {{modeling_verification_pass2.audited_count}} elements audited,
        {{modeling_verification_pass2.quarantined_count}} quarantined.
        Quarantine register: quarantine-register.yaml
        Model grounding map: modeling-grounding.dot

        Review the D-NN candidates and decide which divergences to investigate
        in depth via constraint investigation.

        Approve with one of:
          - "all"  — investigate every D-NN candidate
          - "none" — skip constraint investigation, proceed straight to reconciliation
          - A JSON array of D-NN IDs, e.g. ["D-NN-001", "D-NN-003"]

        Approve to continue. Deny to stop the pipeline here.
```

**Step 1c: Update the Pause 3 gate prompt (Stage 4)**

Find this exact block:

```yaml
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
        === RECONCILIATION COMPLETE ===

        The final unified SST model has been produced and grounding-verified.
        Review:
          - The verified_dot graph for structural correctness
          - The resolution_log to confirm each D-NN was resolved as expected
          - The unresolved list for any outstanding divergences
          - The confidence_assessment narrative

        Grounding verification: {{reconciliation_verification.quarantined_count}} elements quarantined.
        Grounding map: {{reconciliation_dot_path}}
        Full quarantine register: quarantine-register.yaml

        Approve with "done" to accept the final model.
        Approve with "refine" to request a refinement pass (pipeline will loop).
        Deny to stop here without finalising.
```

**Step 2: Run tests to verify checks 8–9 pass**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_grounding.sh
```

Expected: `quarantine-register.yaml` check PASSES, `grounding.dot` check PASSES.
Final result: **12 passed, 0 failed — ALL TESTS PASSED**.

If any check still fails, re-read the current state of the recipe file and compare against each edited block above character by character.

**Step 3: Commit (submodule)**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor/amplifier-bundle-knowledge-designer
git add recipes/knowledge-pipeline.yaml
git commit -m "feat(grounding): update all three gate prompts with quarantine summaries and DOT paths"
```

---

### Task 10: Run the Full Test Suite

**Step 1: Run all tests together**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
for f in tests/test_*.sh; do
  echo "--- Running: $f ---"
  bash "$f"
  echo ""
done
```

Expected: Every test file exits with `ALL TESTS PASSED`. No test file should output `SOME TESTS FAILED`.

Pay special attention to `test_knowledge_pipeline_recipe.sh` — your edits must not break any of its existing 20 checks. If it fails, compare its checks against what you changed and find the conflict.

**Step 2: If anything fails — diagnose before fixing**

Run the failing test file in isolation to see the exact failing check:

```bash
bash tests/test_knowledge_pipeline_recipe.sh
```

Do not edit the test file. Fix the recipe only. The existing test is the specification.

No commit needed — this is a verification step only.

---

### Task 11: Final Commits

**Step 1: Update the submodule pointer in the parent repo**

When you commit inside the submodule, the parent repo records the old submodule commit hash until you update it. Do this now:

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
git add amplifier-bundle-knowledge-designer
git commit -m "chore: update knowledge-designer submodule to grounding Phase 2 changes"
```

**Step 2: Verify the full suite one final time**

```bash
cd /home/dicolomb/amplifier-knowledge-extractor
bash tests/test_knowledge_pipeline_grounding.sh
bash tests/test_knowledge_pipeline_recipe.sh
```

Both must exit 0. If either fails, do not proceed — fix it first.

**Step 3: Done**

The implementation is complete when:
- `tests/test_knowledge_pipeline_grounding.sh` reports 12/12 PASS
- `tests/test_knowledge_pipeline_recipe.sh` still reports all its original checks as PASS
- The submodule has 7 commits (Tasks 3–9), each scoped to exactly one change
- The parent repo has 2 commits (Task 1 for the test file, Task 11 for the submodule pointer)

---

## Traceability — Test Checks to Tasks

| Check | Description | Task that makes it pass |
|---|---|---|
| 1 | `evidence_pool` context variable | Task 3 |
| 2 | `quarantine_register` context variable | Task 3 |
| 3 | `grounding-verifier` agent reference (any) | Task 7 |
| 4 | `verify-discovery` step | Task 6 |
| 5 | `verify-modeling` step | Task 7 |
| 6 | `verify-reconciliation` step | Task 8 |
| 7 | `capture-evidence-pool` step | Task 4 |
| 8 | `quarantine-register.yaml` in gate prompts | Task 9 |
| 9 | `grounding.dot` reference | Task 9 (also present after Tasks 6–8) |
| 10 | `grounding:` block in stage prompts | Task 5 |
| 11 | `{{evidence_pool}}` in stage 2 prompts | Task 5 |
| 12 | ≥ 3 `grounding-verifier` references | Task 7 (3 present: verify-discovery + verify-modeling×2) |

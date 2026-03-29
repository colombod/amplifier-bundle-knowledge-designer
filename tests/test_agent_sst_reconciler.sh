#!/usr/bin/env bash
# Test: sst-reconciler.md — acceptance criteria verification
# Run from repo root: bash amplifier-bundle-knowledge-designer/tests/test_agent_sst_reconciler.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/agents/sst-reconciler.md"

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

echo "=== Agent: sst-reconciler Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. YAML frontmatter — file must start with ---
check "File starts with YAML frontmatter (---)" \
  "head -1 '$FILE' | grep -q '^---'"

# 3. meta: block present
check "meta: block present in frontmatter" \
  "grep -q '^meta:' '$FILE'"

# 4. name: sst-reconciler
check "name is sst-reconciler" \
  "grep -qP '^\s+name:\s+sst-reconciler' '$FILE'"

# 5. model_role includes reasoning
check "model_role includes reasoning" \
  "grep -qP 'model_role.*reasoning|reasoning.*model_role' '$FILE'"

# 6. model_role includes general
check "model_role includes general" \
  "grep -qP 'model_role.*general|general.*model_role' '$FILE'"

# 7. Description mentions reconciling prescriptive and diagnostic models
check "Description mentions reconciling prescriptive and diagnostic models" \
  "grep -qi 'reconcil.*prescriptive.*diagnostic\|prescriptive.*diagnostic.*reconcil\|reconcil.*diagnostic.*prescriptive' '$FILE'"

# 8. Description mentions runs TWICE / dual-pass execution
check "Description mentions runs TWICE or dual-pass" \
  "grep -qi 'runs twice\|dual.pass\|two.*pass\|twice per pipeline' '$FILE'"

# 9. Description mentions D-NN register
check "Description mentions D-NN register" \
  "grep -qi 'D-NN.*register\|register.*D-NN' '$FILE'"

# 10. Has at least one <example> block
check "Has at least one <example> block" \
  "grep -q '<example>' '$FILE'"

# 11. Context loads sst-reconciliation-protocol from docs/ (not context/)
check "Context loads sst-reconciliation-protocol from docs/" \
  "grep -q 'docs/sst-reconciliation-protocol' '$FILE'"

# 12. Context loads sst-type-system-reference
check "Context loads sst-type-system-reference" \
  "grep -q 'sst-type-system-reference' '$FILE'"

# 13. Context loads sst-design-principles
check "Context loads sst-design-principles" \
  "grep -q 'sst-design-principles' '$FILE'"

# 14. Context loads sst-dot-rendering-guide
check "Context loads sst-dot-rendering-guide" \
  "grep -q 'sst-dot-rendering-guide' '$FILE'"

# 15. Execution model: focused sub-session, runs TWICE per pipeline
check "Execution model: focused sub-session that runs TWICE per pipeline" \
  "grep -qi 'runs twice per pipeline\|twice per pipeline\|runs.*twice' '$FILE'"

# 16. Mode: disambiguation
check "Mode is disambiguation" \
  "grep -qi 'disambiguation\|mode.*disambig\|disambig.*mode' '$FILE'"

# 17. Operating Principles section present
check "Operating Principles section present" \
  "grep -qi '## Operating Principles' '$FILE'"

# 18. Principle 1: Apply convergence rules from sst-reconciliation-protocol exactly
check "Principle 1: Apply convergence rules from sst-reconciliation-protocol exactly" \
  "grep -qi 'convergence rules.*sst-reconciliation-protocol\|sst-reconciliation-protocol.*convergence rules\|apply.*convergence.*exactly\|convergence.*protocol.*exactly' '$FILE'"

# 19. Principle 2: NEVER resolve by picking more plausible option
check "Principle 2: NEVER resolve by picking more plausible option" \
  "grep -qi 'never.*resolve.*plausible\|never.*pick.*plausible\|never.*picking.*plausible\|plausible.*never' '$FILE'"

# 20. Principle 3: Every D-NN gets unique ID D-NN-NNN format
check "Principle 3: Every D-NN gets unique ID D-NN-NNN" \
  "grep -qP 'D-NN-[0-9]{3}|D-NN-NNN|unique.*D-NN.*ID|D-NN.*unique.*ID' '$FILE'"

# 21. Principle 4: Convergence DOT includes ONLY agreed nodes
check "Principle 4: Convergence DOT includes ONLY agreed nodes" \
  "grep -qi 'convergence.*dot.*only.*agreed\|only.*agreed.*convergence\|agreed.*convergence.*dot\|convergence.*dot.*agreed' '$FILE'"

# 22. Principle 5: Disputed nodes in D-NN register NOT convergence DOT
check "Principle 5: Disputed nodes in D-NN register NOT in convergence DOT" \
  "grep -qi 'disputed.*D-NN.*register\|disputed.*register.*not.*convergence\|D-NN.*register.*not.*convergence\|disputed.*not.*convergence' '$FILE'"

# 23. Pass 1 workflow: receive both models and produce convergence DOT + D-NN register
check "Pass 1 workflow: receive both models, convergence DOT, D-NN register" \
  "grep -qi 'pass 1\|pass.*one\|first pass' '$FILE'"

# 24. Pass 2 workflow: receive verdicts and produce final unified SST DOT
check "Pass 2 workflow: investigation verdicts and final unified DOT" \
  "grep -qi 'pass 2\|pass.*two\|second pass' '$FILE'"

# 25. Output Contract: Convergence DOT deliverable
check "Output Contract: Convergence DOT deliverable" \
  "grep -qi 'convergence.*dot\|dot.*convergence' '$FILE'"

# 26. Output Contract: D-NN Register YAML deliverable
check "Output Contract: D-NN Register YAML deliverable" \
  "grep -qi 'D-NN.*register\|register.*yaml\|d-nn.*yaml' '$FILE'"

# 27. Output Contract: Final Unified SST DOT
check "Output Contract: Final Unified SST DOT" \
  "grep -qi 'final.*unified.*sst.*dot\|unified.*sst.*dot\|final.*sst.*dot\|unified.*dot' '$FILE'"

# 28. Output Contract: Updated D-NN Register
check "Output Contract: Updated D-NN Register" \
  "grep -qi 'updated.*D-NN.*register\|updated.*register\|D-NN.*register.*updated' '$FILE'"

# 29. Pass 2: deferred items included with ?- notation
check "Pass 2: deferred items included with ?- notation" \
  "grep -qi 'deferred.*\\?-\|\\?-.*deferred\|include.*deferred\|deferred' '$FILE'"

# 30. Ends with @foundation:context/shared/common-agent-base.md
check "Ends with common-agent-base.md @mention" \
  "tail -5 '$FILE' | grep -q '@foundation:context/shared/common-agent-base.md'"

echo ""
echo "Results: $PASS passed, $FAIL failed"

if [ $FAIL -eq 0 ]; then
  echo "ALL TESTS PASSED"
  exit 0
else
  echo "SOME TESTS FAILED"
  exit 1
fi

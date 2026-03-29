#!/usr/bin/env bash
# Test: sst-constraint-investigator.md — acceptance criteria verification
# Run from repo root: bash amplifier-bundle-knowledge-designer/tests/test_agent_sst_constraint_investigator.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/agents/sst-constraint-investigator.md"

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

echo "=== Agent: sst-constraint-investigator Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. YAML frontmatter — file must start with ---
check "File starts with YAML frontmatter (---)" \
  "head -1 '$FILE' | grep -q '^---'"

# 3. meta: block present
check "meta: block present in frontmatter" \
  "grep -q '^meta:' '$FILE'"

# 4. name: sst-constraint-investigator
check "name is sst-constraint-investigator" \
  "grep -qP '^\s+name:\s+sst-constraint-investigator' '$FILE'"

# 5. model_role includes reasoning
check "model_role includes reasoning" \
  "grep -qP 'model_role.*reasoning|reasoning.*model_role' '$FILE'"

# 6. model_role includes research
check "model_role includes research" \
  "grep -qP 'model_role.*research|research.*model_role' '$FILE'"

# 7. Description mentions targeted D-NN investigation
check "Description mentions targeted D-NN investigation" \
  "grep -qi 'D-NN.*investigat\|investigat.*D-NN\|targeted.*D-NN\|D-NN.*targeted' '$FILE'"

# 8. Description mentions one divergence per invocation
check "Description mentions one divergence per invocation" \
  "grep -qi 'one.*divergence.*invocation\|one.*divergence.*per\|divergence.*per.*invocation\|exactly one.*divergence\|one.*invocation.*D-NN\|one.*D-NN.*invocation' '$FILE'"

# 9. Has at least one <example> block
check "Has at least one <example> block" \
  "grep -q '<example>' '$FILE'"

# 10. Context loads FULL docs/sst-type-system.md (not compact reference card)
check "Context loads FULL docs/sst-type-system.md (not context/sst-type-system-reference)" \
  "grep -q 'docs/sst-type-system\.md' '$FILE'"

# 11. Context loads docs/sst-edge-semantics.md (FULL doc)
check "Context loads docs/sst-edge-semantics.md" \
  "grep -q 'docs/sst-edge-semantics\.md' '$FILE'"

# 12. Context loads docs/sst-reconciliation-protocol.md (FULL doc)
check "Context loads docs/sst-reconciliation-protocol.md" \
  "grep -q 'docs/sst-reconciliation-protocol\.md' '$FILE'"

# 13. Context loads context/sst-design-principles.md
check "Context loads context/sst-design-principles.md" \
  "grep -q 'context/sst-design-principles\.md' '$FILE'"

# 14. Execution model: one-shot sub-session, one D-NN per invocation
check "Execution model: one-shot sub-session, one D-NN per invocation" \
  "grep -qi 'one.shot\|one invocation per D-NN\|one.*D-NN.*per.*session\|per.*session.*one.*D-NN\|one.*divergence.*per.*session' '$FILE'"

# 15. Mode: disambiguation
check "Mode is disambiguation" \
  "grep -qi 'disambiguation\|mode.*disambig\|disambig.*mode' '$FILE'"

# 16. Operating Principles section present
check "Operating Principles section present" \
  "grep -qi '## Operating Principles' '$FILE'"

# 17. Principle 1: Scope is exactly one D-NN
check "Principle 1: Scope is exactly one D-NN" \
  "grep -qi 'exactly one.*D-NN\|scope.*one.*D-NN\|one.*D-NN.*per.*invocation\|D-NN.*exactly one\|investigates exactly one' '$FILE'"

# 18. Principle 2: Evaluate both claims against full SST type system
check "Principle 2: Evaluate both claims against full SST type system" \
  "grep -qi 'both claims\|both.*prescriptive.*diagnostic\|evaluate.*both.*claim\|both.*claim.*type system\|prescriptive.*diagnostic.*both' '$FILE'"

# 19. Principle 3: Verdict must cite specific rule from sst-type-system.md
check "Principle 3: Verdict must cite specific rule from sst-type-system.md" \
  "grep -qi 'cite.*specific.*rule\|specific.*rule.*sst-type-system\|supporting_rule\|rule.*sst-type-system\|sst-type-system.*rule' '$FILE'"

# 20. Principle 4: Third option allowed (independent assessment, not compromise)
check "Principle 4: Third option allowed — independent assessment, not compromise" \
  "grep -qi 'third.*option\|third_option\|independent assessment\|not.*compromise\|compromise' '$FILE'"

# 21. Principle 5: Evidence hierarchy (execution > code tracing > documentation > analogy)
check "Principle 5: Evidence hierarchy with execution evidence at top" \
  "grep -qi 'evidence hierarchy\|execution.*evidence.*code.*trac\|execution evidence.*>.*code\|evidence.*hierarchy.*execution' '$FILE'"

# 22. Verdict YAML contains d_nn_id field
check "Verdict YAML contains d_nn_id field" \
  "grep -q 'd_nn_id' '$FILE'"

# 23. Verdict YAML contains supporting_rule field
check "Verdict YAML contains supporting_rule field" \
  "grep -q 'supporting_rule' '$FILE'"

# 24. Dissent note for contested verdicts
check "Dissent note for contested verdicts mentioned" \
  "grep -qi 'dissent.*note\|dissent\|strongest.*counter.argument\|counter.argument\|what would reverse' '$FILE'"

# 25. Ends with @foundation:context/shared/common-agent-base.md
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

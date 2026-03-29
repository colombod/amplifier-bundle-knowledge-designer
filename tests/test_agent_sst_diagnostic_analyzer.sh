#!/usr/bin/env bash
# Test: sst-diagnostic-analyzer.md — acceptance criteria verification
# Run from repo root: bash amplifier-bundle-knowledge-designer/tests/test_agent_sst_diagnostic_analyzer.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/agents/sst-diagnostic-analyzer.md"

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

echo "=== Agent: sst-diagnostic-analyzer Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. YAML frontmatter — file must start with ---
check "File starts with YAML frontmatter (---)" \
  "head -1 '$FILE' | grep -q '^---'"

# 3. meta: block present
check "meta: block present in frontmatter" \
  "grep -q '^meta:' '$FILE'"

# 4. name: sst-diagnostic-analyzer
check "name is sst-diagnostic-analyzer" \
  "grep -qP '^\s+name:\s+sst-diagnostic-analyzer' '$FILE'"

# 5. model_role includes reasoning
check "model_role includes reasoning" \
  "grep -qP 'model_role.*reasoning|reasoning.*model_role' '$FILE'"

# 6. model_role includes research
check "model_role includes research" \
  "grep -qP 'model_role.*research|research.*model_role' '$FILE'"

# 7. Description mentions diagnostic SST analysis
check "Description mentions diagnostic SST analysis" \
  "grep -qi 'diagnostic.*sst\|sst.*diagnostic\|diagnostic.*analysis' '$FILE'"

# 8. Description mentions misclassifications (surface/examine)
check "Description mentions misclassifications" \
  "grep -qi 'misclassif' '$FILE'"

# 9. Has at least one <example> block
check "Has at least one <example> block" \
  "grep -q '<example>' '$FILE'"

# 10. Context loads sst-type-system-reference
check "Context loads sst-type-system-reference" \
  "grep -q 'sst-type-system-reference' '$FILE'"

# 11. Context loads sst-dot-rendering-guide
check "Context loads sst-dot-rendering-guide" \
  "grep -q 'sst-dot-rendering-guide' '$FILE'"

# 12. Context loads sst-design-principles
check "Context loads sst-design-principles" \
  "grep -q 'sst-design-principles' '$FILE'"

# 13. Execution model: focused sub-session
check "Execution model specifies focused sub-session" \
  "grep -qi 'focused.*sub.session\|focused sub-session' '$FILE'"

# 14. Mode: sst-modeling mentioned
check "Mode sst-modeling specified" \
  "grep -qi 'sst-modeling\|sst_modeling' '$FILE'"

# 15. Operating Principles section present
check "Operating Principles section present" \
  "grep -qi '## Operating Principles' '$FILE'"

# 16. Principle 1: Start from existing structures if provided
check "Principle 1: Start from existing structures if provided" \
  "grep -qi 'start from existing\|existing structures' '$FILE'"

# 17. Principle 2: Apply SST lens to surface misclassifications
check "Principle 2: Apply SST lens to surface misclassifications" \
  "grep -qi 'sst lens\|apply.*lens\|surface.*misclassif' '$FILE'"

# 18. Principle 3: Flag constraint violations with specific rule
check "Principle 3: Flag every constraint violation with specific rule" \
  "grep -qi 'flag.*constraint\|constraint.*violation.*specific\|specific.*rule' '$FILE'"

# 19. Principle 4: Independence from prescriptive modeler (do NOT consult)
check "Principle 4: Independence from prescriptive modeler" \
  "grep -qi 'prescriptive modeler\|independent.*prescriptive\|prescriptive.*independent' '$FILE'"

# 20. Principle 4: do NOT consult instruction
check "Principle 4: do NOT consult instruction" \
  "grep -qi 'do not consult\|do NOT consult\|not.*consult' '$FILE'"

# 21. Principle 5: Propose corrections but do not apply
check "Principle 5: Propose corrections, do not apply" \
  "grep -qi 'propose.*correct\|correct.*propose\|do not apply\|not apply' '$FILE'"

# 22. Principle 5: corrections are for reconciler
check "Principle 5: Corrections are for reconciler" \
  "grep -qi 'reconciler' '$FILE'"

# 23. Output Contract section present
check "Output Contract section present" \
  "grep -qi '## Output Contract' '$FILE'"

# 24. Output Contract: Diagnostic SST DOT diagram
check "Output Contract: Diagnostic SST DOT diagram" \
  "grep -qi 'diagnostic.*dot\|dot.*diagram.*diagnos\|diagnostic.*diagram' '$FILE'"

# 25. Output Contract: Findings Report
check "Output Contract: Findings Report" \
  "grep -qi 'findings report' '$FILE'"

# 26. Output Contract: Constraint Violations List
check "Output Contract: Constraint Violations List" \
  "grep -qi 'constraint violations list\|violations list\|constraint violations' '$FILE'"

# 27. Output Contract: D-NN Candidates
check "Output Contract: D-NN Candidates" \
  "grep -qi 'D-NN\|d-nn' '$FILE'"

# 28. Ends with @foundation:context/shared/common-agent-base.md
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

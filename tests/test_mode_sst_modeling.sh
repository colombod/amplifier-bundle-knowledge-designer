#!/usr/bin/env bash
# Test: mode-sst-modeling.md — acceptance criteria verification
# Run from repo root: bash amplifier-bundle-knowledge-designer/tests/test_mode_sst_modeling.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/context/mode-sst-modeling.md"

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

echo "=== Mode SST Modeling Context Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. No YAML frontmatter — file must start with a # heading, not ---
check "No YAML frontmatter (file starts with #)" \
  "head -1 '$FILE' | grep -q '^#'"

# 3. Mode name / phase referenced
check "Mode name 'sst-modeling' present" \
  "grep -qi 'sst.modeling' '$FILE'"

check "Strict Classification phase referenced" \
  "grep -qi 'strict.*classif\|classif.*strict' '$FILE'"

# 4. Hard error enforcement — constraint violations block final artifact production
check "Constraint violations are hard errors" \
  "grep -qi 'hard error\|hard.error' '$FILE'"

check "Hard errors block final artifact production" \
  "grep -qi 'block.*final\|block.*artifact\|final.*block\|artifact.*block' '$FILE'"

# 5. Node type requirements
check "Every node requires explicit type (Event/Thing/Concept)" \
  "grep -qi 'event.*thing.*concept\|thing.*event.*concept\|every node.*type\|node.*explicit.*type' '$FILE'"

# 6. Edge semantic string requirement
check "Every edge must carry a semantic string" \
  "grep -qi 'edge.*semantic.*string\|semantic string.*edge\|every edge.*semantic' '$FILE'"

# 7. ?- uncertainty handling — unresolved is valid, unaddressed is not
check "?- prefix is valid (not a violation)" \
  "grep -qi '?-.*valid\|valid.*?-\|?-.*not.*violation\|?-.*not a violation' '$FILE'"

check "Unresolved is valid, unaddressed is not" \
  "grep -qi 'unresolved.*valid.*unaddressed\|unaddressed.*not\|unresolved is valid' '$FILE'"

# 8. Hard error examples table with specific violation patterns
check "Hard error examples table present (C2 violation)" \
  "grep -q 'C2' '$FILE'"

check "Thing→LEADS_TO→Thing violation referenced" \
  "grep -qi 'LEADS_TO' '$FILE'"

check "Edge without semantic label is a hard error" \
  "grep -qi 'edge.*without.*semantic\|without.*semantic.*label\|no.*semantic.*label\|missing.*semantic' '$FILE'"

# 9. Final artifact definition
check "Final artifact definition present (DOT without draft marker)" \
  "grep -qi 'without.*draft\|no.*draft.*marker\|draft.*marker\|final.*artifact' '$FILE'"

check "Provenance recorded in final artifact" \
  "grep -qi 'provenance.*recorded\|provenance.*final\|final.*provenance' '$FILE'"

echo ""
echo "Results: $PASS passed, $FAIL failed"

if [ $FAIL -eq 0 ]; then
  echo "ALL TESTS PASSED"
  exit 0
else
  echo "SOME TESTS FAILED"
  exit 1
fi

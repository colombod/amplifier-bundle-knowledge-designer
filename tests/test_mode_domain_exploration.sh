#!/usr/bin/env bash
# Test: mode-domain-exploration.md — acceptance criteria verification
# Run from repo root: bash amplifier-bundle-knowledge-designer/tests/test_mode_domain_exploration.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/context/mode-domain-exploration.md"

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

echo "=== Mode Domain Exploration Context Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. No YAML frontmatter — file must start with a # heading, not ---
check "No YAML frontmatter (file does not start with ---)" \
  "! head -1 '$FILE' | grep -q '^---'"

# 3. Mode name present
check "Mode name 'domain-exploration' present" \
  "grep -qi 'domain.exploration' '$FILE'"

# 4. Discovery phase referenced
check "Discovery phase referenced" \
  "grep -qi 'discovery' '$FILE'"

# 5. Constraint violations are warnings, not blocking
check "Constraint violations are warnings (not blocking)" \
  "grep -qi 'warning' '$FILE'"

check "Warnings are flagged but not blocking" \
  "grep -qi 'not blocking\|non.blocking\|flagged.*not block\|warnings.*not block' '$FILE'"

# 6. Research tools fully active
check "Research tools active" \
  "grep -qi 'research.*tool\|tool.*research\|research.*active\|fully active' '$FILE'"

# 7. Perplexity mentioned
check "Perplexity mentioned as research tool" \
  "grep -qi 'perplexity' '$FILE'"

# 8. Outputs explicitly marked as draft
check "Outputs marked as draft" \
  "grep -qi 'draft' '$FILE'"

# 9. Sketch/rough DOT diagrams allowed
check "Sketch or rough DOT diagrams mentioned" \
  "grep -qi 'sketch\|rough.*dot\|dot.*rough\|rough.*diagram\|sketch.*dot' '$FILE'"

# 10. ?- notation supported
check "?- notation referenced" \
  "grep -q '?-' '$FILE'"

# 11. Agents CAN accumulate observations
check "Accumulate observations allowed" \
  "grep -qi 'observat' '$FILE'"

# 12. Agents CANNOT produce verified/final artifacts
check "Cannot produce verified artifacts" \
  "grep -qi 'cannot.*verif\|cannot.*final\|not.*produce.*verif\|not.*produce.*final' '$FILE'"

# 13. Mode transition to sst-modeling
check "Transition to sst-modeling referenced" \
  "grep -qi 'sst.modeling' '$FILE'"

# 14. Exit condition mentioned
check "Exit condition specified" \
  "grep -qi 'exit.*condition\|transition.*when\|when.*observations.*complete\|observations.*complete' '$FILE'"

echo ""
echo "Results: $PASS passed, $FAIL failed"

if [ $FAIL -eq 0 ]; then
  echo "ALL TESTS PASSED"
  exit 0
else
  echo "SOME TESTS FAILED"
  exit 1
fi

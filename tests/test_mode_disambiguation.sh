#!/usr/bin/env bash
# Test: mode-disambiguation.md — acceptance criteria verification
# Run from repo root: bash amplifier-bundle-knowledge-designer/tests/test_mode_disambiguation.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().\

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/context/mode-disambiguation.md"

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

echo "=== Mode Disambiguation Context Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. No YAML frontmatter — file must start with a # heading, not ---
check "No YAML frontmatter (file starts with #)" \
  "head -1 '$FILE' | grep -q '^#'"

# 3. Mode name and phase
check "Mode name 'disambiguation' present" \
  "grep -qi 'disambiguation' '$FILE'"

check "Conflict Resolution phase referenced" \
  "grep -qi 'conflict.*resolution\|conflict.resolution' '$FILE'"

# 4. Activation condition — D-NN divergences
check "Activated when D-NN divergences exist in register" \
  "grep -qi 'D-NN.*diverge\|diverge.*D-NN\|divergence.*register\|register.*diverge' '$FILE'"

# 5. Both-claims rule — full evidence citations required
check "Both claims must be presented" \
  "grep -qi 'both.*claim\|claim.*both' '$FILE'"

check "Full evidence citations required (no paraphrasing or omitting)" \
  "grep -qi 'paraphras\|omit\|full.*evidence\|evidence.*citation' '$FILE'"

# 6. No-picking-sides rule — justification required
check "Picking sides without justification is forbidden" \
  "grep -qi 'picking.*side\|side.*forbidden\|no.*side\|forbidden.*side\|pick.*side' '$FILE'"

check "Citation to specific constraint rule required for side selection" \
  "grep -qi 'specific.*constraint\|constraint.*rule.*cit\|cit.*constraint.*rule\|constraint.*citation' '$FILE'"

# 7. Closure via sst-constraint-investigator
check "Closure requires explicit verdict from sst-constraint-investigator" \
  "grep -qi 'sst.constraint.investigator' '$FILE'"

check "Specific SST rule citation required for closure" \
  "grep -qi 'SST.*rule.*cit\|cit.*SST.*rule\|specific.*SST.*rule\|SST.*rule.*closure\|closure.*SST' '$FILE'"

# 8. D-NN status transitions
check "D-NN status transition: open to investigating" \
  "grep -qi 'open.*investigating\|open.*→.*investigating\|open -> investigating' '$FILE'"

check "D-NN status transition: resolved or deferred" \
  "grep -qi 'resolved\|deferred' '$FILE'"

# 9. Never silently dropped rule
check "D-NNs must never be silently dropped" \
  "grep -qi 'silently.*drop\|never.*drop\|drop.*silent\|silent.*drop' '$FILE'"

# 10. Deferred definition
check "Deferred means explicitly chose not to investigate" \
  "grep -qi 'deferred.*explicit\|explicit.*defer\|chose.*not.*investig\|not.*investig.*defer' '$FILE'"

check "Deferred D-NN stays visible in register" \
  "grep -qi 'deferred.*visible\|stays.*visible\|remain.*visible\|visible.*register' '$FILE'"

# 11. Dropping is illegal — constraint violation
check "Dropping a D-NN is illegal" \
  "grep -qi 'dropping.*illegal\|illegal.*drop\|drop.*illegal' '$FILE'"

check "Dropping treated as constraint violation (invisibility)" \
  "grep -qi 'invisib\|constraint.*violation.*drop\|drop.*constraint.*violation' '$FILE'"

echo ""
echo "Results: $PASS passed, $FAIL failed"

if [ $FAIL -eq 0 ]; then
  echo "ALL TESTS PASSED"
  exit 0
else
  echo "SOME TESTS FAILED"
  exit 1
fi

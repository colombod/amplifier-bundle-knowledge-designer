#!/usr/bin/env bash
# Test: mode-validation.md — acceptance criteria verification
# Run from repo root: bash amplifier-bundle-knowledge-designer/tests/test_mode_validation.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/context/mode-validation.md"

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

echo "=== Mode Validation Context Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. No YAML frontmatter — file must start with a # heading, not ---
check "No YAML frontmatter (file starts with #)" \
  "head -1 '$FILE' | grep -q '^#'"

# 3. Mode name and Audit phase referenced
check "Mode name 'validation' present" \
  "grep -qi 'validation' '$FILE'"

check "Audit phase referenced" \
  "grep -qi 'audit' '$FILE'"

# 4. Read-only access — agents inspect, never modify
check "Read-only access stated (agents inspect, never modify)" \
  "grep -qi 'read.only\\|inspect.*never.*modif\\|never.*modif.*inspect\\|read only' '$FILE'"

# 5. Inspection checklist — constraint violations (γ(3,4) matrix)
check "Constraint violations in inspection checklist" \
  "grep -qi 'constraint.*violation' '$FILE'"

check "γ(3,4) matrix referenced" \
  "grep -q 'γ(3,4)\\|gamma.*3.*4\\|3,4.*matrix\\|constraint.*matrix' '$FILE'"

# 6. Missing provenance in inspection checklist
check "Missing provenance in inspection checklist" \
  "grep -qi 'missing.*provenance\\|provenance.*missing' '$FILE'"

# 7. Untyped nodes in inspection checklist
check "Untyped nodes in inspection checklist" \
  "grep -qi 'untyped.*node\\|node.*untyped' '$FILE'"

# 8. Edges without semantic strings in inspection checklist
check "Edges without semantic strings in inspection checklist" \
  "grep -qi 'edge.*without.*semantic\\|without.*semantic.*string\\|semantic string.*edge\\|edges.*no.*semantic' '$FILE'"

# 9. Orphaned D-NNs in inspection checklist
check "Orphaned D-NNs in inspection checklist" \
  "grep -qi 'orphan.*D-NN\\|D-NN.*orphan\\|orphaned.*D-NN' '$FILE'"

# 10. Findings report format — element, type, rule violated, proposed correction
check "Findings report format: element field" \
  "grep -qi 'element' '$FILE'"

check "Findings report format: rule violated field" \
  "grep -qi 'rule.*violated\\|violated.*rule' '$FILE'"

check "Findings report format: proposed correction NOT applied" \
  "grep -qi 'proposed.*correction\\|correction.*not.*applied\\|not.*applied' '$FILE'"

# 11. Zero findings = verified (highest quality marker)
check "Zero findings equals verified state" \
  "grep -qi 'zero.*finding\\|finding.*zero\\|zero findings' '$FILE'"

check "Highest quality marker for verified state" \
  "grep -qi 'highest.*quality\\|quality.*marker\\|verified.*highest' '$FILE'"

# 12. Exit conditions table
check "Exit condition: zero findings — model verified / pipeline complete" \
  "grep -qi 'pipeline.*complete\\|complete.*pipeline\\|model.*verified\\|verified.*pipeline' '$FILE'"

check "Exit condition: fixable findings — return to sst-modeling" \
  "grep -qi 'return.*sst.modeling\\|sst.modeling.*return\\|back.*sst.modeling' '$FILE'"

check "Exit condition: D-NN findings — return to disambiguation" \
  "grep -qi 'return.*disambiguation\\|disambiguation.*return\\|back.*disambiguation' '$FILE'"

echo ""
echo "Results: $PASS passed, $FAIL failed"

if [ $FAIL -eq 0 ]; then
  echo "ALL TESTS PASSED"
  exit 0
else
  echo "SOME TESTS FAILED"
  exit 1
fi

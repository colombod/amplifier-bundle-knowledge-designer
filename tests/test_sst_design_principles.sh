#!/usr/bin/env bash
# Test: SST Design Principles context file acceptance criteria
# This test should FAIL before the document is created.
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().\

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/context/sst-design-principles.md"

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

echo "=== SST Design Principles Context Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. Top-level heading
check "Has '# SST Design Principles' heading" "grep -q '^# SST Design Principles' '$FILE'"

# 3. Intro: loaded by every SST agent and non-negotiable
check "Intro mentions 'every SST agent'" "grep -qi 'every sst agent' '$FILE'"
check "Intro mentions 'non-negotiable'" "grep -qi 'non-negotiable' '$FILE'"

# 4. Top Rule: Clarity and Disambiguation Before Completeness
check "Top Rule 'Clarity and Disambiguation Before Completeness' present" \
  "grep -q 'Clarity and Disambiguation Before Completeness' '$FILE'"
check "Top Rule: incomplete model with correct types > complete model with guessed types" \
  "grep -qi 'incomplete.*correct.*complete.*guessed\|correct.*incomplete.*guessed.*complete' '$FILE'"

# 5. Six Rules section exists
check "Has 'The Six Rules' section" "grep -q 'The Six Rules' '$FILE'"

# 6. Rule 1 — Untyped is better than wrongly typed
check "Rule 1 about untyped vs wrongly typed" \
  "grep -qi 'untyped.*wrongly typed\|wrongly typed.*untyped' '$FILE'"
check "Rule 1 references ?- prefix" "grep -q '?-' '$FILE'"
check "Rule 1 has example ?-Purchase" "grep -q '?-Purchase' '$FILE'"

# 7. Rule 2 — Open D-NN is better than silently resolved contradiction
check "Rule 2 about open D-NN vs silent resolution" \
  "grep -qi 'open d-nn.*silently\|silently.*d-nn' '$FILE'"
check "Rule 2 mentions preserving both perspectives" \
  "grep -qi 'both perspectives\|both.*perspective' '$FILE'"

# 8. Rule 3 — Provenance is mandatory
check "Rule 3 about provenance being mandatory" \
  "grep -qi 'provenance.*mandatory\|mandatory.*provenance' '$FILE'"
check "Rule 3 mentions traceable origin" \
  "grep -qi 'traceable.*origin\|origin.*traceable' '$FILE'"

# 9. Rule 4 — Every edge must have semantic string
check "Rule 4 about edge semantic string" \
  "grep -qi 'semantic string\|semantic.*string' '$FILE'"
check "Rule 4 references @knowledge-designer:docs/sst-edge-semantics.md" \
  "grep -q '@knowledge-designer:docs/sst-edge-semantics.md' '$FILE'"

# 10. Rule 5 — No orphaned edges
check "Rule 5 about no orphaned edges" \
  "grep -qi 'orphaned edges\|orphan.*edge' '$FILE'"
check "Rule 5 mentions valid source and target" \
  "grep -qi 'valid source.*target\|source.*target.*valid' '$FILE'"

# 11. Rule 6 — Escalate don't guess
check "Rule 6 about escalate not guess" \
  "grep -qi 'escalate.*guess\|escalate don.*t guess\|when in doubt.*escalate' '$FILE'"
check "Rule 6 mentions sst-knowledge-expert" "grep -q 'sst-knowledge-expert' '$FILE'"
check "Rule 6 mentions ?- marking" "grep -qi 'mark.*\?-\|\?-.*mark' '$FILE'"
check "Rule 6 mentions D-NN" "grep -q 'D-NN' '$FILE'"

# 12. Uncertainty Notation section
check "Has 'Uncertainty Notation' section" "grep -q 'Uncertainty Notation' '$FILE'"
check "?- prefix explained for uncertain node type" \
  "grep -qi '\?-.*uncertain\|uncertain.*\?-\|uncertain.*node.*type' '$FILE'"
check "Uncertainty Notation has ?-Purchase example" "grep -q '?-Purchase' '$FILE'"
check "DOT style=dashed mentioned for ?- nodes" "grep -q 'style=dashed' '$FILE'"
check "[?] marker explained for uncertain edge classification" \
  "grep -q '\[?\]' '$FILE'"
check "LEADS_TO[?] example present" "grep -q 'LEADS_TO\[?\]' '$FILE'"

# 13. Deferral vs. Dropping section
check "Has 'Deferral' section" "grep -qi 'deferral\|deferred' '$FILE'"
check "Has 'Dropping' section" "grep -qi 'dropping\|dropped' '$FILE'"
check "Deferring = explicitly choosing not to investigate now" \
  "grep -qi 'explicitly.*not.*investigate\|explicitly choosing.*not.*investigate' '$FILE'"
check "Deferred D-NN has status: deferred" "grep -q 'status: deferred\|status.*deferred' '$FILE'"
check "Dropping is NEVER acceptable" \
  "grep -qi 'never acceptable\|dropping.*never\|never.*acceptable' '$FILE'"
check "Violates Rule 2 mentioned for dropping" "grep -qi 'violates rule 2\|violates.*rule.*2' '$FILE'"
check "Visibility is the key distinction" "grep -qi 'visibility' '$FILE'"
check "Deferred D-NNs are visible in output" \
  "grep -qi 'deferred.*visible\|visible.*deferred' '$FILE'"

echo ""
echo "Results: $PASS passed, $FAIL failed"
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi

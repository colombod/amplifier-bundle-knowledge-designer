#!/usr/bin/env bash
# Test: sst-prescriptive-modeler.md — acceptance criteria verification
# Run from repo root: bash amplifier-bundle-knowledge-designer/tests/test_agent_sst_prescriptive_modeler.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/agents/sst-prescriptive-modeler.md"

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

echo "=== Agent: sst-prescriptive-modeler Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. YAML frontmatter — file must start with ---
check "File starts with YAML frontmatter (---)" \
  "head -1 '$FILE' | grep -q '^---'"

# 3. meta: block present
check "meta: block present in frontmatter" \
  "grep -q '^meta:' '$FILE'"

# 4. name: sst-prescriptive-modeler
check "name is sst-prescriptive-modeler" \
  "grep -qP '^\s+name:\s+sst-prescriptive-modeler' '$FILE'"

# 5. model_role includes reasoning
check "model_role includes reasoning" \
  "grep -qP 'model_role.*reasoning|reasoning.*model_role' '$FILE'"

# 6. model_role includes general
check "model_role includes general" \
  "grep -qP 'model_role.*general|general.*model_role' '$FILE'"

# 7. Description mentions prescriptive SST classification
check "Description mentions prescriptive SST classification" \
  "grep -qi 'prescriptive.*sst\|sst.*prescriptive\|prescriptive.*classification' '$FILE'"

# 8. Description mentions γ(3,4) type system
check "Description mentions γ(3,4) type system" \
  "grep -q 'γ(3,4)\|\\\\u03b3(3,4)\|gamma(3,4)' '$FILE'"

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

# 16. Principle 1: Classify EVERY entity (use ?- if uncertain)
check "Principle 1: Classify EVERY entity with ?- for uncertain" \
  "grep -qi 'classify.*every\|every.*entity\|every.*classif' '$FILE'"

# 17. Principle 1: ?- notation for uncertainty
check "Principle 1: ?- notation referenced" \
  "grep -q '?-' '$FILE'"

# 18. Principle 2: Assign semantic strings from sst-edge-semantics vocabulary
check "Principle 2: Assign semantic strings from sst-edge-semantics vocabulary" \
  "grep -qi 'sst-edge-semantics\|edge.semantics.*vocabul\|vocabul.*edge.semantics' '$FILE'"

# 19. Principle 3: Validate against constraint matrix before output
check "Principle 3: Validate against constraint matrix before output" \
  "grep -qi 'constraint matrix\|validate.*constraint\|constraint.*before output' '$FILE'"

# 20. Principle 4: Independence from diagnostic analyzer (do NOT peek)
check "Principle 4: Independence from diagnostic analyzer" \
  "grep -qi 'diagnostic analyzer\|independent.*diagnostic\|diagnostic.*independent' '$FILE'"

# 21. Principle 4: do NOT peek
check "Principle 4: do NOT peek instruction" \
  "grep -qi 'do not peek\|do NOT peek\|not.*peek' '$FILE'"

# 22. Principle 5: Produce modeling notes for non-obvious classifications
check "Principle 5: Produce modeling notes for non-obvious classifications" \
  "grep -qi 'modeling notes.*non.obvious\|non.obvious.*modeling notes\|modeling notes.*classif' '$FILE'"

# 23. Output Contract section present
check "Output Contract section present" \
  "grep -qi '## Output Contract' '$FILE'"

# 24. Output Contract: Abstract SST Graph (YAML) with nodes/edges
check "Output Contract: Abstract SST Graph YAML with nodes/edges" \
  "grep -qi 'abstract sst graph\|sst graph.*yaml\|yaml.*nodes.*edges\|nodes.*edges.*yaml' '$FILE'"

# 25. Output Contract: SST DOT Diagram following sst-dot-rendering-guide
check "Output Contract: SST DOT Diagram following sst-dot-rendering-guide" \
  "grep -qi 'dot diagram\|sst dot\|dot.*rendering.guide' '$FILE'"

# 26. Output Contract: Modeling Notes
check "Output Contract: Modeling Notes deliverable" \
  "grep -qi 'modeling notes' '$FILE'"

# 27. Output Contract: Uncertainty Register (?- nodes and [?] edges)
check "Output Contract: Uncertainty Register with ?- nodes" \
  "grep -qi 'uncertainty register\|register.*\?-\|\?-.*register' '$FILE'"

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

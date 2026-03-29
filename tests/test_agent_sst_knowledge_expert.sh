#!/usr/bin/env bash
# Test: sst-knowledge-expert.md — acceptance criteria verification
# Run from repo root: bash amplifier-bundle-knowledge-designer/tests/test_agent_sst_knowledge_expert.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/agents/sst-knowledge-expert.md"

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

echo "=== Agent: sst-knowledge-expert Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. YAML frontmatter — file must start with ---
check "File starts with YAML frontmatter (---)" \
  "head -1 '$FILE' | grep -q '^---'"

# 3. meta: block present
check "meta: block present in frontmatter" \
  "grep -q '^meta:' '$FILE'"

# 4. name: sst-knowledge-expert
check "name is sst-knowledge-expert" \
  "grep -qP '^\s+name:\s+sst-knowledge-expert' '$FILE'"

# 5. model_role includes reasoning
check "model_role includes reasoning" \
  "grep -qP 'model_role.*reasoning|reasoning.*model_role' '$FILE'"

# 6. model_role includes research
check "model_role includes research" \
  "grep -qP 'model_role.*research|research.*model_role' '$FILE'"

# 7. Description identifies as THE authoritative SST formalism expert
check "Description identifies as THE authoritative SST formalism expert" \
  "grep -qi 'authoritative SST formalism expert\|THE authoritative.*SST' '$FILE'"

# 8. Description mentions γ(3,4) specification or gamma(3,4)
check "Description mentions gamma(3,4) specification" \
  "grep -qi 'γ(3,4)\|gamma.*3.*4\|γ.*3.*4\|complete.*specification\|3,4.*specification' '$FILE'"

# 9. Description explicitly identifies as context sink
check "Description identifies as CRITICAL context sink" \
  "grep -qi 'context sink\|CRITICAL.*context sink\|context.*sink' '$FILE'"

# 10. Description mentions heavy docs load here and only here
check "Description mentions heavy docs load here (and only here)" \
  "grep -qi 'heavy docs load\|heavy.*doc.*load\|docs.*load.*here\|load.*here.*only' '$FILE'"

# 11. Description mentions keeping root sessions lean
check "Description mentions keeping root sessions lean" \
  "grep -qi 'root sessions lean\|keep.*root.*lean\|lean.*root.*session\|root session.*lean' '$FILE'"

# 12. Has at least 4 <example> blocks (type question, ontology comparison, edge vocabulary, model review)
check "Has at least 4 <example> blocks" \
  "[ \$(grep -c '<example>' '$FILE') -ge 4 ]"

# 13. Context loads context/sst-design-principles.md
check "Context loads context/sst-design-principles.md" \
  "grep -q 'context/sst-design-principles\.md' '$FILE'"

# 14. Context loads docs/sst-type-system.md (FULL doc, not reference card)
check "Context loads docs/sst-type-system.md (FULL doc)" \
  "grep -q 'docs/sst-type-system\.md' '$FILE'"

# 15. Context loads docs/sst-edge-semantics.md
check "Context loads docs/sst-edge-semantics.md" \
  "grep -q 'docs/sst-edge-semantics\.md' '$FILE'"

# 16. Context loads docs/sst-dot-renderer.md
check "Context loads docs/sst-dot-renderer.md" \
  "grep -q 'docs/sst-dot-renderer\.md' '$FILE'"

# 17. Context loads docs/sst-research-protocol.md
check "Context loads docs/sst-research-protocol.md" \
  "grep -q 'docs/sst-research-protocol\.md' '$FILE'"

# 18. Context loads docs/sst-reconciliation-protocol.md
check "Context loads docs/sst-reconciliation-protocol.md" \
  "grep -q 'docs/sst-reconciliation-protocol\.md' '$FILE'"

# 19. Execution model: focused expert sub-session
check "Execution model: focused expert sub-session" \
  "grep -qi 'focused expert.*sub.session\|expert.*sub-session\|sub-session.*expert\|focused.*expert' '$FILE'"

# 20. Operating Principles section present
check "Operating Principles section present" \
  "grep -qi '## Operating Principles' '$FILE'"

# 21. Principle: authoritative oracle — cite specific rules not general principles
check "Principle: authoritative oracle, cite specific rules not general principles" \
  "grep -qi 'authoritative oracle\|cite.*specific.*rules\|specific.*rules.*not.*general\|cite.*rules.*not.*general' '$FILE'"

# 22. Principle: use full documentation not compact reference cards
check "Principle: use full documentation not compact reference cards" \
  "grep -qi 'full documentation.*not.*compact\|not.*compact.*reference.*card\|compact reference card\|full doc.*not.*card\|reference card' '$FILE'"

# 23. Principle: apply constraint matrix as checklist when reviewing
check "Principle: apply constraint matrix as checklist when reviewing" \
  "grep -qi 'constraint matrix.*checklist\|apply.*constraint.*matrix\|constraint.*matrix.*checklist\|checklist.*constraint' '$FILE'"

# 24. Principle: recommend ontology choice only when asked
check "Principle: recommend ontology choice only when asked" \
  "grep -qi 'ontology.*only.*when.*asked\|recommend.*ontology.*only\|ontology choice.*only\|only.*when.*asked.*ontology' '$FILE'"

# 25. Principle: clarity over completeness
check "Principle: clarity over completeness" \
  "grep -qi 'clarity.*completeness\|clarity over completeness\|shorter.*precise.*answer\|precise answer.*vague' '$FILE'"

# 26. Output Contract — direct answer, rule citations requirement
check "Output Contract present with rule citations requirement" \
  "grep -qi 'Output Contract\|output contract\|rule citations\|specific rule citations\|cite.*rule' '$FILE'"

# 27. Ends with @foundation:context/shared/common-agent-base.md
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

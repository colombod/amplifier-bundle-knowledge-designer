#!/usr/bin/env bash
# Test: domain-researcher.md — acceptance criteria verification
# Run from repo root: bash amplifier-bundle-knowledge-designer/tests/test_agent_domain_researcher.sh
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/agents/domain-researcher.md"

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

echo "=== Agent: domain-researcher Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. YAML frontmatter — file must start with ---
check "File starts with YAML frontmatter (---)" \
  "head -1 '$FILE' | grep -q '^---'"

# 3. meta: block present
check "meta: block present in frontmatter" \
  "grep -q '^meta:' '$FILE'"

# 4. name: domain-researcher
check "name is domain-researcher" \
  "grep -qP '^\s+name:\s+domain-researcher' '$FILE'"

# 5. model_role includes research
check "model_role includes research" \
  "grep -qP 'model_role.*research|research.*model_role' '$FILE'"

# 6. model_role includes general
check "model_role includes general" \
  "grep -qP 'model_role.*general|general.*model_role' '$FILE'"

# 7. Description mentions Perplexity
check "Description mentions Perplexity" \
  "grep -qi 'perplexity' '$FILE'"

# 8. Description mentions local sources / kg-exploration
check "Description mentions local sources or kg-exploration" \
  "grep -qi 'kg.exploration\|local sources\|local source' '$FILE'"

# 9. Description mentions structured observations
check "Description mentions structured observations" \
  "grep -qi 'structured observations\|structured observation' '$FILE'"

# 10. Has at least one <example> block
check "Has at least one <example> block" \
  "grep -q '<example>' '$FILE'"

# 11. @mention context: sst-design-principles.md
check "@mention loads sst-design-principles.md" \
  "grep -q '@knowledge-designer:context/sst-design-principles.md' '$FILE'"

# 12. @mention context: sst-research-protocol.md
check "@mention loads sst-research-protocol.md" \
  "grep -q '@knowledge-designer:docs/sst-research-protocol.md' '$FILE'"

# 13. Execution model: one-shot sub-session
check "Execution model specifies one-shot sub-session" \
  "grep -qi 'one.shot.*sub.session\|one-shot sub-session' '$FILE'"

# 14. Operating Principles section (5 principles)
check "Operating Principles section present" \
  "grep -qi '## Operating Principles' '$FILE'"

# 15. Principle: Follow sst-research-protocol exactly
check "Principle 1: Follow sst-research-protocol exactly" \
  "grep -qi 'sst.research.protocol\|research.protocol.*exactly\|follow.*protocol' '$FILE'"

# 16. Principle: Use Perplexity for domains not covered by local sources
check "Principle 2: Perplexity for domains not covered by local sources" \
  "grep -qi 'perplexity.*not covered\|perplexity.*local source\|not covered.*local source' '$FILE'"

# 17. Principle: Include type hints but never make hard type assertions
check "Principle 3: Type hints without hard type assertions" \
  "grep -qi 'type hint\|hard type assert\|never.*hard.*assert\|type hints.*never' '$FILE'"

# 18. Principle: Flag ambiguous concepts in ambiguity_notes
check "Principle 4: Flag ambiguous concepts in ambiguity_notes" \
  "grep -qi 'ambiguity_notes\|ambiguous.*ambiguity.notes' '$FILE'"

# 19. Principle: Cite every observation with source (provenance)
check "Principle 5: Cite every observation with source / provenance" \
  "grep -qi 'provenance\|cite.*observation\|observation.*source' '$FILE'"

# 20. Workflow section present
check "Workflow section present" \
  "grep -qi '## Workflow' '$FILE'"

# 21. Workflow: receive domain
check "Workflow step: receive domain" \
  "grep -qi 'receive.*domain\|domain.*receive' '$FILE'"

# 22. Workflow: check local sources
check "Workflow step: check local sources" \
  "grep -qi 'check.*local.*source\|local.*source.*check\|local source' '$FILE'"

# 23. Workflow: Perplexity research step
check "Workflow step: Perplexity research" \
  "grep -qi 'perplexity.*research\|research.*perplexity' '$FILE'"

# 24. Workflow: structure into 4 categories
check "Workflow step: structure into 4 categories" \
  "grep -qi '4 categor\|four categor\|4.categor' '$FILE'"

# 25. Workflow: record ambiguity notes
check "Workflow step: record ambiguity notes" \
  "grep -qi 'record.*ambiguity\|ambiguity.*note\|record.*ambigu' '$FILE'"

# 26. Workflow: return YAML
check "Workflow step: return YAML" \
  "grep -qi 'return.*yaml\|yaml.*return\|return.*YAML' '$FILE'"

# 27. Output Contract section
check "Output Contract section present" \
  "grep -qi '## Output Contract' '$FILE'"

# 28. Output Contract: candidate entities
check "Output Contract: candidate entities category" \
  "grep -qi 'candidate entities\|candidate_entities' '$FILE'"

# 29. Output Contract: candidate relationships
check "Output Contract: candidate relationships category" \
  "grep -qi 'candidate relationships\|candidate_relationships' '$FILE'"

# 30. Output Contract: temporal markers
check "Output Contract: temporal markers category" \
  "grep -qi 'temporal markers\|temporal_markers' '$FILE'"

# 31. Output Contract: scale boundaries
check "Output Contract: scale boundaries category" \
  "grep -qi 'scale boundaries\|scale_boundaries' '$FILE'"

# 32. Output Contract references sst-research-protocol schema
check "Output Contract references sst-research-protocol schema" \
  "grep -qi 'sst.research.protocol.*schema\|schema.*sst.research.protocol\|research.protocol.*schema' '$FILE'"

# 33. Ends with @foundation:context/shared/common-agent-base.md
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

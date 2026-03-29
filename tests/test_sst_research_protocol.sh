#!/usr/bin/env bash
# Test: sst-research-protocol.md exists and contains all required sections
# Run from the repo root: bash amplifier-bundle-knowledge-designer/tests/test_sst_research_protocol.sh

set -euo pipefail

FILE="amplifier-bundle-knowledge-designer/docs/sst-research-protocol.md"
PASS=0
FAIL=0

check() {
  local desc="$1"
  local pattern="$2"
  if grep -iqP "$pattern" "$FILE" 2>/dev/null; then
    echo "  PASS: $desc"
    PASS=$((PASS + 1))
  else
    echo "  FAIL: $desc  [pattern: $pattern]"
    FAIL=$((FAIL + 1))
  fi
}

echo "=== SST Research Protocol Tests ==="

# File existence
if [ -f "$FILE" ]; then
  echo "  PASS: file exists at $FILE"
  PASS=$((PASS + 1))
else
  echo "  FAIL: file not found at $FILE"
  FAIL=$((FAIL + 1))
  echo ""
  echo "Results: $PASS passed, $FAIL failed"
  exit 1
fi

# Top-level heading
check "top-level heading" "^# SST Research Protocol"

# Research Questions section
check "Research Questions section" "^## Research Questions"

# 4 Observation categories (candidate entities)
check "observation category: Candidate Entities" "(Candidate Entities|candidate entities)"
check "entity type hint fields: timelike" "timelike"
check "entity type hint fields: spacelike" "spacelike"
check "entity type hint fields: virtual" "virtual"
check "entity type hint fields: ambiguous" "ambiguous"

# Candidate Relationships
check "observation category: Candidate Relationships" "(Candidate Relationships|candidate relationships)"
check "relationship fields: source/target or directionality" "(source|target|directionality)"
check "relationship fields: causal" "causal"
check "relationship fields: containment" "containment"
check "relationship fields: attributive" "attributive"
check "relationship fields: symmetric" "symmetric"

# Temporal Markers
check "observation category: Temporal Markers" "(Temporal Markers|temporal markers)"
check "temporal sub-types: events" "events"
check "temporal sub-types: durations" "durations"
check "temporal sub-types: sequences" "sequences"
check "temporal sub-types: state changes" "state changes"

# Scale Boundaries
check "observation category: Scale Boundaries" "(Scale Boundaries|scale boundaries)"
check "scale boundary sub-types: part-whole" "(part-whole|part.whole)"
check "scale boundary sub-types: scope hierarchies" "(scope hierarchies|scope.hierarchies)"
check "scale boundary sub-types: aggregation levels" "(aggregation levels|aggregation.levels)"

# Perplexity Query Strategy section
check "Perplexity Query Strategy section" "^## Perplexity Query Strategy"
check "query 1: broad entities" "(broad entities|broad.*entit)"
check "query 2: temporal structure" "(temporal structure|temporal.*struct)"
check "query 3: spatial structure" "(spatial structure|spatial.*struct)"
check "query 4: attributes" "attributes"
check "query 5: ambiguities" "ambigu"

# Structured Output Format section + YAML schema
check "Structured Output Format section" "^## Structured Output Format"
check "YAML schema: domain" "domain"
check "YAML schema: entities" "entities"
check "YAML schema: type_hint" "type_hint"
check "YAML schema: type_evidence" "type_evidence"
check "YAML schema: ambiguity_notes" "ambiguity_notes"
check "YAML schema: relationships" "relationships"
check "YAML schema: direction" "direction"
check "YAML schema: semantic_hint" "semantic_hint"
check "YAML schema: evidence" "evidence"
check "YAML schema: temporal_markers" "temporal_markers"
check "YAML schema: scale_boundaries" "scale_boundaries"
check "YAML schema: container" "container"
check "YAML schema: members" "members"

# Handling Ambiguity section
check "Handling Ambiguity section" "^## Handling Ambiguity"
check "ambiguity: record all interpretations" "(record all|all interpretation)"
check "ambiguity: modeling agents resolve" "(modeling agents|modell?ing agent)"

# Quality Criteria section
check "Quality Criteria section" "^## Quality Criteria"
check "quality: every entity listed" "(every entity|entities listed)"
check "quality: sources cited" "(sources cited|sources? cit)"

echo ""
echo "Results: $PASS passed, $FAIL failed"

if [ $FAIL -eq 0 ]; then
  echo "ALL TESTS PASSED"
  exit 0
else
  echo "SOME TESTS FAILED"
  exit 1
fi

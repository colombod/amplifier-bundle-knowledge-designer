#!/usr/bin/env bash
# Test: sst-dot-rendering-guide.md — acceptance criteria verification
# Run from repo root: bash amplifier-bundle-knowledge-designer/tests/test_sst_dot_rendering_guide.sh

set -euo pipefail

TARGET="amplifier-bundle-knowledge-designer/context/sst-dot-rendering-guide.md"
PASS=0
FAIL=0

check() {
    local desc="$1"
    local result="$2"
    if [[ "$result" == "0" ]]; then
        echo "  PASS: $desc"
        ((PASS++)) || true
    else
        echo "  FAIL: $desc"
        ((FAIL++)) || true
    fi
}

echo "=== SST DOT Rendering Guide — Acceptance Tests ==="
echo ""

# --- File existence ---
echo "# File existence"
test -f "$TARGET"
check "file exists at $TARGET" "$?"

# --- Heading ---
echo ""
echo "# Heading"
grep -q "^# SST DOT Rendering Guide" "$TARGET"
check "heading: '# SST DOT Rendering Guide'" "$?"

# --- Reference to full spec ---
echo ""
echo "# Reference to full spec"
grep -q "@knowledge-designer:docs/sst-dot-renderer.md" "$TARGET"
check "reference to @knowledge-designer:docs/sst-dot-renderer.md" "$?"

# --- Core principle ---
echo ""
echo "# Core principle"
grep -q "You are rendering an abstract SST graph" "$TARGET"
check "core principle: 'You are rendering an abstract SST graph'" "$?"

# --- Shape quick reference table ---
echo ""
echo "# Shape quick reference table"
grep -q "Event" "$TARGET" && grep -q "ellipse" "$TARGET"
check "shape table: Event / ellipse" "$?"

grep -q "Thing" "$TARGET" && grep -q "box" "$TARGET"
check "shape table: Thing / box" "$?"

grep -q "Concept" "$TARGET" && grep -q "hexagon" "$TARGET"
check "shape table: Concept / hexagon" "$?"

grep -q "dashed" "$TARGET"
check "shape table: Concept dashed style present" "$?"

# --- Edge quick reference table ---
echo ""
echo "# Edge quick reference table"
grep -q "NEAR" "$TARGET"
check "edge table: NEAR" "$?"

grep -q "LEADS_TO+" "$TARGET"
check "edge table: LEADS_TO+" "$?"

grep -q "LEADS_TO-" "$TARGET"
check "edge table: LEADS_TO-" "$?"

grep -q "CONTAINS" "$TARGET"
check "edge table: CONTAINS" "$?"

grep -q "EXPRESSES" "$TARGET"
check "edge table: EXPRESSES" "$?"

# --- Edge label format ---
echo ""
echo "# Edge label format"
grep -q 'TYPE:"semantic_label"' "$TARGET"
check "edge label format: TYPE:\"semantic_label\"" "$?"

grep -qE 'LEADS_TO\+:"causes"' "$TARGET"
check "edge label example: LEADS_TO+:\"causes\"" "$?"

grep -qE 'CONTAINS:"has_part"' "$TARGET"
check "edge label example: CONTAINS:\"has_part\"" "$?"

grep -qE 'EXPRESSES:"has_property"' "$TARGET"
check "edge label example: EXPRESSES:\"has_property\"" "$?"

grep -qE 'NEAR:"similar_to"' "$TARGET"
check "edge label example: NEAR:\"similar_to\"" "$?"

# --- Bare types without semantic labels are invalid ---
echo ""
echo "# Bare type validation message"
grep -qi "invalid\|bare" "$TARGET"
check "bare types without semantic labels are invalid" "$?"

# --- Reference to edge semantics ---
echo ""
echo "# Reference to edge semantics"
grep -q "@knowledge-designer:docs/sst-edge-semantics.md" "$TARGET"
check "reference to @knowledge-designer:docs/sst-edge-semantics.md" "$?"

# --- Uncertainty notation ---
echo ""
echo "# Uncertainty notation"
grep -q '?-' "$TARGET"
check "uncertainty: ?- prefix" "$?"

grep -q '\[?\]' "$TARGET"
check "uncertainty: [?] for edge type" "$?"

# --- Legend requirement ---
echo ""
echo "# Legend requirement"
grep -qi "legend" "$TARGET"
check "legend requirement present" "$?"

# The guide should REFERENCE the full spec for legend, not duplicate the full DOT block.
# Verify it mentions the spec reference for legend (not just copying the subgraph verbatim).
grep -q "@knowledge-designer:docs/sst-dot-renderer.md" "$TARGET"
check "legend references full spec (not duplicated)" "$?"

# --- Behavioral guidance (what to do), not specification ---
# Check that it doesn't embed the full legend DOT block.
# The actual block uses internal anchor variables like _legend_event, _legend_thing, etc.
# These only appear if the DOT block was copied verbatim.
echo ""
echo "# Content is behavioral guidance (not duplicate of full spec)"
! grep -q "_legend_event" "$TARGET"
check "does not duplicate legend subgraph DOT block (no _legend_event anchor)" "$?"

echo ""
echo "==================================="
echo "Results: PASS=$PASS  FAIL=$FAIL"
echo "==================================="

if [[ "$FAIL" -gt 0 ]]; then
    exit 1
fi
exit 0

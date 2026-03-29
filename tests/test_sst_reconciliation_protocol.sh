#!/usr/bin/env bash
# Test: SST Reconciliation Protocol document acceptance criteria
# This test should FAIL before the document is created.
#
# Convention: All condition evaluations go through the check() helper, which
# uses `if eval ...; then` to guard non-zero exits. set -euo pipefail is safe
# here because any command run OUTSIDE check() will correctly abort the script
# on unexpected failure. Do NOT add bare eval/subshell calls outside check().

set -euo pipefail
PASS=0
FAIL=0
FILE="amplifier-bundle-knowledge-designer/docs/sst-reconciliation-protocol.md"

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

echo "=== SST Reconciliation Protocol Tests ==="
echo ""

# 1. File exists
check "File exists at expected path" "test -f '$FILE'"

# 2. Top-level heading
check "Has '# SST Reconciliation Protocol' heading" "grep -q '^# SST Reconciliation Protocol' '$FILE'"

# 3. Intro mentions both agents
check "Mentions sst-reconciler agent" "grep -q 'sst-reconciler' '$FILE'"
check "Mentions sst-constraint-investigator agent" "grep -q 'sst-constraint-investigator' '$FILE'"

# 4. D-NN Divergence Register section
check "Has D-NN Divergence Register section" "grep -q 'D-NN Divergence Register' '$FILE'"

# 5. YAML schema fields
check "Schema has d_nn_id field" "grep -q 'd_nn_id' '$FILE'"
check "Schema has node_or_edge field" "grep -q 'node_or_edge' '$FILE'"
check "Schema has element_kind field" "grep -q 'element_kind' '$FILE'"
check "Schema has claim_prescriptive field" "grep -q 'claim_prescriptive' '$FILE'"
check "Schema has claim_diagnostic field" "grep -q 'claim_diagnostic' '$FILE'"
check "Schema has category field" "grep -q '  category:' '$FILE'"
check "Schema has status field" "grep -q '  status:' '$FILE'"
check "Schema has verdict field" "grep -q '  verdict:' '$FILE'"
check "Schema has verdict_evidence field" "grep -q 'verdict_evidence' '$FILE'"
check "Schema has resolution_date field" "grep -q 'resolution_date' '$FILE'"
check "Schema has semantic_label field" "grep -q 'semantic_label' '$FILE'"
check "Schema has evidence field" "grep -q '    evidence:' '$FILE'"
check "Schema has source field inside claims" "grep -q '    source:' '$FILE'"

# 6. D-NN Categories table (5 categories)
check "Has D-NN Categories section" "grep -q 'D-NN Categories' '$FILE'"
check "Has node_type category" "grep -q 'node_type' '$FILE'"
check "Has edge_type category" "grep -q 'edge_type' '$FILE'"
check "Has semantic_label category" "grep -q 'semantic_label' '$FILE'"
check "Has constraint_violation category" "grep -q 'constraint_violation' '$FILE'"
check "Has missing_element category" "grep -q 'missing_element' '$FILE'"

# 7. Convergence Rules section
check "Has Convergence Rules section" "grep -q 'Convergence Rules' '$FILE'"
check "Node convergence rule (same SST type)" "grep -qi 'same.*type\|same sst' '$FILE'"
check "Edge convergence rule (same edge type)" "grep -qi 'same edge type' '$FILE'"
check "Semantic synonym rule (MAY-converge)" "grep -qi 'synonym\|synonymous' '$FILE'"

# 8. Divergence Rules section
check "Has Divergence Rules section" "grep -q 'Divergence Rules' '$FILE'"
check "Has type mismatch trigger" "grep -qi 'type mismatch' '$FILE'"
check "Has edge type mismatch trigger" "grep -qi 'edge type mismatch' '$FILE'"
check "Has irreconcilable labels trigger" "grep -qi 'irreconcilable' '$FILE'"
check "Has missing element trigger (in Divergence)" "grep -qi 'missing element\|missing_element' '$FILE'"
check "Has constraint violation trigger (in Divergence)" "grep -qi 'constraint violation\|constraint_violation' '$FILE'"
check "States exactly one D-NN per divergence" "grep -qi 'exactly one\|one D-NN' '$FILE'"
check "No silent resolution rule" "grep -qi 'silent' '$FILE'"

# 9. Escalation Rules section
check "Has Escalation Rules section" "grep -q 'Escalation Rules' '$FILE'"
check "All D-NNs escalate" "grep -qi 'all D-NN\|ALL D-NN' '$FILE'"
check "Has approve option" "grep -q 'approve' '$FILE'"
check "Has defer option" "grep -q 'defer' '$FILE'"
check "Has approve-all option" "grep -q 'approve-all\|approve all' '$FILE'"

# 10. Evidence Citation Format section
check "Has Evidence Citation Format section" "grep -q 'Evidence Citation Format' '$FILE'"
check "Has citation format with agent_name" "grep -q 'agent_name' '$FILE'"
check "Has example from prescriptive-modeler" "grep -q 'prescriptive-modeler' '$FILE'"
check "Has example from diagnostic-analyzer" "grep -q 'diagnostic-analyzer' '$FILE'"
check "Has example from domain-researcher" "grep -q 'domain-researcher' '$FILE'"

# 11. D-NN Lifecycle section (ASCII diagram)
check "Has D-NN Lifecycle section" "grep -q 'D-NN Lifecycle' '$FILE'"
check "Has ASCII lifecycle diagram (open state)" "grep -q 'open' '$FILE'"
check "Has investigating state" "grep -q 'investigating' '$FILE'"
check "Has resolved state" "grep -q 'resolved' '$FILE'"
check "Has deferred state" "grep -q 'deferred' '$FILE'"

# 12. Status Definitions table (4 statuses)
check "Has Status Definitions section" "grep -q 'Status Definitions' '$FILE'"
check "Has open status defined" "grep -q '| open ' '$FILE' || grep -q '| \`open\`' '$FILE'"
check "Has investigating status defined" "grep -q '| investigating ' '$FILE' || grep -q '| \`investigating\`' '$FILE'"
check "Has resolved status defined" "grep -q '| resolved ' '$FILE' || grep -q '| \`resolved\`' '$FILE'"
check "Has deferred status defined" "grep -q '| deferred ' '$FILE' || grep -q '| \`deferred\`' '$FILE'"

# 13. Invariants section
check "Has Invariants section" "grep -qi 'Invariants' '$FILE'"
check "D-NN record immutable once created" "grep -qi 'immutable' '$FILE'"
check "Status progresses forward only" "grep -qi 'forward only\|forward-only' '$FILE'"
check "Register persists across passes" "grep -qi 'persists across\|persist.*across' '$FILE'"

echo ""
echo "Results: $PASS passed, $FAIL failed"
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi

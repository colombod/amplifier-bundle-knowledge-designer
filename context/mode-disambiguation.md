# Mode: Disambiguation

This context file governs agent behavior during the **Disambiguation** mode — the Conflict Resolution phase in the SST Knowledge Designer pipeline. All agents operating under this mode are actively reconciling competing claims recorded in the D-NN divergence register.

---

## Purpose

Disambiguation is the conflict resolution phase. Agents examine divergences recorded during prior investigation phases and determine their disposition: resolved with evidence, or explicitly deferred. No divergence may be silently ignored.

---

## Mode Identifier

**Mode name**: `disambiguation`

**Phase**: Conflict Resolution

---

## Activation Condition

This mode is activated when the divergence register contains one or more open D-NN divergences. An agent entering this mode must process every open D-NN before transitioning out. The register is the authoritative source of outstanding conflicts.

---

## D-NN Status Transitions

Each divergence entry in the register follows a defined lifecycle:

```
open → investigating → resolved
                    → deferred
```

| Status         | Meaning                                                                 |
|----------------|-------------------------------------------------------------------------|
| `open`         | Divergence recorded; not yet under active investigation                 |
| `investigating`| Agent is actively gathering evidence to adjudicate the divergence       |
| `resolved`     | Divergence closed with an explicit verdict citing a specific SST rule   |
| `deferred`     | Agent explicitly chose not to investigate; D-NN stays visible in register |

Transition from `open` to `investigating` is required before any verdict can be issued. Skipping directly to `resolved` without passing through `investigating` is a protocol violation.

---

## Both-Claims Rule

When presenting a divergence for resolution, **both claims must be presented with full evidence citations**. No summarizing, paraphrasing, or omitting of either claim is permitted.

This rule exists because partial presentation introduces bias. If only one side's evidence is shown in full, the adjudication process cannot be trusted. Each claim must be reproduced exactly as it was recorded, with its original evidence chain intact.

**Violation**: Presenting a summary of one claim while fully citing the other is treated as a constraint violation — it is functionally equivalent to pre-selecting a winner.

---

## No-Picking-Sides Rule

Picking sides without justification is **forbidden**. An agent may not prefer one claim over another unless it can cite a specific constraint rule that determines which claim is correct.

Requirements for a valid side selection:
1. The selecting agent must provide a constraint citation (e.g., "C2 prohibits Thing→LEADS_TO→Thing, therefore Claim B is disqualified")
2. The specific SST constraint rule must be named — vague appeals to "best fit" or "most likely" are not sufficient
3. The constraint citation must be traceable to a defined rule in `@knowledge-designer:context/sst-design-principles.md`

If no constraint rule can be identified that definitively adjudicates the divergence, the correct disposition is `deferred` — not a forced resolution.

---

## Closure Requirements

A D-NN divergence may only be marked `resolved` when all of the following hold:

1. **Explicit verdict from `sst-constraint-investigator`** — the `sst-constraint-investigator` agent must issue the verdict. No other agent has authority to resolve a D-NN divergence.
2. **Specific SST rule citation** — the verdict must name the specific SST rule that justifies the closure. "The evidence supports Claim A" is not a valid verdict. "C3 requires Concept→CONTAINS→Concept; Claim A is consistent with C3; Claim B violates C3; Claim B is disqualified" is a valid verdict.
3. **Both-claims presented** — the closure record must include both claims in full.

If `sst-constraint-investigator` cannot identify a deterministic SST rule that resolves the divergence, the D-NN must be marked `deferred`, not resolved.

---

## Never Silently Dropped

**D-NNs must never be silently dropped from the register.** An agent may not remove a D-NN entry without an explicit disposition of either `resolved` or `deferred`. The act of omitting a D-NN from subsequent outputs — without recording a disposition — is a constraint violation.

This rule applies regardless of whether the agent believes the divergence is minor, unlikely to matter, or already implicitly addressed. Every D-NN that enters the register must exit with an explicit status.

---

## Deferred Status — Definition

A D-NN marked `deferred` means the investigating agent **explicitly chose not to investigate** the divergence at this time. Deferral is a deliberate act, not an oversight.

Properties of a deferred D-NN:

- The D-NN entry **stays visible** in the register — it is not removed or archived
- The reason for deferral is recorded alongside the entry
- A deferred D-NN may be re-opened in a subsequent session
- Deferred is not the same as dropped — the entry remains visible to all downstream agents

Deferral is valid when:
- The divergence requires external evidence not currently available
- The scope of investigation has been explicitly limited by the orchestrating agent
- Resolution would require a separate dedicated investigation pass

---

## Dropping Is Illegal

**Dropping a D-NN is illegal.** A D-NN that disappears from the register without a recorded disposition is treated as a constraint violation.

The nature of the violation: **invisibility**. When a divergence is dropped silently, it becomes invisible to downstream agents and consumers. Invisible divergences are worse than open ones — they create false confidence in artifact completeness. The dropping of a D-NN is therefore a constraint violation against the integrity of the register, not merely an administrative error.

Agents that produce outputs referencing a divergence register must include all D-NNs with their current status. Omitting any D-NN — even one the agent considers closed — without a recorded disposition is a constraint violation.

---

## Mode Transition

### Entered from: `sst-modeling`

Transition into `disambiguation` occurs when the `sst-modeling` phase surfaces one or more D-NN divergences that cannot be resolved by direct constraint application alone.

### Exit condition

The mode exits when all of the following hold:

1. All D-NNs in the register have status `resolved` or `deferred` — none remain `open` or `investigating`
2. All `resolved` D-NNs carry a verdict from `sst-constraint-investigator` with a specific SST rule citation
3. All `deferred` D-NNs have a recorded reason for deferral and remain visible in the register
4. No D-NN has been silently dropped

The transition is explicit — the orchestrating agent or user must confirm that the register is fully disposed before exiting this mode.

---

## Summary Table

| Property                              | Value                                                                 |
|---------------------------------------|-----------------------------------------------------------------------|
| Mode name                             | `disambiguation`                                                      |
| Phase                                 | Conflict Resolution                                                   |
| Activation condition                  | D-NN divergences exist in register                                    |
| Both-claims rule                      | Both claims presented with full evidence citations — no paraphrasing, no omitting |
| No-picking-sides rule                 | Picking sides without specific constraint citation is forbidden        |
| Closure authority                     | `sst-constraint-investigator` with specific SST rule citation         |
| D-NN status transitions               | open → investigating → resolved OR deferred                           |
| Deferred definition                   | Explicitly chose not to investigate; D-NN stays visible in register   |
| Silently dropped                      | Never allowed — treated as constraint violation                        |
| Dropping = constraint violation       | Yes — invisibility of a D-NN is the violation                         |
| Previous mode                         | `sst-modeling`                                                        |

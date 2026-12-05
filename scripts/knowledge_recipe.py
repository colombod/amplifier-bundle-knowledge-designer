"""Deterministic data boundaries for the two staged SST recipes.

All caller/agent data arrives through environment values, never shell source.
Canonical YAML files contain JSON (a YAML subset). Candidate files are not
canonical; publish is called only in the stage AFTER the acceptance gate.
"""

from copy import deepcopy
from datetime import date
import hashlib
import json
import os
from pathlib import Path
import re
import tempfile

import yaml


def require(condition, message):
    if not condition:
        raise ValueError(message)


def array(value, label):
    require(isinstance(value, list), f"{label} must be an array")
    return value


def object_(value, label):
    require(isinstance(value, dict), f"{label} must be an object")
    return value


def text(value, label):
    require(isinstance(value, str) and bool(value.strip()), f"{label} must be non-empty")
    return value


def indexed(items, key="id"):
    result = {}
    for item in array(items, key):
        object_(item, key)
        ident = text(item.get(key), key)
        require(ident not in result, f"duplicate {key}: {ident}")
        result[ident] = item
    return result


def select_divergences(candidates, message):
    choices = indexed(candidates, "d_nn_id")
    message = message.strip()
    if message == "all":
        wanted = list(choices)
    elif message == "none":
        wanted = []
    else:
        wanted = json.loads(message)  # Empty/malformed input must NOT mean "all".
        array(wanted, "selection")
        require(all(isinstance(x, str) for x in wanted), "selection IDs must be strings")
        require(len(wanted) == len(set(wanted)), "duplicate selection")
    require(set(wanted) <= choices.keys(), "unknown divergence ID")
    require(len(wanted) <= 50, "at most 50 divergences may be investigated per run")
    return [choices[x] for x in wanted]


def decisions_for(entries, message):
    active = {x["id"]: x for x in entries if x["status"] == "quarantined"}
    supplied = indexed(json.loads(message), "qr_id")
    require(supplied.keys() <= active.keys(), "unknown or inactive QR-ID")
    result = []
    for ident in active:
        decision = supplied.get(ident, {"qr_id": ident, "action": "skip", "value": None})
        action = decision.get("action")
        require(action in ("supply", "agent", "exclude", "skip"), "invalid remediation action")
        if action == "supply":
            text(decision.get("value"), "supplied evidence")
        if action == "agent":
            require(decision.get("value") == "knowledge-designer:domain-researcher",
                    "only the declared domain-researcher may gather evidence")
        result.append(decision)
    return result


def graph(model):
    model = deepcopy(object_(model, "model"))
    nodes = indexed(model.get("nodes"))
    edges = indexed(model.get("edges"))
    require(not (nodes.keys() & edges.keys()), "node and edge IDs must be globally unique")
    for node in nodes.values():
        require(node.get("sst_type") in ("e", "t", "c"), "node sst_type must be e/t/c")
    for edge in edges.values():
        require(edge.get("from") in nodes and edge.get("to") in nodes, "dangling edge")
        require(edge.get("edge_type") in ("ST0", "ST1", "ST2", "ST3"), "invalid SST edge type")
        text(edge.get("semantic_label"), "edge semantic_label")
        a, b = nodes[edge["from"]]["sst_type"], nodes[edge["to"]]["sst_type"]
        valid = {"ST0": a == b, "ST1": a == b == "e",
                 "ST2": (a, b) in (("e", "e"), ("e", "t"), ("t", "t")),
                 "ST3": b == "c"}
        require(valid[edge["edge_type"]], f"SST constraint violation: {edge['id']}")
    return model


def filter_model(model, blocked):
    """Remove quarantined/excluded IDs, incident edges and dependent inferences."""
    model = deepcopy(object_(model, "model"))
    indexed(model.get("nodes"))
    indexed(model.get("edges"))
    blocked = set(blocked)
    removed = []
    while True:
        changed = False
        node_ids = {x["id"] for x in model["nodes"]}
        for kind in ("nodes", "edges"):
            kept = []
            for element in model[kind]:
                grounding = element.get("grounding", {})
                reject = (element["id"] in blocked or
                          element.get("from") in blocked or element.get("to") in blocked or
                          (kind == "edges" and (element.get("from") not in node_ids or
                                               element.get("to") not in node_ids)) or
                          bool(set(grounding.get("derived_from", [])) & blocked))
                if reject:
                    blocked.add(element["id"])
                    removed.append((kind, element))
                    changed = True
                else:
                    kept.append(element)
            model[kind] = kept
        if not changed:
            return graph(model), removed


def validate_grounding(model, evidence):
    elements = indexed(model["nodes"] + model["edges"])
    pool = {}
    for source in array(evidence, "evidence_pool"):
        pool.setdefault(source["ref"], []).append(source["quote"])
    for element in elements.values():
        grounding = object_(element.get("grounding"), "grounding")
        tier = grounding.get("tier")
        require(tier in ("direct_evidence", "supported_inference", "logical_implication"),
                "invalid grounding tier")
        text(grounding.get("rationale"), "grounding rationale")
        if tier == "direct_evidence":
            sources = array(grounding.get("sources"), "sources")
            require(bool(sources), "direct evidence requires sources")
            for source in sources:
                text(source.get("ref"), "source ref")
                text(source.get("quote"), "source quote")
                require(any(source["quote"] in quote for quote in pool.get(source["ref"], [])),
                        "direct-evidence quote absent from evidence pool")
        elif tier == "supported_inference":
            refs = array(grounding.get("derived_from"), "derived_from")
            require(len(set(refs)) >= 2, "inference requires two direct-evidence IDs")
            require(all(x in elements and elements[x]["grounding"]["tier"] == "direct_evidence"
                        for x in refs), "inference must resolve to direct evidence")
        else:
            # General model approval is not an element-specific grounding annotation.
            text(grounding.get("human_annotation"), "logical implication human annotation")


def dot(model):
    quote = json.dumps
    colors = {"direct_evidence": "#90EE90", "supported_inference": "#FFD700",
              "logical_implication": "#FF8C00"}
    lines = ["digraph SST {"]
    shapes = {"e": "ellipse", "t": "box", "c": "hexagon"}
    arrows = {"ST0": "style=dotted, dir=none", "ST1": "arrowhead=normal",
              "ST2": "arrowhead=diamond", "ST3": "arrowhead=open"}
    for node in model["nodes"]:
        kind = node["sst_type"]
        style = "filled,dashed" if kind == "c" else "filled"
        lines.append(f'  {quote(node["id"])} [label={quote(node.get("name", node["id"]))}, '
                     f'shape={shapes[kind]}, style="{style}", fillcolor="{colors[node["grounding"]["tier"]]}"];')
    for edge in model["edges"]:
        lines.append(f'  {quote(edge["from"])} -> {quote(edge["to"])} '
                     f'[label={quote(edge["edge_type"] + ": " + edge["semantic_label"])}, '
                     f'{arrows[edge["edge_type"]]}, color="{colors[edge["grounding"]["tier"]]}"];')
    lines.append('  subgraph cluster_legend { label="Grounding (quarantine excluded)";')
    for tier, color in colors.items():
        lines.append(f'    {quote("legend_" + tier)} [label={quote(tier)}, '
                     f'style=filled, fillcolor="{color}"];')
    return "\n".join(lines + ["  }", "}"])


def scoped(root, path):
    path = Path(path)
    path = (root / path).resolve() if not path.is_absolute() else path.resolve()
    require(path.is_relative_to(root) and path != root, "artifact path escapes discovery_output_dir")
    return path


def load(path):
    return yaml.safe_load(path.read_text())


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.exists() else None


def save(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    # Per-file atomic replacement; approval-time hashes guard stale inputs.
    with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as stream:
        temp = Path(stream.name)
        stream.write(json.dumps(value, indent=2, ensure_ascii=False) + "\n")
    temp.replace(path)


def paths(root):
    return {key: str(scoped(root, name)) for key, name in {
        "model_path": "sst-model.yaml", "quarantine_register_path": "quarantine-register.yaml",
        "evidence_pool_path": "evidence-pool.json", "domain_context_path": "domain-context.yaml",
        "dot_path": "sst-model.dot"}.items()}


def audit_entries(report):
    object_(report, "audit report")
    entries = array(report.get("quarantine_entries"), "quarantine_entries")
    for item in entries:
        object_(item, "quarantine entry")
        text(item.get("element_id"), "quarantine element_id")
        text(item.get("failure_reason"), "failure_reason")
        require(item.get("element_type") in ("node", "edge"), "invalid element_type")
        object_(item.get("element"), "quarantined element snapshot")
        require(item["element"].get("id") == item["element_id"], "snapshot ID mismatch")
    return entries


def check_audit(report, model):
    expected = indexed(model["nodes"] + model["edges"])
    audited = array(report.get("audited_ids"), "audited_ids")
    require(len(audited) == len(set(audited)) and set(audited) == expected.keys(),
            "final audit must cover every candidate node and edge exactly once")
    entries = audit_entries(report)
    require({x["element_id"] for x in entries} <= expected.keys(), "unknown final-audit element")
    for entry in entries:
        require(entry["element"] == expected[entry["element_id"]],
                "audit snapshot does not match corrected producer element")


def append_quarantine(register, entries):
    by_element = {x["element_id"]: x for x in register}
    for entry in entries:
        ident = entry["element_id"]
        if ident in by_element:
            # Keep exclusions permanent; fresh audit may not resurrect them.
            if by_element[ident]["status"] != "excluded":
                by_element[ident].update(deepcopy(entry), status="quarantined")
        else:
            number = 1
            used = {x["id"] for x in register}
            while f"QR-{number:03d}" in used:
                number += 1
            record = dict(deepcopy(entry), id=f"QR-{number:03d}", status="quarantined",
                          correction_attempts=2)
            register.append(record)
            by_element[ident] = record
    return register


def filtered_output(output, register, evidence):
    output = deepcopy(output)
    blocked = [x["element_id"] for x in register if x["status"] in ("quarantined", "excluded")]
    model, removed = filter_model(output["unified_model"], blocked)
    entries = [{"element_id": x["id"], "element_type": "node" if kind == "nodes" else "edge",
                "element": x, "failure_reason": "Quarantined ID, incident edge or grounding dependency"}
               for kind, x in removed if x["id"] not in blocked]
    append_quarantine(register, entries)
    validate_grounding(model, evidence)
    output["unified_model"] = model
    # Never retain an agent-generated graph string that could reintroduce blocked nodes.
    output["verified_dot"] = dot(model)
    return output


def candidate(root, name, output, register, evidence, canonical_paths):
    array(evidence, "evidence_pool")
    for value in canonical_paths.values():
        scoped(root, value)
    require(len(set(canonical_paths.values())) == len(canonical_paths), "artifact paths must be distinct")
    target = scoped(root, name)
    preview_dot = scoped(root, name + ".dot")
    require(not ({target, preview_dot} & {Path(x) for x in canonical_paths.values()}),
            "candidate paths must not alias canonical inputs")
    output = filtered_output(output, register, evidence)
    targets = [Path(value) for value in canonical_paths.values()]
    payload = {"model": output, "quarantine_register": register, "evidence_pool": evidence,
               "paths": canonical_paths, "input_hashes": {str(p): digest(p) for p in targets}}
    save(target, payload)
    preview_dot.write_text(output["verified_dot"])
    return {"candidate_path": str(target), "candidate_sha256": digest(target),
            "dot_path": str(preview_dot), "paths": canonical_paths,
            "model": output, "quarantine_register": register,
            "summary": {"nodes": len(output["unified_model"]["nodes"]),
                        "edges": len(output["unified_model"]["edges"]),
                        "quarantined": sum(x["status"] == "quarantined" for x in register),
                        "excluded": sum(x["status"] == "excluded" for x in register)}}


def publish(root, preview, message):
    require(message.strip() == "accept", "approve with message 'accept'; refinement is a separate run")
    path = scoped(root, preview["candidate_path"])
    require(digest(path) == preview["candidate_sha256"], "candidate changed since review")
    payload = load(path)
    for name, old_hash in payload["input_hashes"].items():
        require(digest(scoped(root, name)) == old_hash, "canonical input changed since review")
    output = filtered_output(payload["model"], payload["quarantine_register"], payload["evidence_pool"])
    for record in output.get("divergence_register", []):
        if record["status"] == "investigating":
            text(record.get("verdict_evidence"), "D-NN verdict evidence")
            require(record.get("verdict") in ("converged", "diverged"), "missing D-NN verdict")
            record.update(status="resolved", resolution_date=date.today().isoformat())
    p = payload["paths"]
    # Validate every destination before the first write.
    destinations = {k: scoped(root, p[k]) for k in
                    ("model_path", "quarantine_register_path", "evidence_pool_path", "dot_path")}
    save(destinations["model_path"], output)
    save(destinations["quarantine_register_path"], payload["quarantine_register"])
    save(destinations["evidence_pool_path"], payload["evidence_pool"])
    destinations["dot_path"].write_text(output["verified_dot"])
    return {"published": True, "paths": p}


def check_divergences(original, proposed, selected):
    before, after = indexed(original, "d_nn_id"), indexed(proposed, "d_nn_id")
    allowed = indexed(selected, "d_nn_id")
    require(before.keys() == after.keys(), "every D-NN must survive reconciliation")
    immutable = ("d_nn_id", "node_or_edge", "element_kind", "claim_prescriptive",
                 "claim_diagnostic", "category")
    for ident, record in before.items():
        require(bool(re.fullmatch(r"D-\d{2,}", ident)), "D-NN IDs must use D-01 format")
        require(all(key in record for key in immutable), "incomplete D-NN record")
        require(all(record[key] == after[ident].get(key) for key in immutable),
                "D-NN immutable claims changed")
        require(after[ident].get("status") in ("investigating", "deferred"),
                "D-NN may be resolved only after acceptance")
        if after[ident]["status"] == "deferred":
            require(after[ident].get("verdict") is None and
                    after[ident].get("verdict_evidence") is None and
                    bool(after[ident].get("resolution_date")), "invalid deferred D-NN")
        else:
            require(ident in allowed, "cannot propose a verdict for an unselected divergence")
            require(after[ident].get("verdict") in ("converged", "diverged") and
                    after[ident].get("resolution_date") is None, "invalid proposed D-NN verdict")
            text(after[ident].get("verdict_evidence"), "D-NN verdict evidence")


def refinement_inputs(root, env):
    p = paths(root)
    for key in ("model_path", "quarantine_register_path", "domain_context_path", "evidence_pool_path"):
        if env.get("SST_" + key.upper()):
            p[key] = str(scoped(root, env["SST_" + key.upper()]))
    output = object_(load(Path(p["model_path"])), "canonical output")
    graph(output["unified_model"])
    register = array(load(Path(p["quarantine_register_path"])), "quarantine register")
    indexed(register)
    for record in register:
        text(record.get("element_id"), "element_id")
        require(record.get("status") in ("quarantined", "excluded", "resolved"), "invalid QR status")
        object_(record.get("element"), "remediation requires original element snapshot")
    return {"paths": p, "model": output, "quarantine_register": register,
            "domain_context": load(Path(p["domain_context_path"])),
            "evidence_pool": array(load(Path(p["evidence_pool_path"])), "evidence_pool"),
            "input_hashes": {value: digest(Path(value)) for value in p.values()}}


def prepare_refinement(root, inputs, decisions, corrected, report, evidence):
    for name, old_hash in inputs["input_hashes"].items():
        require(digest(scoped(root, name)) == old_hash, "remediation input changed during preparation")
    require(all(source in evidence for source in inputs["evidence_pool"]),
            "producer modified the original evidence pool")
    register = deepcopy(inputs["quarantine_register"])
    proposed = object_(corrected["unified_model"], "corrected model")
    check_audit(report, proposed)
    audit = {x["element_id"]: x for x in audit_entries(report)}
    decisions = indexed(decisions_for(register, json.dumps(decisions)), "qr_id")
    model = deepcopy(inputs["model"])
    elements = {x["id"]: x for x in proposed["nodes"] + proposed["edges"]}
    baseline_ids = {x["id"] for x in model["unified_model"]["nodes"] + model["unified_model"]["edges"]}
    require(baseline_ids <= elements.keys(), "producer omitted baseline elements from re-audit")
    for record in register:
        if record["status"] != "quarantined":
            continue
        choice = decisions[record["id"]]
        action, ident = choice["action"], record["element_id"]
        if action == "exclude":
            record["user_annotation"] = choice
            record["status"] = "excluded"
        elif action in ("supply", "agent"):
            record["user_annotation"] = choice
            record["correction_attempts"] = record.get("correction_attempts", 0) + 2
            if ident in elements and ident not in audit:
                record["status"] = "resolved"
                kind = "nodes" if record["element_type"] == "node" else "edges"
                model["unified_model"][kind] = [
                    x for x in model["unified_model"][kind] if x["id"] != ident
                ] + [elements[ident]]
            else:
                record["failure_reason"] = audit.get(ident, {}).get(
                    "failure_reason", "Corrected element missing from producer output")
    append_quarantine(register, audit.values())
    # Only explicitly targeted elements are merged; unrelated producer changes are ignored.
    return candidate(root, "refinement-candidate.json", model, register, evidence, inputs["paths"])


def main(env):
    root = Path(text(env.get("SST_DIR"), "discovery_output_dir")).expanduser().resolve()
    action = env["SST_ACTION"]
    data = lambda name: json.loads(env[name])
    if action == "select":
        return select_divergences(data("SST_CANDIDATES"), env["SST_MESSAGE"])
    if action == "decisions":
        return decisions_for(data("SST_INPUTS")["quarantine_register"], env["SST_MESSAGE"])
    if action == "load-refinement":
        return refinement_inputs(root, env)
    if action == "prepare-pipeline":
        output = data("SST_OUTPUT")
        check_divergences(data("SST_DIVERGENCES"), output["divergence_register"], data("SST_SELECTED"))
        check_audit(data("SST_FINAL_AUDIT"), output["unified_model"])
        p = paths(root)
        reg_path = Path(p["quarantine_register_path"])
        register = array(load(reg_path), "quarantine register") if reg_path.exists() else []
        for name in ("SST_DISCOVERY_AUDIT", "SST_MODELING_AUDIT", "SST_FINAL_AUDIT"):
            append_quarantine(register, audit_entries(data(name)))
        return candidate(root, "pipeline-candidate.json", output, register, data("SST_EVIDENCE"), p)
    if action == "prepare-refinement":
        return prepare_refinement(root, data("SST_INPUTS"), data("SST_DECISIONS"),
                                  data("SST_CORRECTED"), data("SST_FINAL_AUDIT"), data("SST_EVIDENCE"))
    if action == "publish":
        return publish(root, data("SST_PREVIEW"), env["SST_MESSAGE"])
    raise ValueError(f"unknown action: {action}")


if __name__ == "__main__":
    print(json.dumps(main(os.environ), ensure_ascii=False))
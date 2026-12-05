"""Behavioral checks for the staged recipes. Model responses and approvals are fixtures.

Run from the checkout: python -B -m unittest discover -s tests -v
The runner-level test needs amplifier-recipe-runner (already in an Amplifier Recipes host).
"""
import json
from copy import deepcopy
from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest

from scripts import knowledge_recipe as k

ROOT = Path(__file__).resolve().parents[1]
SOURCE = {'type': 'policy', 'ref': 'library-policy', 'quote': 'Checkout opens the loan.'}


def interview_fixture(derived):
    """Synthetic reviewed export: a pinned directed link plus target-local evidence."""
    domain = 'Build Verification' if derived else 'Loan Circulation'
    handoff = dict(domain=domain, intent='Which checks passed?' if derived else 'Which loans are open?',
                   focal_points=[], relationships=[], scope_in=[], scope_out=[], principles=[], stage2_notes=[])
    local = dict(kind='notebook', id='fixture-target', revision=1)
    pin = dict(id='base-pin', revision=2, name='Execution dialect')
    origin = dict(pin, kind='checkpoint') if derived else local
    if not derived:
        entries = [dict(id='loan-row', kind='raw', layer='sample', origin=local, record={'loan': 'open'}),
                   dict(id='opens', kind='edge', layer='working', origin=local,
                        record={'id': 'opens', 'from': 'checkout', 'to': 'loan', 'label': 'opens'})]
        note = dict(id='a', status='accepted', target_domain=domain, kind='answer', text='Checkout opens a loan.',
                    selection=['loan-row', 'opens'], evidence=entries, coverage='not_assessed')
        question = dict(note, id='q', kind='question', text='Can a renewal reopen a closed loan?')
        return handoff, dict(format='interview-evidence/v1', revision=2, derivation=None,
                             evidence_notes=[note, question])
    entries = [
        dict(id='link', kind='edge', origin=origin, layer='source-dialect', label='returned',
             record={'id': 'edge-9', 'from': 'call-3', 'to': 'result-4', 'relation': 'RETURNED',
                     'fields': {'exit': 0, 'env': 'linux', 'rev': 'abc'}}),
        dict(id='policy', kind='raw', origin=local, layer='sample', label='criterion v3',
             record={'criterion': 'compile@3', 'exit': 0, 'env': 'linux', 'rev': 'abc'}),
        dict(id='call', kind='node', origin=origin, layer='source-dialect', label='Invocation',
             record={'id': 'call-3', 'type': 'Invocation', 'fields': {'check': 'compile'}}),
    ]
    ids = [entry['id'] for entry in entries]
    note = dict(id='a', status='accepted', target_domain=domain, kind='answer', text='This invocation counts.',
                selection=ids, evidence=entries, coverage='witnessed',
                required_inputs=[dict(name='linked result', evidence_ids=['link', 'call'], status='witnessed',
                                      detail='The invocation produced this exit status.',
                                      match={'evidence_id': 'link', 'field': 'exit', 'equals': 0},
                                      match_result='matched'),
                                 dict(name='criterion', evidence_ids=['policy'], status='witnessed',
                                      detail='Versioned project criterion for this environment and revision.')],
                rule='Check result against criterion for this check, environment and revision.',
                counterexample='A different revision passing is not a pass here.')
    question = dict(deepcopy(note), id='q', kind='question', text='Clarify whether retries count?')
    return handoff, dict(format='interview-evidence/v1', revision=5, evidence_notes=[note, question],
                         derivation=dict(target_domain=domain, source=pin) if derived else None)


def node(ident):
    return {'id': ident, 'name': ident, 'sst_type': 'e', 'grounding': {
        'tier': 'direct_evidence', 'rationale': 'Policy states this.', 'sources': [SOURCE]}}


class BoundaryTests(unittest.TestCase):
    def test_quarantine_removes_incident_edge_and_dependent_inference(self):
        checkout, loan, due = map(node, ('checkout', 'loan', 'due'))
        due['grounding'] = {'tier': 'supported_inference', 'rationale': 'Derived.', 'derived_from': ['loan', 'checkout']}
        edge = {'id': 'opens', 'from': 'checkout', 'to': 'loan', 'edge_type': 'ST1', 'semantic_label': 'opens'}
        register = [{'id': 'QR-001', 'element_id': 'loan', 'element_type': 'node', 'element': loan,
                     'failure_reason': 'The quote does not establish this classification.', 'status': 'quarantined'}]
        output = k.filtered_output({'unified_model': {'nodes': [checkout, loan, due], 'edges': [edge]}}, register, [SOURCE])
        self.assertEqual(output['unified_model'], {'nodes': [checkout], 'edges': []})
        self.assertNotIn('"loan"', output['verified_dot'])
        self.assertEqual({x['element_id'] for x in register}, {'loan', 'due', 'opens'})
        self.assertIn('classification', register[0]['failure_reason'])

    def test_explicit_selection_only(self):
        claims = [{'d_nn_id': 'D-01'}]
        for message in ('', 'yes', '["D-02"]', '["D-01", "D-01"]'):
            with self.subTest(message=message), self.assertRaises(ValueError):
                k.select_divergences(claims, message)
        self.assertEqual(k.select_divergences(claims, 'none'), [])
        self.assertEqual(k.select_divergences(claims, '["D-01"]'), claims)
        claim = dict(claims[0], node_or_edge='loan', element_kind='node', category='node_type',
                     claim_prescriptive={'type': 'e'}, claim_diagnostic={'type': 't'})
        proposal = dict(claim, status='investigating', verdict='converged', verdict_evidence='policy', resolution_date=None)
        with self.assertRaisesRegex(ValueError, 'unselected'):
            k.check_divergences([claim], [proposal], [])

    def test_explicit_approval_and_unchanged_inputs(self):
        with TemporaryDirectory() as temp:
            root = Path(temp).resolve()
            p = k.paths(root)
            model = {'unified_model': {'nodes': [node('checkout')], 'edges': []}}
            preview = k.candidate(root, 'test-preview.json', model, [], [SOURCE], p)
            with self.assertRaisesRegex(ValueError, 'accept'):
                k.publish(root, preview, 'refine')
            Path(p['domain_context_path']).write_text('domain: changed')
            with self.assertRaisesRegex(ValueError, 'changed since review'):
                k.publish(root, preview, 'accept')
            self.assertFalse(Path(p['model_path']).exists())
            preview = k.candidate(root, 'test-preview.json', model, [], [SOURCE], p)
            Path(preview['candidate_path']).write_text('{}')
            with self.assertRaisesRegex(ValueError, 'candidate changed'):
                k.publish(root, preview, 'accept')
            self.assertFalse(Path(p['model_path']).exists())


class StagedRecipeTests(unittest.IsolatedAsyncioTestCase):
    async def test_discovery_routes_and_loss_detection(self):
        from amplifier_recipe_runner.engine import StepEngine, load_program
        path = ROOT / 'recipes/domain-discovery.yaml'
        program = load_program(path)
        for kind in ('legacy', 'scratch', 'derived', 'loss', 'unknown', 'extra-key'):
            with self.subTest(kind=kind), TemporaryDirectory() as temp:
                work = Path(temp)
                note, companion = interview_fixture(kind == 'derived')
                args = dict(program.context, handoff_note=note, recipe={'path': str(path)})
                if kind != 'legacy':
                    args['evidence_companion'] = json.dumps(companion) if kind == 'scratch' else companion
                if kind == 'unknown':
                    companion['format'] = 'future/v2'
                if kind == 'extra-key':
                    note['evidence_companion'] = companion
                scribed = []

                async def invoke(step, instruction, context):
                    self.assertEqual(step.id, 'produce-artifacts')
                    scribed.append(True)
                    doc = {'domain': note['domain'], 'entities': [], 'relationships': []}
                    self.assertEqual(context['validated_handoff'], note)
                    if kind != 'legacy':
                        self.assertEqual(context['reviewed_input']['companion'], companion)
                        doc['evidence_companion'] = deepcopy(companion)
                    if kind == 'loss':
                        doc['evidence_companion']['evidence_notes'][0]['evidence'].pop()
                    k.save(work / 'discovery/domain-context.yaml', doc)
                    return 'fixture scribe'

                result = await StepEngine(program, invoke_agent=invoke, workspace=work, run_id='fixture',
                                          recipe_path=path).execute(args)
                if kind in ('unknown', 'extra-key'):
                    self.assertNotEqual(result.status, 'succeeded')
                    self.assertFalse(scribed)
                    self.assertFalse((work / 'discovery').exists())
                elif kind == 'loss':
                    self.assertNotEqual(result.status, 'succeeded')
                    self.assertIn('scribe lost or changed', str(result.error))
                else:
                    self.assertEqual(result.status, 'succeeded', result.error)
                    evidence = k.context_input(work / 'discovery/domain-context.yaml')
                    self.assertEqual(evidence['companion'], companion if kind != 'legacy' else None)
                    if kind != 'legacy':
                        self.assertEqual(list(evidence['answers']), ['a'])
                        self.assertEqual(evidence['issues'][0]['note_id'], 'q')

    def test_derived_claim_uses_prior_relationship_and_local_evidence_without_copy(self):
        handoff, companion = interview_fixture(True)
        ctx = k.interview_input(companion, handoff['domain'])
        refs = ctx['answers']['a']['quotes']
        evidence = [{'type': 'selected_record', 'ref': ref, 'quote': q} for ref, q in refs.items()]
        grounding = dict(tier='supported_inference', evidence_note='a', derived_from=list(refs),
                         rationale=companion['evidence_notes'][0]['rule'])
        model = dict(unified_model=dict(nodes=[dict(id='verified-build', sst_type='e', grounding=grounding)],
                                        edges=[]))
        with TemporaryDirectory() as temp:
            root = Path(temp)
            k.save(root / 'domain-context.yaml', dict(domain=handoff['domain'], evidence_companion=companion))
            preview = k.candidate(root, 'preview.json', model, [], evidence, k.paths(root))
            self.assertFalse((root / 'sst-model.yaml').exists())
            k.publish(root, preview, 'accept')
            self.assertEqual(k.load(root / 'sst-model.yaml')['unified_model'], model['unified_model'])
            self.assertEqual(k.load(root / 'evidence-pool.json'), evidence)
            refinement = k.refinement_inputs(root, {})
            self.assertEqual(refinement['domain_context']['evidence_companion'], companion)
        for mutate, error in [
            (lambda g: g.update(evidence_note='q'), 'non-answer'),
            (lambda g: g.update(derived_from=['input:link', 'input:call']), 'missing required'),
            (lambda g: g.update(derived_from=['input:schema', 'input:policy']), 'direct evidence'),
            (lambda g: g.update(tier='direct_evidence'), 'not direct evidence'),
        ]:
            with self.subTest(error=error), self.assertRaisesRegex(ValueError, error):
                invalid = deepcopy(model)
                mutate(invalid['unified_model']['nodes'][0]['grounding'])
                k.filtered_output(invalid, [], evidence, ctx)
        with self.assertRaisesRegex(ValueError, 'direct evidence'):
            k.filtered_output(model, [], evidence[1:], ctx)

    def test_match_field_bag_uses_layer_not_a_column_name_or_record_kind(self):
        cases = [
            ('sample', {'exit': 0, 'fields': 'ordinary sample column'}, 'exit', 0, True),
            ('sample', {'exit': 0, 'fields': 'ordinary sample column'}, 'fields', 'ordinary sample column', True),
            ('source-dialect', {'id': 'w1', 'fields': {'exit': 0}}, 'exit', 0, True),
            ('source-dialect', {'id': 'w1', 'label': 'test'}, 'label', 'test', False),
        ]
        for layer, record, field, expected, usable in cases:
            with self.subTest(layer=layer, field=field):
                handoff, companion = interview_fixture(False)
                note = companion['evidence_notes'][0]
                companion['evidence_notes'] = [note]
                raw = note['evidence'][0]
                raw.update(layer=layer, record=record)
                note.update(coverage='witnessed', required_inputs=[
                    dict(name='check', detail='Compare the native evidence field.', status='witnessed',
                         evidence_ids=[raw['id']], match_result='matched',
                         match=dict(evidence_id=raw['id'], field=field, equals=expected))])
                outcome = k.interview_input(companion, handoff['domain'])
                self.assertEqual('a' in outcome['answers'], usable)
                self.assertEqual(bool(outcome['issues']), not usable)

    def test_incomplete_selections_remain_visible_but_cannot_ground_derived_claim(self):
        target, original = interview_fixture(True)
        for problem in ('coverage', 'field', 'null', 'target', 'pin', 'example', 'unknown-kind', 'unknown-status'):
            with self.subTest(problem=problem):
                companion = deepcopy(original)
                note = companion['evidence_notes'][0]
                if problem == 'coverage':
                    note['coverage'] = 'partial'
                elif problem == 'field':
                    note['required_inputs'][0]['match']['equals'] = False  # exit code 0 is not false
                elif problem == 'null':
                    note['required_inputs'][0]['match'].update(field='not-there', equals=None)
                elif problem == 'target':
                    note['target_domain'] = 'another domain'
                elif problem == 'pin':
                    for n in companion['evidence_notes']:
                        n['evidence'][0]['origin'] = dict(n['evidence'][0]['origin'], revision=999)
                elif problem == 'example':
                    for n in companion['evidence_notes']:
                        n['evidence'][0]['artifact'] = {'example': True}
                elif problem == 'unknown-kind':
                    for n in companion['evidence_notes']:
                        n['evidence'][0]['kind'] = 'unknown'
                else:
                    note['required_inputs'][0]['status'] = 'unassessed'
                result = k.interview_input(companion, target['domain'])
                self.assertEqual(result['companion'], companion)
                self.assertEqual(result['answers'], {})
                self.assertEqual([i['note_id'] for i in result['issues']], ['a', 'q'])
        with self.assertRaisesRegex(ValueError, 'target does not match'):
            k.interview_input(original, 'Unrelated target')
        original['evidence_notes'][0]['selection'].pop()
        with self.assertRaisesRegex(ValueError, 'selected IDs'):
            k.interview_input(original, target['domain'])

    async def test_pipeline_then_refinement_in_another_workspace(self):
        from amplifier_recipe_runner.engine import StepEngine, load_program
        n = node('checkout')
        model = {'unified_model': {'nodes': [n], 'edges': []}, 'divergence_register': []}
        audit = {'audited_ids': ['checkout'], 'quarantine_entries': []}
        fail_audit = dict(audit, quarantine_entries=[{'element_id': 'checkout', 'element_type': 'node',
                                                       'element': n, 'failure_reason': 'Needs review.'}])
        replies = {'read-discovery': {'domain_name': 'library', 'evidence_pool': [SOURCE]},
                   'verify-discovery': audit, 'deep-research': {'evidence_pool': [SOURCE]},
                   'prescriptive-modeling': model['unified_model'], 'diagnostic-modeling': model['unified_model'],
                   'verify-modeling': {'violations': []}, 'correct-prescriptive': model['unified_model'],
                   'correct-diagnostic': model['unified_model'], 'verify-modeling-pass2': audit,
                   'initial-reconciliation': {'convergence_summary': 'agreement', 'divergence_register': []},
                   'reconcile-final': model, 'verify-reconciliation': fail_audit,
                   'fitness-testing': {'overall_verdict': 'WARN'}, 'gather-evidence': {'evidence_pool': [SOURCE]},
                   'propose-remediation': model, 'verify-refined': {'violations': []},
                   'correct-remediation': model, 'verify-refined-pass2': audit}

        async def invoke(step, instruction, context):
            return json.dumps(replies[step.id])

        with TemporaryDirectory() as temp:
            work = Path(temp).resolve()
            discovery = work / 'discovery'
            discovery.mkdir()
            (discovery / 'domain-context.yaml').write_text('domain: library')
            for name, gates in [('knowledge-pipeline', {'domain-review': '', 'dual-modeling': 'none', 'reconciliation': 'accept'}),
                                ('grounding-refinement', {'load-and-present': '[{"qr_id":"QR-001","action":"supply","value":"Library policy: Checkout opens the loan."}]', 're-verification': 'accept'})]:
                seen = []

                async def approve(request):
                    seen.append(request.stage)
                    if request.stage == 'reconciliation':
                        self.assertFalse((discovery / 'sst-model.yaml').exists())
                    if request.stage == 're-verification':
                        self.assertEqual(k.load(discovery / 'sst-model.yaml')['unified_model']['nodes'], [])
                    return SimpleNamespace(approved=True, message=gates[request.stage])

                path = ROOT / 'recipes' / (name + '.yaml')
                program = load_program(path)
                engine = StepEngine(program, invoke_agent=invoke, workspace=work, run_id='fixture', recipe_path=path, approval_callback=approve)
                result = await engine.execute(dict(program.context, recipe={'path': str(path)}))
                self.assertEqual(result.status, 'succeeded', f'{result.completed_steps}: {result.error}')
                self.assertEqual(seen, list(gates))
                output = k.load(discovery / 'sst-model.yaml')
                register = k.load(discovery / 'quarantine-register.yaml')
                refined = name == 'grounding-refinement'
                self.assertEqual(output['unified_model']['nodes'], [n] if refined else [])
                self.assertEqual(register[0]['status'], 'resolved' if refined else 'quarantined')
                self.assertEqual((discovery / 'sst-model.dot').read_text(), output['verified_dot'])

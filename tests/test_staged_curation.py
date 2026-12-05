"""Behavioral checks for the staged recipes. Model responses and approvals are fixtures.

Run from the checkout: python -B -m unittest discover -s tests -v
The runner-level test needs amplifier-recipe-runner (already in an Amplifier Recipes host).
"""
import json
from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest

from scripts import knowledge_recipe as k

ROOT = Path(__file__).resolve().parents[1]
SOURCE = {'type': 'policy', 'ref': 'library-policy', 'quote': 'Checkout opens the loan.'}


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

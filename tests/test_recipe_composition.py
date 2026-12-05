"""Resolve every recipe against the checkout, without a model, network or host bundle."""
from dataclasses import replace
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

import yaml
from amplifier_foundation import BundleRegistry
from amplifier_recipe_runner.manifest import parse_manifest
from amplifier_recipe_runner.planner import plan
from amplifier_recipe_runner.resolver import FoundationResolver

ROOT = Path(__file__).resolve().parents[1]
ROSTER = 'behaviors/sst-agents.yaml'


class RecipeCompositionTests(unittest.IsolatedAsyncioTestCase):
    async def test_all_plans_use_standalone_domain_agents(self):
        with TemporaryDirectory() as home:
            registry = BundleRegistry(home=Path(home), strict=True, persist=False, read_persisted=False)
            resolver = FoundationResolver(registry=registry)
            roster = await registry.load(str(ROOT / ROSTER))
            self.assertFalse(roster.includes or roster.tools or roster.hooks or roster.providers)
            self.assertEqual(set(roster.agents), {'knowledge-designer:' + p.stem for p in (ROOT / 'agents').glob('*.md')})
            for recipe in sorted((ROOT / 'recipes').glob('*.yaml')):
                with self.subTest(recipe=recipe.name):
                    manifest = parse_manifest(yaml.safe_load(recipe.read_text()))
                    dependency, = manifest.dependencies
                    self.assertEqual(dependency.source.partition('#subdirectory=')[2], ROSTER)
                    manifest = replace(manifest, dependencies=(replace(dependency, source=str(ROOT / ROSTER)),))
                    resolved = await plan(manifest, resolver, recipe=recipe, workspace=Path(home))
                    self.assertTrue(resolved.step_ids)
                    self.assertTrue(resolved.agents)
                    for agent, provenance in resolved.agents.items():
                        self.assertEqual(Path(provenance.local_path), ROOT / 'agents' / (agent.split(':')[1] + '.md'))

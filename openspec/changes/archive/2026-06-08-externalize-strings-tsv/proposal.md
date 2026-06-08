## Why

The Sauce Expert System currently embeds ~150 human-readable strings (question texts, hints, causal step descriptions, fix details) as Prolog facts scattered across domain modules. As the system scales to 500+ strings across additional domains, this approach becomes brittle: Prolog syntax is a barrier for non-technical content editors, string data is mixed with causal logic in the same files, and there is no validation that every `question_implication/3` references an existing `question_text/2`. We need a clean separation between knowledge logic and human-readable content.

## What Changes

- Extract all human-readable strings from domain modules (`kb/emulsions.pl`, `kb/dairy.pl`, `kb/starch.pl`, `kb/reduction.pl`, `kb/cooling.pl`) and `kb/fixes.pl` into tab-separated value (TSV) files under `data/`
- Create a `data/string_loader.pl` module that loads TSV files at startup, asserts them as dynamic Prolog facts, and validates referential integrity (strict — throws on missing references or duplicates)
- Strip string facts from domain modules, leaving only causal logic, hypothesis definitions, implication tables, and observation mappings
- Update `load.pl` to consult the string loader before domain modules
- Add startup validation that ensures every `question_implication/3` references a loaded question text, every `step/4` from/to node is declared in `symptom/2` or hypothesis facts, and no duplicate question IDs exist across domains
- Update or create tests to verify loader behavior and validation rules

## Capabilities

### New Capabilities
- `string-loader`: Loads TSV files into dynamic Prolog facts at startup, validates referential integrity between logic and content, and provides a clean API for the inference engine to access human-readable strings.

### Modified Capabilities
- `knowledge-base`: Requirement change — human-readable string facts (`question_text/2`, `question_hint/2`, `step/4` descriptions, `fix_detail/3`, `procedural_fix/3`) SHALL be loaded from external TSV files instead of hardcoded Prolog facts. Domain modules SHALL contain only causal logic and structural atoms.
- `inference-engine`: Requirement change — the engine SHALL access strings via the string loader's dynamic facts rather than directly from domain modules. No behavioral change in question selection, explanation building, or fix inference.

## Impact

- `kb/` domain modules: string facts removed; logic preserved
- `kb/fixes.pl`: `fix_detail/3` and `procedural_fix/3` strings removed; logic preserved
- `data/` (new directory): `questions.tsv`, `steps.tsv`, `fix_details.tsv`, `procedural_fixes.tsv`
- `data/string_loader.pl` (new module): TSV parsing, validation, dynamic assertions
- `load.pl`: add string loader consultation
- `test/`: new or updated tests for loader and validation
- No impact on HTTP API schema, frontend, or user-facing behavior

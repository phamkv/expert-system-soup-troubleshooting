## Why

P2 delivered full domain coverage but exposed three architectural flaws: (1) the explanation chain dumps ALL `step/4` facts from ALL domains instead of walking only the diagnosed causal path, making the discovery view a confusing 25-step dump; (2) `fixes.pl` uses `compatible_with/2` as an explicit per-pair whitelist, defeating the project's core promise of "knowledge discovery from first principles" — adding a new emulsifier to `ingredients.pl` won't surface as a fix unless someone also hardcodes a `compatible_with/2` fact; (3) fixes are keyed to coarse problem types via `diagnosis_problem/2` (many-to-one), so all hypotheses within a category get identical suggestions — answering 3-4 diagnostic questions yields no more actionable detail than the category tile alone.

## What Changes

- **Explanation chain filtering**: Wire `format_diagnosis/2` and `get_explanation/2` through `build_explanation/3` in `explain.pl`, which already walks the causal path from symptom to root cause via transitive closure. Only domain-relevant steps appear in the discovery view.
- **Property-based fix inference**: Replace `compatible_with/2` whitelist with rule-based compatibility derived from ingredient properties, contraindications, and session context. Any ingredient whose derived properties match a problem's `needs_property` requirements and pass contraindication checks is automatically a candidate fix — no per-pair wiring needed.
- **Diagnosis-specific fix suggestions**: Key `fix_detail/3` and `procedural_fix/3` to the specific diagnosis (hypothesis) instead of the coarse problem type, so different root causes within the same category get tailored advice. Remove the `diagnosis_problem/2` indirection layer; `can_fix/2` accepts diagnosis atoms directly.
- **BREAKING**: `diagnosis_problem/2` removed from all domain modules. `compatible_with/2` replaced by `contraindicated/2` rules. `can_fix/2` signature changes to accept a diagnosis atom (not problem type).

## Capabilities

### New Capabilities
- `explanation-engine`: Walks the diagnosed causal chain from symptom to root cause, filtering `step/4` to only the relevant path. Replaces the current global `findall` over all domain steps.
- `fix-inference`: Property-based ingredient discovery that derives fix candidates from composition + contraindication rules instead of explicit per-pair whitelists. Any ingredient matching `needs_property` and passing contraindication checks is auto-discovered.

### Modified Capabilities
- `knowledge-base`: Remove `compatible_with/2` whitelist; add `contraindicated/2` rules; remove `diagnosis_problem/2`; re-key `fix_detail/3` and `needs_property/2` to diagnosis atoms instead of problem types
- `spa-frontend`: Discovery view renders only the diagnosed causal chain (filtered steps) instead of all 25 steps; fix suggestions are diagnosis-specific
- `inference-engine`: `format_diagnosis/2` uses `build_explanation/3` instead of raw `findall`; `can_fix/2` accepts diagnosis atoms directly

## Impact

- **kb/fixes.pl**: Major rewrite — remove `compatible_with/2` (18 facts), add `contraindicated/2` rules, remove `diagnosis_problem/2` indirection, re-key all `needs_property/2` and `fix_detail/3` entries
- **kb/emulsions.pl, dairy.pl, starch.pl, reduction.pl, cooling.pl**: Remove `diagnosis_problem/2` exports and facts from all domain modules
- **engine/explain.pl**: Already has `build_explanation/3` — needs to be made the primary path; update to accept symptom from `symptom/2`
- **engine/consult.pl**: `format_diagnosis/2` rewrite to use `build_explanation/3`; remove `diagnosis_problem/2` bridge
- **engine/diagnose.pl**: Remove `diagnosis_problem/2` dispatch
- **ui/index.html**: Minor — already renders `explanation` array; just fewer steps now
- **test/**: Update all tests referencing `diagnosis_problem/2`, `compatible_with/2`; add explanation-chain filtering tests; add property-based fix discovery tests
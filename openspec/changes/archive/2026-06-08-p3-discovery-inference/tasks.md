## 1. Explanation Chain Filtering

- [x] 1.1 Add `symptom/2` dispatch to `engine/explain.pl` — dispatch across all domain modules `(emulsions:symptom/2 ; dairy:symptom/2 ; starch:symptom/2 ; reduction:symptom/2 ; cooling:symptom/2)`
- [x] 1.2 Fix `format_diagnosis/2` in `engine/consult.pl` — replace `findall` over `explain:step/4` with call to `explain:build_explanation(Symptom, Diagnosis, Steps)`, looking up symptom via `explain:symptom(Symptom, Diagnosis)`
- [x] 1.3 Fix `get_explanation/2` in `engine/consult.pl` — same fix: use `build_explanation/3` instead of raw `findall`
- [x] 1.4 Map `build_explanation/3` step terms to JSON format matching `[json([from=F,to=T,summary=S,detail=D])]`
- [x] 1.5 Write test: explanation chain for emulsion diagnosis contains only emulsion steps (3-5, not 25)
- [x] 1.6 Write test: explanation chain for cooling diagnosis contains only cooling steps
- [x] 1.7 Write test: steps in explanation chain are connected (S1.to = S2.from)

## 2. Contraindication Rules & Property-Based Fix Inference

- [x] 2.1 Derive `heat_stable_emulsifier/1` rule in `kb/core.pl`
- [x] 2.2 Add `needs_property/2` entries keyed to diagnosis atoms in `kb/fixes.pl`
- [x] 2.3 Define `contraindicated/2` rules in `kb/fixes.pl`
- [x] 2.4 Rewrite `can_fix/2` rule in `kb/fixes.pl`
- [x] 2.5 Remove `compatible_with/2` facts from `kb/fixes.pl`
- [x] 2.6 Remove `already_acidic_context/0` rule from `kb/fixes.pl`
- [x] 2.7 Write test: `can_fix(wrong_addition_order, mustard)` succeeds
- [x] 2.8 Write test: `can_fix(protein_denaturation, egg_yolk)` fails
- [x] 2.9 Write test: `can_fix(protein_denaturation, mustard)` succeeds
- [x] 2.10 Write test: `contraindicated(lemon_juice, casein_coagulation_acid)` succeeds
- [x] 2.11 Write test: `contraindicated(butter, fat_ratio_imbalance)` succeeds
- [x] 2.12 Write test: can_fix derives from properties not whitelist

## 3. Diagnosis-Keyed Fix Details & Procedural Fixes

- [x] 3.1 Migrate all `needs_property(ProblemType, Property)` facts to `needs_property(Diagnosis, Property)` per hypothesis
- [x] 3.2 Migrate all `fix_detail(Ingredient, ProblemType, Detail)` facts to `fix_detail(Ingredient, Diagnosis, Detail)` per hypothesis
- [x] 3.3 Ensure all `procedural_fix/3` facts use diagnosis atoms (not problem types)
- [x] 3.4 Write `has_derived_property/2` entry for `heat_stable_emulsifier` in `kb/fixes.pl`
- [x] 3.5 Write test: `fix_detail(mustard, wrong_addition_order, _)` returns different text than `fix_detail(mustard, protein_denaturation, _)`
- [x] 3.6 Write test: `procedural_fix(over_reduction_scorching, _, _)` succeeds

## 4. Remove diagnosis_problem/2 Indirection

- [x] 4.1 Remove `diagnosis_problem/2` facts from `kb/emulsions.pl`
- [x] 4.2 Remove `diagnosis_problem/2` facts from `kb/dairy.pl`
- [x] 4.3 Remove `diagnosis_problem/2` facts from `kb/starch.pl`
- [x] 4.4 Remove `diagnosis_problem/2` facts from `kb/reduction.pl`
- [x] 4.5 Remove `diagnosis_problem/2` facts from `kb/cooling.pl`
- [x] 4.6 Remove `diagnosis_problem/2` export and dispatch from `engine/diagnose.pl`
- [x] 4.7 Update `format_diagnosis/2` in `engine/consult.pl` — call `can_fix(Diagnosis, Ingredient)` directly
- [x] 4.8 Update `get_fixes/2` in `engine/explain.pl` — call `can_fix(Diagnosis, Ingredient)` directly
- [x] 4.9 Remove `diagnosis_problem/2` from all domain module export lists
- [x] 4.10 Update all tests referencing `diagnosis_problem/2` to use diagnosis atoms directly

## 5. Test Suite Updates

- [x] 5.1 Update `test/test_derivation.pl` — remove `compatible_with` tests, add contraindication tests, update `can_fix` tests to use diagnosis atoms
- [x] 5.2 Update `test/test_emulsions.pl` — remove `diagnosis_problem` references, verify fix suggestions differ between emulsion diagnoses
- [x] 5.3 Update `test/test_dairy.pl` — remove `diagnosis_problem` references
- [x] 5.4 Update `test/test_starch.pl` — remove `diagnosis_problem` references
- [x] 5.5 Update `test/test_reduction.pl` — remove `diagnosis_problem` references, ensure `procedural_fix` uses diagnosis atoms
- [x] 5.6 Update `test/test_cooling.pl` — remove `diagnosis_problem` references
- [x] 5.7 Update `test/test_consultation_paths.pl` — verify explanation chains are filtered (fewer steps), fix suggestions are diagnosis-specific
- [x] 5.8 Update `test/test_edge_cases.pl` — remove any `diagnosis_problem` references
- [x] 5.9 Add test file `test/test_explanation.pl` — explanation chain filtering tests per domain
- [x] 5.10 Add test file `test/test_fix_inference.pl` — contraindication and property-based discovery tests
- [x] 5.11 Run full test suite and fix any import errors from removed predicates
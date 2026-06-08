## 1. Knowledge Base Extensions

- [x] 1.1 Add new composition facts to `kb/ingredients.pl`
- [x] 1.2 Add `coagulator/1` derived property rule to `kb/core.pl`
- [x] 1.3 Add `needs_property/2` entries to `kb/fixes.pl` for curdled dairy, lumpy sauce, and separation after cooling
- [x] 1.4 Add `compatible_with/2` entries to `kb/fixes.pl` for new problem types
- [x] 1.5 Add `fix_detail/3` entries to `kb/fixes.pl` for new problem types
- [x] 1.6 Add `procedural_fix/3` facts to `kb/fixes.pl` for over-reduction and under-reduction

## 2. Dairy Domain Module

- [x] 2.1 Create `kb/dairy.pl` with module declaration, exports, and imports
- [x] 2.2 Add causal mechanism rules
- [x] 2.3 Add `symptom/2` facts
- [x] 2.4 Add `dairy_hypothesis/1` facts
- [x] 2.5 Add `question_implication/3` table
- [x] 2.6 Add `question_text/2` and `question_hint/2`
- [x] 2.7 Add `step/4` explanation annotations
- [x] 2.8 Add `observed_answer/2` mappings

## 3. Starch Domain Module

- [x] 3.1 Create `kb/starch.pl`
- [x] 3.2 Add causal rules
- [x] 3.3 Add `symptom/2` facts
- [x] 3.4 Add `starch_hypothesis/1` facts
- [x] 3.5 Add `question_implication/3` table
- [x] 3.6 Add `question_text/2` and `question_hint/2`
- [x] 3.7 Add `step/4` explanation annotations
- [x] 3.8 Add `observed_answer/2` mappings

## 4. Reduction Domain Module

- [x] 4.1 Create `kb/reduction.pl`
- [x] 4.2 Add `symptom/2` facts
- [x] 4.3 Add `reduction_hypothesis/1` facts
- [x] 4.4 Add `question_implication/3` table
- [x] 4.5 Add `question_text/2` and `question_hint/2`
- [x] 4.6 Add `step/4` explanation annotations
- [x] 4.7 Add `observed_answer/2` mappings

## 5. Cooling Domain Module

- [x] 5.1 Create `kb/cooling.pl`
- [x] 5.2 Add causal rules
- [x] 5.3 Add `symptom/2` facts
- [x] 5.4 Add `cooling_hypothesis/1` facts
- [x] 5.5 Add `question_implication/3` table
- [x] 5.6 Add `question_text/2` and `question_hint/2`
- [x] 5.7 Add `step/4` explanation annotations
- [x] 5.8 Add `observed_answer/2` mappings

## 6. Inference Engine Updates

- [x] 6.1 Add `current_category/1` dynamic predicate to `server/session.pl`
- [x] 6.2 Update `engine/diagnose.pl` to scope `possible_hypothesis/1` by `current_category/1`
- [x] 6.3 Update `engine/consult.pl` to accept new categories and assert `current_category/1`
- [x] 6.4 Update `engine/consult.pl` `format_diagnosis/2` to include `procedural_fix/3` data
- [x] 6.5 Update `engine/explain.pl` `get_fixes/2` to also return procedural fixes
- [x] 6.6 Update `load.pl` to load new domain modules

## 7. Frontend Updates

- [x] 7.1 Update landing page in `ui/index.html` to show all six category tiles
- [x] 7.2 Update `server/api.pl` `start_handler` to accept new category values
- [x] 7.3 Update frontend diagnosis display to show "What to do" section for procedural fixes

## 8. Tests

- [x] 8.1 Create `test/test_dairy.pl`
- [x] 8.2 Create `test/test_starch.pl`
- [x] 8.3 Create `test/test_reduction.pl`
- [x] 8.4 Create `test/test_cooling.pl`
- [x] 8.5 Update `test/test_derivation.pl` with tests for new derived properties
- [x] 8.6 Update `test/test_consultation_paths.pl` with domain-scoped consultation paths
- [x] 8.7 Add test for "unsure" category starting with cross-domain hypothesis space
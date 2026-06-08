## 1. Fix Starch Question Implication Table

- [x] 1.1 Update `question_implication(q_cooked_very_long, no, ...)` in `kb/starch.pl` to include `wrong_starch_type`

## 2. Strengthen Candidate Question Filter

- [x] 2.1 Update `candidate_question/2` in `engine/question.pl` to require full hypothesis coverage (union of yes+no branches includes all live hypotheses)

## 3. Add Starch Consultation Path Tests

- [x] 3.1 Add `drive_to_target(starch, undercooked_starch, Q)` test
- [x] 3.2 Add `drive_to_target(starch, starch_overcooked, Q)` test  
- [x] 3.3 Add `drive_to_target(starch, wrong_starch_type, Q)` test
- [x] 3.4 Add `drive_to_target(starch, dry_starch_in_hot_liquid, Q)` test (regression guard)

## 4. Verify

- [x] 4.1 Run full test suite (`swipl -g "consult(load),load_tests,run_tests" -t halt`) and confirm all tests pass

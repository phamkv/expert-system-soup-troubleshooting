## 1. Dairy domain: add simmer question and fix implications

- [x] 1.1 Add `q_simmered_long_enough` to `data/questions.tsv` with question text and hint.
- [x] 1.2 Add `question_implication(q_simmered_long_enough, yes, [low_fat_content]).` and `no` branch to `[inadequate_reduction]` in `kb/dairy.pl`.
- [x] 1.3 Add `observed_answer(q_simmered_long_enough, yes/no)` mapping to `observed(simmered_enough, yes/no)` in `kb/dairy.pl`.
- [x] 1.4 Add `question_to_observation(q_simmered_long_enough, ...)` clause in `engine/consult.pl`.
- [x] 1.5 (already satisfied) implications already include `excess_fat_content` and `low_fat_content`

## 2. Engine guard against zero-survivor branches

- [x] 2.1 In `engine/question.pl`, update `candidate_question/2` to reject questions where `intersection(LiveHypotheses, Implied)` is empty for either `yes` or `no` branch (exception for empty implication list).
- [x] 2.2 In `engine/diagnose.pl`, add `live_hypotheses_empty/0` helper.
- [x] 2.3 In `engine/consult.pl`, update `process_answer/3` to return `json([complete=false, status=unsure])` on empty/no-safe-question.

## 3. Tests

- [x] 3.1 Add reachability tests in `test/test_dairy.pl`: one test per dairy hypothesis (`casein_coagulation_heat`, `casein_coagulation_acid`, `inadequate_reduction`, `excess_fat_content`, `low_fat_content`) that simulates the answer path and asserts the final diagnosis.
- [x] 3.2 Add guard test in `test/test_consultation_paths.pl`: simulate empty-live path, assert `unsure` response.
- [x] 3.3 Run full test suite (`swipl -q -f load.pl -g run_tests, halt.`) — all pass.

## 4. Documentation sync

- [x] 4.1 Implementation matches delta specs — no deviation to sync.
- [x] 4.2 All delta specs accurate, no changes needed.

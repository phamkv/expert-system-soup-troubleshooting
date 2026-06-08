## Why

The starch domain's consultation path contains a bug where `wrong_starch_type` can never be diagnosed. After answering "no" to `q_sauce_is_lumpy`, the entropy-based question selector picks `q_cooked_very_long`, whose "no" branch only covers `undercooked_starch` — leaving `wrong_starch_type` uncovered. Because no remaining question covers that remaining hypothesis, it gets silently eliminated, causing misdiagnosis. Zero existing tests exercise starch consultation paths to `wrong_starch_type`, `undercooked_starch`, or `starch_overcooked`, so this has gone undetected.

## What Changes

- **Fix `kb/starch.pl`:** Update `q_cooked_very_long, no` implication to include `wrong_starch_type`.
- **Fix `engine/question.pl`:** Strengthen `candidate_question/2` filter — reject questions where the union of yes/no branches does not cover every live hypothesis.
- **Add tests:** `test_consultation_paths.pl` gets paths for all 5 starch hypotheses (2 currently missing, 1 unreachable).

## Capabilities

### Modified Capabilities
- `inference-engine`: `candidate_question/2` coverage requirement changes to guarantee no live hypothesis is dropped by an unasked question.

## Impact

- `kb/starch.pl`: question implication table change (1 clause)
- `engine/question.pl`: candidate filter change (1 predicate)
- `test/test_consultation_paths.pl`: 4 new test cases

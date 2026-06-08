## Why

The dairy domain's question-implication table contains dead branches that make the `inadequate_reduction` hypothesis unreachable. After `grainy=no, greasy=no`, the live hypothesis set becomes `[inadequate_reduction, low_fat_content]`, but no existing question can split these two. The engine falls into a trap: it asks `q_added_acid` or `q_heated_above_simmer` (questions whose answers eliminate 0 survivors for one branch), and if the user answers in the wrong direction the live set becomes empty — producing no diagnosis and no further question. This is a flow bug. Additionally, the engine lacks a guard against the empty-live state, so a similar trap could affect other domains.

## What Changes

1. **Add a new dairy question** `q_simmered_long_enough` to split `inadequate_reduction` vs `low_fat_content` after grainy=no, greasy=no. Update implication tables, observations, and TSV data.
2. **Update `data/questions.tsv`** and `engine/consult.pl` to register the new question.
3. **Add an empty-live guard** in `engine/diagnose.pl` and `engine/question.pl`: if every remaining question has a zero-survivor branch for the current live set, short-circuit to `unsure` instead of asking a trap question.
4. **Add behavioral tests** verifying every dairy hypothesis is reachable via some answer path.

## Capabilities

### New Capabilities
<!-- None -->

### Modified Capabilities
- `dairy-domain`: Add new question `q_simmered_long_enough` and update implication tables to make `inadequate_reduction` reachable.
- `inference-engine`: Add guard against empty hypothesis sets (zero-survivor branches) during consultation.

## Impact

- `kb/dairy.pl` — new question implication facts, observation mapping.
- `data/questions.tsv` — new row.
- `engine/consult.pl` — new `question_to_observation` clause.
- `engine/diagnose.pl` — guard for empty live sets.
- `engine/question.pl` — filter zero-survivor-branch candidates.
- `test/test_dairy.pl` — new reachability tests.
- `test/test_diagnose.pl` — new guard tests (or expand existing).

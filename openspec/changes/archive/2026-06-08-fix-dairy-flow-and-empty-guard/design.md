## Context

The dairy domain currently has 5 hypotheses (`casein_coagulation_heat`, `casein_coagulation_acid`, `inadequate_reduction`, `excess_fat_content`, `low_fat_content`) but only 4 existing questions (`q_tastes_grainy`, `q_added_acid`, `q_heated_above_simmer`, `q_sauce_is_greasy`) plus a fat-axis question (`q_used_high_fat_dairy`). After `grainy=no, greasy=no`, the live set becomes `[inadequate_reduction, low_fat_content]`. None of the existing questions covers `inadequate_reduction` in a way that splits it from `low_fat_content`. `q_used_high_fat_dairy` covers `[excess_fat_content, low_fat_content]` — `inadequate_reduction` is outside its union, so it is not a candidate. The engine then asks `q_added_acid` or `q_heated_above_simmer`, which have zero-survivor branches for this live set, creating a trap: one answer path empties the live set completely, the other leaves it unchanged.

## Goals / Non-Goals

**Goals:**
- Make `inadequate_reduction` reachable via a valid question path in dairy consultations.
- Prevent the engine from asking questions that would eliminate all remaining hypotheses.
- Add tests proving every dairy hypothesis is reachable from some answer sequence.

**Non-Goals:**
- Adding new hypotheses, removing existing ones, or changing the `unsure` category behavior.
- Changing the entropy-based scoring algorithm.
- Changing any non-dairy domain modules.

## Decisions

**1. Add `q_simmered_long_enough` rather than restructure the hypothesis set.**
- Rationale: `inadequate_reduction` (thin because not simmered) and `low_fat_content` (thin despite simmering) are clinically distinct. A single yes/no question about simmering duration cleanly separates them. This is minimal change vs. moving `inadequate_reduction` to the reduction domain, which would break the category-to-symptom mapping.
- Alternative B considered: Move `inadequate_reduction` to reduction domain. Rejected because the user selects a category based on what they observe; a thin dairy sauce is currently a dairy symptom, and category selection logic would need rework.

**2. Update `q_tastes_grainy=no` implications to include all non-grainy hypotheses, and let downstream questions split them.**
- Rationale: Keeping `grainy=no` as `[inadequate_reduction, excess_fat_content, low_fat_content]` preserves the decision tree shape. `greasy` splits out `excess_fat_content`; the new `simmered` question splits `inadequate_reduction` from `low_fat_content`. This mirrors how other domains structure their trees.

**3. Guard: skip questions with zero-survivor branches instead of changing entropy math.**
- Rationale: Entropy already handles equal splits well. The bug is that a question with `branch_count=0` is still scored (it contributes nothing to entropy, but the engine asks it anyway because no better question exists). By filtering out candidates where any branch has 0 survivors, `best_question` naturally fails when no safe question exists, allowing the caller to detect an `unsure` state.
- Alternative considered: Add a post-ask check that backtracks if live set becomes empty. Rejected because it feels like a band-aid; the user would get one useless question before the engine "realizes" it errored.

**4. Return `unsure` JSON when live set empties or no safe question exists.**
- Rationale: The API currently returns `json([complete=true, ...])` for diagnosis or `json([question_id=...])` for next question. If neither branch succeeds, `process_answer/3` leaves `Response` unbound. A structured `unsure` response lets the frontend handle it gracefully.

## Risks / Trade-offs

- **[Risk]** Adding a new question shifts the entropy scores; some existing test expectations about "best question with two hypotheses" may need updating if the test used the old dairy live set.
  → **Mitigation**: The new test is additive; existing tests that don't hardcode exact question IDs for dairy should pass. Review `test_dairy.pl` and `test_question.pl` after implementation.
- **[Risk]** Other domains may still have latent zero-survivor traps that weren't noticed.
  → **Mitigation**: The guard is global in `question.pl` and `diagnose.pl`; it protects all domains. Run full test suite to verify.
- **[Risk]** `q_simmered_long_enough` loaded from `data/questions.tsv` but also needs `question_implication` in `kb/dairy.pl` — two sources of truth.
  → **Mitigation**: This follows the established pattern (TSV for text/hint, PL for logic). Keep consistent.

## Migration Plan

No migration needed. This is a logic fix within the existing engine. Existing consultations in progress do not persist server-side (state is per-request), so no data migration.

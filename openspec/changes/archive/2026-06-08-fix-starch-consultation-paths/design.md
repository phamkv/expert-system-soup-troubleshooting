## Context

Starch domain has 5 hypotheses: `dry_starch_in_hot_liquid`, `insufficient_stirring`, `undercooked_starch`, `starch_overcooked`, `wrong_starch_type`. After answering "no" to `q_sauce_is_lumpy`, 3 hypotheses remain: `{undercooked_starch, starch_overcooked, wrong_starch_type}`.

Current implications table:
- `q_cooked_very_long, yes` → `[starch_overcooked]`
- `q_cooked_very_long, no` → `[undercooked_starch]`

This question's branches together only cover 2 of 3 live hypotheses. `wrong_starch_type` is excluded. The entropy-based selector still picks this question because it computes `entropy([1, 1], 3)` = 0.732 (using Count/Total where Total=3), but the formula implicitly treats `wrong_starch_type` as eliminated — which it isn't. After any answer to `q_cooked_very_long`, the uncovered hypothesis gets silently ruled out by `ruled_out/1`, leading to misdiagnosis.

## Goals / Non-Goals

**Goals:**
- Fix starch implication table so `wrong_starch_type` is always covered by some remaining question
- Strengthen `candidate_question/2` filter to reject questions that omit live hypotheses  
- Add consultation path tests for all 5 starch hypotheses

**Non-Goals:**
- Rewrite entropy algorithm or change any other domain
- Modify `best_question/1` scoring logic (it's correct; the filter is wrong)
- Add consultation path tests for non-starch domains

## Decisions

### Fix both implication table AND candidate filter

Two root causes exist:
1. **Defective implication** — `q_cooked_very_long` omits `wrong_starch_type`
2. **Insufficient filter** — `candidate_question/2` accepts questions with incomplete coverage

We fix both. If only fixed (1), adding future questions with similar implication defects would silently break paths again. Filtering (2) makes the bug class impossible.

### Filter check: union covers live set

`candidate_question(Q, LiveHypotheses)` currently checks:
```prolog
intersection(LiveHypotheses, ImpliedHypotheses, SurvivorSet), SurvivorSet \= []
```

We strengthen to require:
```prolog
union(YesHyps, NoHyps, Covered), subset(LiveHypotheses, Covered)
```

This rejects any question whose yes+no branches don't include every live hypothesis. The entropy formula then operates only on valid questions.

### No impact on other domains

Quick check: emulsions (4 questions), dairy (5 questions), reduction (4 questions), cooling (4 questions) — all existing questions have yes+no branches that collectively cover all hypotheses for that domain. The strengthened filter won't reject any current valid questions.

## Risks / Trade-offs

- [Risk] Filter is too strict for edge cases where a hypothesis truly should be eliminated by prior questions — Mitigation: `ruled_out/1` already handles this. Filter only sees hypotheses not yet ruled out.
- [Risk] Entropy change from filtering out the previously selected question could change question order in other domains — Mitigation: as checked above, all other domain questions have full coverage.

## Migration Plan

1. Update `kb/starch.pl` implication table  
2. Add `union/3` + `subset/2` check to `engine/question.pl`
3. Add 4 starch consultation path tests to `test_consultation_paths.pl`
4. Run full suite to confirm no regression
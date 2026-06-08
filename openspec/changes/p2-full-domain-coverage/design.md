## Context

P1 established the full vertical slice for the emulsions domain: a Prolog knowledge base with hypothesis space, question implication tables, explanation steps, and fix derivation; an inference engine with entropy-based question selection and hypothesis ruling; a single-page frontend with category tiles, question wizard, and diagnosis display; and an HTTP API tying it together.

The system was architecturally designed for extensibility. Each domain module follows the same interface contract: `symptom/2`, `question_implication/3`, `question_text/2`, `question_hint/2`, `step/4`, `observed_answer/2`, and domain-specific `_hypothesis/1` facts. The engine (`question.pl`, `diagnose.pl`, `explain.pl`, `consult.pl`) is domain-agnostic — it operates on these predicates without knowing which domain module supplies them. This means adding new domains is primarily a knowledge-authoring task, not an engineering one.

Current state: only `emulsions.pl` populates the hypothesis/question/step space. The landing page shows two tiles ("Broken Emulsion" and "I'm not sure"). The `/start` endpoint only recognizes the `"emulsion"` and `"unsure"` categories.

## Goals / Non-Goals

**Goals:**
- Add four new domain modules (dairy, starch, reduction, cooling) following the exact same interface pattern as `emulsions.pl`
- Extend `fixes.pl` with `needs_property/2`, `compatible_with/2`, and `fix_detail/3` entries for new problem types
- Extend `ingredients.pl` with composition facts needed by new domains
- Extend `core.pl` with derived property rules needed by new domains (e.g., `coagulator/1`)
- Update the SPA landing page to show all six category tiles plus "I'm not sure"
- Update `consult.pl` to route new categories to their domain hypothesis spaces
- Ensure each domain's question flow is self-consistent: every question discriminates among its domain's hypotheses, and every hypothesis can be reached through some question path

**Non-Goals:**
- Multi-user session scoping (deferred to post-delivery per PLAN.md)
- Cross-domain diagnosis (the "unsure" category will continue to start with emulsion questions in P2; proper cross-domain question selection is P3 scope)
- Single-step undo (deferred per PLAN.md)
- Discovery view redesign (P3 scope)
- Changes to the API contract (same JSON structure for all domains)

## Decisions

### D1: Domain module co-location (same pattern as emulsions.pl)

Each new domain module contains its rules, `symptom/2` hypotheses, `question_implication/3` table, `question_text/2`, `question_hint/2`, `step/4` explanations, `observed_answer/2` mappings, and `<domain>_hypothesis/1` facts in a single file. This follows the P1 pattern established by `emulsions.pl` and keeps domain knowledge co-located rather than scattered across multiple files.

**Alternative considered**: Separate files for questions, explanations, and causal rules per domain. Rejected because the P1 pattern works well — each domain is small enough (2-4 hypotheses, 2-4 questions, 4-6 steps) that a single file remains readable and avoids import complexity.

### D2: Category routing in consult.pl

The `/start` endpoint accepts a `category` parameter. Currently only `"emulsion"` and `"unsure"` are handled. P2 adds `"dairy"`, `"starch"`, `"reduction"`, and `"cooling"`. When a valid category is specified, `start_consultation/2` will route to that domain's hypothesis space by asserting a `current_category/1` fact. The `possible_hypothesis/1` predicate (currently backed by `symptom/2`) will be extended to filter by current category using `<domain>_hypothesis/1` facts.

**Alternative considered**: Load/unload domain modules dynamically. Rejected — all modules are always loaded; filtering is done at the hypothesis level, which is simpler and avoids module management complexity.

### D3: "Unsure" category behavior in P2

For P2, the "unsure" category will start with emulsion questions but include all six domains' hypotheses in the live set. The question selector already handles heterogeneous hypothesis sets via `question_implication/3` — questions from any domain that can discriminate among live hypotheses will be candidates. This is a natural extension of the existing entropy-based selector.

**Note**: Full cross-domain question flow with intelligent first-question selection across all domains is a P3 concern. P2's "unsure" mode is functional but not optimally sequenced — it just adds all hypotheses to the pool and lets the entropy selector figure it out.

### D4: Fix derivation extension strategy

New `needs_property/2` entries map each problem type to the property an ingredient must have to fix it:
- `curdled_dairy` → `coagulation_preventer` (or simpler: `acid_neutralizer` / `temperature_stabilizer`)
- `lumpy_sauce` → `starch` (needs proper dispersion)
- `over_reduction` → no fix (irreversible; suggest starting over with tips)
- `under_reduction` → `more_time` (not an ingredient fix; suggest continue simmering)
- `separation_after_cooling` → `emulsifier` (same property as broken emulsion, different compatibility)

Over/under-reduction won't have `can_fix/2` solutions — they're procedural fixes, not ingredient fixes. The system will return a different response type (procedural advice rather than ingredient suggestions) for these diagnoses.

### D5: Hypothesis counts per domain

Following the PLAN.md specification:
- **Dairy**: 3 hypotheses (casein_coagulation_heat, casein_coagulation_acid, inadequate_reduction)
- **Starch**: 3 hypotheses (dry_starch_in_hot_liquid, insufficient_stirring, undercooked_starch)
- **Reduction**: 2 hypotheses (over_reduction, under_reduction)
- **Cooling**: 2 hypotheses (fat_solidification, emulsifier_deactivated)

These match the causal depth described in PLAN.md §2 and provide enough granularity for meaningful question selection.

### D6: Procedural fixes for reduction problems

Reduction problems (over-reduction, under-reduction) don't have ingredient-based fixes. Instead, `fixes.pl` will include a `procedural_fix/3` predicate for these cases: `procedural_fix(Diagnosis, Action, Detail)`. The frontend will display these differently — as "What to do" sections rather than "Ingredients that can help" sections.

## Risks / Trade-offs

- **Cross-domain "unsure" flow is suboptimal** — P2 adds all hypotheses to the pool but doesn't optimize first-question selection across domains. This is acceptable because P3 will add proper cross-domain question flow. → Mitigate by documenting this as known limitation.

- **Reduction domain has no ingredient fixes** — Over/under-reduced sauces can't be fixed by adding ingredients. This is a domain reality, not a design flaw. → Mitigate by adding `procedural_fix/3` for advisory content and updating the frontend to handle both fix types.

- **Test combinatorics grow** — Four new domains × ~3 questions each × test scenarios. → Mitigate by following the P1 test pattern (domain test file per domain, consultation path tests for key scenarios, not exhaustive coverage).
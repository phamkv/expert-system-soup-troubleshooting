## Why

P1 delivered the full vertical slice for emulsions only. The expert system needs all six problem families (dairy, starch-thickened, reduction, and cooling in addition to emulsions) to fulfill its purpose as a sauce troubleshooting tool. Without these domains, users who have curdled dairy sauces, lumpy gravies, over/under-reduced sauces, or separation-after-cooling problems cannot use the system at all.

## What Changes

- **`dairy.pl`** — new domain module with rules, `symptom/2` hypotheses, `question_implication/3` table, `question_text/2`, `question_hint/2`, `step/4` explanations, and `observed_answer/2` mappings for curdled/split dairy sauces
- **`starch.pl`** — new domain module with rules, `symptom/2` hypotheses, `question_implication/3` table, `question_text/2`, `question_hint/2`, `step/4` explanations, and `observed_answer/2` mappings for starch-thickened sauce failures
- **`reduction.pl`** — new domain module with rules, `symptom/2` hypotheses, `question_implication/3` table, `question_text/2`, `question_hint/2`, `step/4` explanations, and `observed_answer/2` mappings for over/under-reduced sauces
- **`cooling.pl`** — new domain module with rules, `symptom/2` hypotheses, `question_implication/3` table, `question_text/2`, `question_hint/2`, `step/4` explanations, and `observed_answer/2` mappings for separation after cooling
- **`fixes.pl`** extension — add `needs_property/2`, `compatible_with/2`, and `fix_detail/3` entries for all new problem types (curdled dairy, lumpy sauce, over/under reduction, separation after cooling)
- **`ingredients.pl`** extension — add composition facts needed by new domains (vinegar for acetic acid, flour for amylose/amylopectin, etc.)
- **`core.pl`** extension — add any new derived property rules needed (e.g., `coagulator/1` for dairy)
- **Landing page update** — extend SPA from 2 tiles (Emulsion + Unsure) to 6 tiles (Emulsion, Dairy, Starch-thickened, Reduced, Cooled + Unsure) with icons and descriptions
- **`consult.pl`** update — handle new category names routing to correct domain modules
- **Test files** — `test_dairy.pl`, `test_starch.pl`, `test_reduction.pl`, `test_cooling.pl`, and extensions to `test_consultation_paths.pl`

## Capabilities

### New Capabilities
- `dairy-domain`: Knowledge base for curdled/split dairy sauces with causal rules, hypotheses, questions, explanations, and fix suggestions
- `starch-domain`: Knowledge base for starch-thickened sauce failures with causal rules, hypotheses, questions, explanations, and fix suggestions
- `reduction-domain`: Knowledge base for over/under-reduced sauces with causal rules, hypotheses, questions, explanations, and fix suggestions
- `cooling-domain`: Knowledge base for separation-after-cooling with causal rules, hypotheses, questions, explanations, and fix suggestions

### Modified Capabilities
- `knowledge-base`: Extend ingredient composition facts, derived property rules, and fix derivation rules to support all four new problem families
- `spa-frontend`: Update landing page to show all six category tiles plus the "I'm not sure" option
- `inference-engine`: Update consultation flow to route new categories to their domain modules

## Impact

- **New files**: `kb/dairy.pl`, `kb/starch.pl`, `kb/reduction.pl`, `kb/cooling.pl`, `test/test_dairy.pl`, `test/test_starch.pl`, `test/test_reduction.pl`, `test/test_cooling.pl`
- **Modified files**: `kb/fixes.pl` (new `needs_property/2` and `compatible_with/2` entries), `kb/ingredients.pl` (new composition facts), `kb/core.pl` (new derived property rules), `engine/consult.pl` (category routing), `ui/index.html` (landing page tiles), `load.pl` (new module loads), `test/test_consultation_paths.pl` (new domain paths)
- **API surface**: No changes — existing `/start`, `/answer`, `/reset`, `/explain` endpoints handle new categories via the same JSON contracts
- **Backward compatibility**: All P1 emulsion functionality preserved; new domains are additive
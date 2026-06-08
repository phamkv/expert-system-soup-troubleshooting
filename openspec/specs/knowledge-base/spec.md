## ADDED Requirements

### Requirement: Base facts for ingredient composition
The knowledge base SHALL define `contains/2` facts mapping ingredients to their chemical components. P2 adds composition facts for ingredients needed by dairy, starch, reduction, and cooling domains: `contains(vinegar, acetic_acid)`, `contains(flour, amylose)`, `contains(flour, amylopectin)`, `contains(cornstarch, amylose)`, `contains(cornstarch, amylopectin)`, `contains(arrowroot, amylose)`, `contains(arrowroot, amylopectin)`, `contains(gelatin, collagen)`, `contains(milk, casein)`, `contains(milk, milk_fat)`.

#### Scenario: Query ingredient composition
- **WHEN** Prolog queries `contains(egg_yolk, X)`
- **THEN** it returns `lecithin` and `albumin` among other components

#### Scenario: Query dairy ingredient composition
- **WHEN** Prolog queries `contains(milk, X)`
- **THEN** it returns `casein` and `milk_fat`

#### Scenario: Query starch ingredient composition
- **WHEN** Prolog queries `contains(flour, X)`
- **THEN** it returns `amylose` and `amylopectin`

### Requirement: Base facts for protein denaturation thresholds
The knowledge base SHALL define `denatures_at/2` facts mapping proteins to their denaturation temperatures in degrees Celsius.

#### Scenario: Query denaturation temperature
- **WHEN** Prolog queries `denatures_at(albumin, T)`
- **THEN** it returns `T = 65`

### Requirement: Derived property rules for emulsifiers
The knowledge base SHALL derive `emulsifier/1` from composition facts: an ingredient is an emulsifier if it contains lecithin or mucilage. This MUST be derived, not hardcoded.

#### Scenario: Mustard is derived as emulsifier
- **WHEN** Prolog queries `emulsifier(mustard)`
- **THEN** it succeeds because `contains(mustard, mucilage)` and the `emulsifier(X) :- contains(X, mucilage)` rule derivates it

#### Scenario: Egg yolk is derived as emulsifier
- **WHEN** Prolog queries `emulsifier(egg_yolk)`
- **THEN** it succeeds because `contains(egg_yolk, lecithin)` and the `emulsifier(X) :- contains(X, lecithin)` rule derivates it

### Requirement: Derived property rules for coagulators
The knowledge base SHALL derive `coagulator/1` from composition facts: an ingredient is a coagulator if it contains a protein that can coagulate (casein, albumin). This MUST be derived, not hardcoded.

#### Scenario: Milk is NOT derived as coagulator (it contains casein which IS a protein that coagulates)
- **WHEN** Prolog queries `coagulator(milk)`
- **THEN** it succeeds because `contains(milk, casein)` and `protein(casein)` and the coagulator rule derives it

### Requirement: Derived property rules for acidity
The knowledge base SHALL derive `acidic/1` from composition: an ingredient is acidic if it contains citric, acetic, or lactic acid.

#### Scenario: Lemon juice is derived as acidic
- **WHEN** Prolog queries `acidic(lemon_juice)`
- **THEN** it succeeds via `contains(lemon_juice, citric_acid)`

### Requirement: Emulsion hypothesis space
The emulsions knowledge module SHALL define `symptom/2` facts mapping observable symptoms to root-cause hypotheses: `protein_denaturation`, `insufficient_emulsifier`, `wrong_addition_order`, `fat_ratio_imbalance`.

#### Scenario: All emulsion hypotheses are enumerated
- **WHEN** Prolog queries `possible_hypothesis(H)` for the emulsion category
- **THEN** it returns all four root-cause hypotheses

### Requirement: Question implication table for emulsions
The emulsions module SHALL define `question_implication/3` facts mapping each question ID, answer (yes/no), and the list of hypotheses consistent with that answer. Every question MUST eliminate at least one hypothesis for each answer.

#### Scenario: Yes to surface oily question
- **WHEN** Prolog queries `question_implication(q_surface_oily, yes, Hypotheses)`
- **THEN** it returns `[protein_denaturation, fat_ratio_imbalance]`

#### Scenario: No to surface oily question
- **WHEN** Prolog queries `question_implication(q_surface_oily, no, Hypotheses)`
- **THEN** it returns `[insufficient_emulsifier, wrong_addition_order]`

### Requirement: Explanation step annotations
The emulsions module SHALL define `step/4` facts providing human-readable summaries and details for each causal transition in the diagnosis chain.

#### Scenario: Step from oily surface to broken emulsion
- **WHEN** Prolog queries `step(oily_surface, broken_emulsion, Summary, Detail)`
- **THEN** it returns a non-empty summary and detail string suitable for display

### Requirement: Causal mechanism rules
The knowledge base SHALL define causal rules (`causes/2`, `denatures/2`, `loses_emulsification/2`) that chain from root causes to symptoms via intermediate states.

#### Scenario: Denaturation causes emulsifier failure
- **WHEN** Prolog queries `loses_emulsification(egg_yolk, 75)` (assuming temp > denaturation threshold)
- **THEN** it succeeds because egg_yolk is an emulsifier and albumin denatures above 65°C

### Requirement: Fix derivation rules
The knowledge base SHALL define `can_fix/2` rules that derive which ingredients can fix a problem from property requirements, not from lookup tables.

#### Scenario: Mustard can fix broken emulsion
- **WHEN** Prolog queries `can_fix(broken_emulsion, mustard)`
- **THEN** it succeeds because `needs_property(broken_emulsion, emulsifier)` and `emulsifier(mustard)` is derived

### Requirement: Property-based fix derivation extended for new problem types
The `fixes.pl` module SHALL define `needs_property/2` entries for curdled dairy, lumpy sauce, and separation after cooling problems, enabling `can_fix/2` to derive ingredient suggestions for these problem types via property reasoning.

#### Scenario: Starch can fix lumpy sauce
- **WHEN** Prolog queries `can_fix(lumpy_sauce, cornstarch)`
- **THEN** it succeeds if `needs_property(lumpy_sauce, starch)` and `starch(cornstarch)` are both true

#### Scenario: Emulsifier can fix separation after cooling
- **WHEN** Prolog queries `can_fix(separation_after_cooling, mustard)`
- **THEN** it succeeds if `needs_property(separation_after_cooling, emulsifier)` and `emulsifier(mustard)` are both true

### Requirement: Procedural fix support
The `fixes.pl` module SHALL define `procedural_fix/3` facts for problems that cannot be fixed by adding ingredients. These provide actionable advice rather than ingredient suggestions.

#### Scenario: Over-reduction has procedural fix
- **WHEN** Prolog queries `procedural_fix(over_reduction, Action, Detail)`
- **THEN** it returns an actionable recommendation like "Start over with fresh ingredients"

#### Scenario: Under-reduction has procedural fix
- **WHEN** Prolog queries `procedural_fix(under_reduction, Action, Detail)`
- **THEN** it returns an actionable recommendation like "Continue simmering to reduce further"

### Requirement: Compatible ingredients for new problem types
The `fixes.pl` module SHALL define `compatible_with/2` facts for ingredient-problem compatibility for curdled dairy, lumpy sauce, and separation after cooling.

#### Scenario: Cream is compatible with lumpy sauce
- **WHEN** Prolog queries `compatible_with(cream, lumpy_sauce)`
- **THEN** it succeeds

#### Scenario: Mustard is compatible with separation after cooling
- **WHEN** Prolog queries `compatible_with(mustard, separation_after_cooling)`
- **THEN** it succeeds

### Requirement: Fix details for new problem types
The `fixes.pl` module SHALL define `fix_detail/3` facts providing human-readable descriptions of why each suggested fix works and how to apply it for curdled dairy, lumpy sauce, and separation after cooling.

#### Scenario: Fix detail for cream fixing lumpy sauce
- **WHEN** Prolog queries `fix_detail(cream, lumpy_sauce, Detail)`
- **THEN** `Detail` is a non-empty string explaining how cream helps fix lumpy sauce

#### Scenario: Fix detail for mustard fixing separation after cooling
- **WHEN** Prolog queries `fix_detail(mustard, separation_after_cooling, Detail)`
- **THEN** `Detail` is a non-empty string explaining how mustard's emulsifying properties help

### Requirement: Property-based substitution rules
The knowledge base SHALL define `can_substitute/2` rules that derive ingredient substitutions transitively from shared key properties.

#### Scenario: Arrowroot substitutes for cornstarch
- **WHEN** Prolog queries `can_substitute(arrowroot, cornstarch)`
- **THEN** it succeeds because both share the `[starch]` key property

### Requirement: Sauce type facts for new categories
The knowledge base SHALL define `sauce_type/2` facts mapping sauce names to their categories, including dairy, starch-thickened, and reduced sauce types already in `core.pl`, plus any additional ones needed for the new domains.

#### Scenario: Cream sauce is categorized as dairy
- **WHEN** Prolog queries `sauce_type(cream_sauce, dairy)`
- **THEN** it succeeds (already exists from P1)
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
The knowledge base SHALL provide `step/4` facts providing human-readable summaries and details for each causal transition in the diagnosis chain. The human-readable text SHALL be loaded from `data/steps.tsv` via the string loader, not hardcoded in domain modules.

#### Scenario: Step from oily surface to broken emulsion
- **WHEN** Prolog queries `step(oily_surface, broken_emulsion, Summary, Detail)`
- **THEN** it returns a non-empty summary and detail string loaded from `data/steps.tsv`

### Requirement: Causal mechanism rules
The knowledge base SHALL define causal rules (`causes/2`, `denatures/2`, `loses_emulsification/2`) that chain from root causes to symptoms via intermediate states.

#### Scenario: Denaturation causes emulsifier failure
- **WHEN** Prolog queries `loses_emulsification(egg_yolk, 75)` (assuming temp > denaturation threshold)
- **THEN** it succeeds because egg_yolk is an emulsifier and albumin denatures above 65°C

### Requirement: Fix derivation rules
The knowledge base SHALL define `can_fix/2` rules that derive which ingredients can fix a **diagnosis** from property requirements and contraindication rules, not from lookup tables. The `can_fix/2` predicate SHALL accept a **diagnosis atom** (e.g., `protein_denaturation`) as its first argument instead of a problem type.

#### Scenario: Mustard can fix wrong addition order
- **WHEN** Prolog queries `can_fix(wrong_addition_order, mustard)`
- **THEN** it succeeds because `needs_property(wrong_addition_order, emulsifier)` and `emulsifier(mustard)` is derived and mustard is not contraindicated

#### Scenario: Mustard can fix insufficient emulsifier
- **WHEN** Prolog queries `can_fix(insufficient_emulsifier, mustard)`
- **THEN** it succeeds because `needs_property(insufficient_emulsifier, emulsifier)` and `emulsifier(mustard)` is derived and mustard is not contraindicated

#### Scenario: Egg yolk cannot fix protein denaturation
- **WHEN** Prolog queries `can_fix(protein_denaturation, egg_yolk)`
- **THEN** it fails because `contraindicated(egg_yolk, protein_denaturation)` (same emulsifier will denature again under same heat)

### Requirement: Procedural fix support
The `fixes.pl` module SHALL provide `procedural_fix/3` facts for problems that cannot be fixed by adding ingredients. These provide actionable advice rather than ingredient suggestions. The text SHALL be loaded from `data/procedural_fixes.tsv`, not hardcoded in `kb/fixes.pl`.

#### Scenario: Over-reduction has procedural fix
- **WHEN** Prolog queries `procedural_fix(over_reduction_scorching, Action, Detail)`
- **THEN** it returns an actionable recommendation loaded from `data/procedural_fixes.tsv`

#### Scenario: Under-reduction has procedural fix
- **WHEN** Prolog queries `procedural_fix(under_reduction_insufficient_time, Action, Detail)`
- **THEN** it returns a recommendation to continue simmering loaded from `data/procedural_fixes.tsv`

### Requirement: Contraindication rules for fix filtering
The `fixes.pl` module SHALL define `contraindicated/2` rules that block ingredient suggestions that would worsen a specific diagnosis. Contraindications SHALL be defined as Prolog rules, not lookup tables, so new ingredients are automatically checked against contraindication logic.

#### Scenario: Acidic ingredient contraindicated for acid-caused curdling
- **WHEN** Prolog queries `contraindicated(lemon_juice, casein_coagulation_acid)`
- **THEN** it succeeds because lemon_juice is acidic and the diagnosis was acid-induced curdling

#### Scenario: High-fat ingredient contraindicated for fat ratio imbalance
- **WHEN** Prolog queries `contraindicated(butter, fat_ratio_imbalance)`
- **THEN** it succeeds because butter has high fat content and the diagnosis was excess fat

### Requirement: Diagnosis-keyed needs_property
The `fixes.pl` module SHALL define `needs_property/2` keyed to specific diagnosis atoms instead of coarse problem types, enabling different root causes to require different ingredient properties.

#### Scenario: Different emulsion diagnoses need different properties
- **WHEN** Prolog queries `needs_property(protein_denaturation, P1)` and `needs_property(wrong_addition_order, P2)`
- **THEN** `P1` may be `heat_stable_emulsifier` while `P2` is `emulsifier` — protein denaturation specifically needs a heat-stable emulsifier

#### Scenario: Starch overcooked needs fresh starch
- **WHEN** Prolog queries `needs_property(starch_overcooked, Property)`
- **THEN** it returns `starch` (fresh starch to replace what broke down)

### Requirement: Diagnosis-keyed fix_detail
The `fixes.pl` module SHALL provide `fix_detail/3` keyed to `(Ingredient, Diagnosis)` pairs, providing diagnosis-specific explanations of why each fix works. The text SHALL be loaded from `data/fix_details.tsv`, not hardcoded in `kb/fixes.pl`.

#### Scenario: Different explanation for same ingredient, different diagnosis
- **WHEN** Prolog queries `fix_detail(mustard, wrong_addition_order, D1)` and `fix_detail(mustard, insufficient_emulsifier, D2)`
- **THEN** `D1` and `D2` are loaded from `data/fix_details.tsv` and differ by diagnosis

### Requirement: Diagnoses with no ingredient fixes use procedural_fix
The `fixes.pl` module SHALL provide `procedural_fix/3` facts for diagnoses that cannot be fixed by adding ingredients. These SHALL be keyed to specific diagnosis atoms. The text SHALL be loaded from `data/procedural_fixes.tsv`.

#### Scenario: Over-reduction scorching has procedural fix
- **WHEN** Prolog queries `procedural_fix(over_reduction_scorching, Action, Detail)`
- **THEN** it returns an actionable recommendation about the irreparable burned residue

#### Scenario: Under-reduction insufficient time has procedural fix
- **WHEN** Prolog queries `procedural_fix(under_reduction_insufficient_time, Action, Detail)`
- **THEN** it returns a recommendation to continue simmering

### Requirement: Heat-stable emulsifier derived property
The knowledge base SHALL derive `heat_stable_emulsifier/1` from composition: an ingredient is a heat-stable emulsifier if it contains an emulsifying agent (lecithin, mucilage) AND does NOT contain a protein that denatures at cooking temperatures. This Enables `can_fix/2` to distinguish between emulsifiers that survive heat and those that don't.

#### Scenario: Mustard is derived as heat-stable emulsifier
- **WHEN** Prolog queries `heat_stable_emulsifier(mustard)`
- **THEN** it succeeds because `contains(mustard, mucilage)` and mustard has no albumin/casein that denatures

#### Scenario: Egg yolk is NOT a heat-stable emulsifier
- **WHEN** Prolog queries `heat_stable_emulsifier(egg_yolk)`
- **THEN** it fails because `contains(egg_yolk, albumin)` and `denatures_at(albumin, 65)`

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

### Requirement: Question text loaded from external TSV
The knowledge base SHALL load `question_text/2` and `question_hint/2` from `data/questions.tsv` via the string loader. Domain modules SHALL NOT contain hardcoded question strings.

#### Scenario: Emulsion question text from TSV
- **WHEN** Prolog queries `question_text(q_surface_oily, Text)`
- **THEN** it returns the text loaded from `data/questions.tsv`, not from `kb/emulsions.pl`

#### Scenario: Dairy question hint from TSV
- **WHEN** Prolog queries `question_hint(q_dairy_texture, Hint)`
- **THEN** it returns the hint loaded from `data/questions.tsv`, not from `kb/dairy.pl`

### Requirement: Referential integrity between logic and content
The knowledge base SHALL validate that every `question_implication/3` fact references an existing `question_text/2` loaded from TSV. If a referenced question is missing, the system SHALL fail at startup.

#### Scenario: Missing question reference blocks startup
- **WHEN** a domain module defines `question_implication(q_missing, yes, [...])` but `data/questions.tsv` has no `q_missing`
- **THEN** `load_all_strings/0` throws a validation error

### Requirement: Domain modules contain only logic
After migration, domain modules (`kb/emulsions.pl`, `kb/dairy.pl`, `kb/starch.pl`, `kb/reduction.pl`, `kb/cooling.pl`) SHALL contain only causal logic, hypothesis definitions, implication tables, and observation mappings. They SHALL NOT contain `question_text/2`, `question_hint/2`, or `step/4` facts with human-readable text.

#### Scenario: Emulsions module has no hardcoded strings
- **WHEN** `kb/emulsions.pl` is inspected after migration
- **THEN** it contains no quoted string facts for questions, hints, or steps

#### Scenario: Fixes module has no hardcoded strings
- **WHEN** `kb/fixes.pl` is inspected after migration
- **THEN** it contains no quoted string facts for `fix_detail/3` or `procedural_fix/3`
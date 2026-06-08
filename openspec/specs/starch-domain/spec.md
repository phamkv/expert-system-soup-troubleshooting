## ADDED Requirements

### Requirement: Starch causal mechanism rules
The starch knowledge module SHALL define causal rules that explain why starch-thickened sauces fail, including `causes(dry_starch_in_hot_liquid, lumps)` and `causes(lumps, grainy_texture)`. The module SHALL also define `causes(insufficient_stirring, lumps)` for the mechanical failure path.

#### Scenario: Dry starch in hot liquid causes lumps
- **WHEN** Prolog queries `causes(dry_starch_in_hot_liquid, lumps)`
- **THEN** it succeeds

#### Scenario: Lumps cause grainy texture
- **WHEN** Prolog queries `causes(lumps, grainy_texture)`
- **THEN** it succeeds

#### Scenario: Insufficient stirring causes lumps
- **WHEN** Prolog queries `causes(insufficient_stirring, lumps)`
- **THEN** it succeeds

### Requirement: Starch hypothesis space
The starch module SHALL define `symptom/2` facts mapping observable symptoms to root-cause hypotheses: `dry_starch_in_hot_liquid`, `insufficient_stirring`, and `undercooked_starch`.

#### Scenario: All starch hypotheses enumerated
- **WHEN** Prolog queries `possible_hypothesis(H)` for the starch category
- **THEN** it returns all three hypotheses: `dry_starch_in_hot_liquid`, `insufficient_stirring`, `undercooked_starch`

### Requirement: Starch question implication table
The starch module SHALL define `question_implication/3` facts such that every question discriminates among the three starch hypotheses. Every answer SHALL eliminate at least one hypothesis.

#### Scenario: Lumpy sauce question yes answer
- **WHEN** Prolog queries `question_implication(q_sauce_is_lumpy, yes, Hypotheses)`
- **THEN** it returns `[dry_starch_in_hot_liquid, insufficient_stirring]`

#### Scenario: Lumpy sauce question no answer
- **WHEN** Prolog queries `question_implication(q_sauce_is_lumpy, no, Hypotheses)`
- **THEN** it returns `[undercooked_starch]`

#### Scenario: Made roux first question yes answer
- **WHEN** Prolog queries `question_implication(q_made_roux_first, yes, Hypotheses)`
- **THEN** it returns `[insufficient_stirring]`

#### Scenario: Made roux first question no answer
- **WHEN** Prolog queries `question_implication(q_made_roux_first, no, Hypotheses)`
- **THEN** it returns `[dry_starch_in_hot_liquid]`

### Requirement: Starch question text and hints
The starch module SHALL define `question_text/2` and `question_hint/2` for each question ID, providing human-readable question text and a reasoning hint.

#### Scenario: Question text for lumpy sauce
- **WHEN** Prolog queries `question_text(q_sauce_is_lumpy, Text)`
- **THEN** `Text` is a non-empty string asking about lumps in the sauce

#### Scenario: Hint for roux question
- **WHEN** Prolog queries `question_hint(q_made_roux_first, Hint)`
- **THEN** `Hint` is a non-empty string explaining that making a roux coats starch granules with fat, preventing lumps

### Requirement: Starch explanation step annotations
The starch module SHALL define `step/4` facts providing human-readable summaries and details for each causal transition in the starch diagnosis chain.

#### Scenario: Step from lumpy sauce to lumps
- **WHEN** Prolog queries `step(lumpy_sauce, lumps, Summary, Detail)`
- **THEN** it returns a non-empty summary about lumps forming and detail about starch granule clumping

#### Scenario: Step from dry starch to lumps
- **WHEN** Prolog queries `step(dry_starch_in_hot_liquid, lumps, Summary, Detail)`
- **THEN** it returns a summary about raw starch hitting hot liquid and detail about gelatinization without fat coating

### Requirement: Starch observation mapping
The starch module SHALL define `observed_answer/2` facts mapping each starch question ID and answer to `observed/2` attribute-value pairs.

#### Scenario: Mapping lumpy sauce yes answer
- **WHEN** the user answers yes to `q_sauce_is_lumpy`
- **THEN** `observed_answer(q_sauce_is_lumpy, yes)` maps to `observed(texture, lumpy)`

#### Scenario: Mapping roux question no answer
- **WHEN** the user answers no to `q_made_roux_first`
- **THEN** `observed_answer(q_made_roux_first, no)` maps to `observed(roux_made, no)`
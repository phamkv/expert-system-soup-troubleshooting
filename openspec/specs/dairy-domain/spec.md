## ADDED Requirements

### Requirement: Dairy causal mechanism rules
The dairy knowledge module SHALL define causal rules that explain why dairy sauces curdle or split, including `causes(acid_plus_heat_on_casein, casein_coagulation)` and `causes(casein_coagulation, curdled_dairy)`. The acid-plus-heat rule SHALL check observed facts for an acidic ingredient and temperature exceeding the casein denaturation threshold.

#### Scenario: Acid plus heat causes casein coagulation
- **WHEN** Prolog queries `causes(acid_plus_heat_on_casein, casein_coagulation)` with an observed acidic ingredient and temperature above 80°C
- **THEN** the rule succeeds

#### Scenario: Casein coagulation causes curdled dairy
- **WHEN** Prolog queries `causes(casein_coagulation, curdled_dairy)`
- **THEN** it succeeds as a fact-level causal link

### Requirement: Dairy hypothesis space
The dairy module SHALL define `symptom/2` facts mapping observable symptoms to root-cause hypotheses: `casein_coagulation_heat`, `casein_coagulation_acid`, and `inadequate_reduction`.

#### Scenario: All dairy hypotheses enumerated
- **WHEN** Prolog queries `possible_hypothesis(H)` for the dairy category
- **THEN** it returns all three hypotheses: `casein_coagulation_heat`, `casein_coagulation_acid`, `inadequate_reduction`

### Requirement: Dairy question implication table
The dairy module SHALL define `question_implication/3` facts such that every question discriminates among the three dairy hypotheses. Every answer (yes or no) SHALL eliminate at least one hypothesis.

#### Scenario: Grainy texture question yes answer
- **WHEN** Prolog queries `question_implication(q_tastes_grainy, yes, Hypotheses)`
- **THEN** it returns `[casein_coagulation_heat, casein_coagulation_acid]`

#### Scenario: Grainy texture question no answer
- **WHEN** Prolog queries `question_implication(q_tastes_grainy, no, Hypotheses)`
- **THEN** it returns `[inadequate_reduction]`

#### Scenario: Added acid question yes answer
- **WHEN** Prolog queries `question_implication(q_added_acid, yes, Hypotheses)`
- **THEN** it returns `[casein_coagulation_acid]`

### Requirement: Dairy question text and hints
The dairy module SHALL define `question_text/2` and `question_hint/2` for each question ID, providing human-readable question text and a reasoning hint explaining why the question is asked.

#### Scenario: Question text for grainy texture
- **WHEN** Prolog queries `question_text(q_tastes_grainy, Text)`
- **THEN** `Text` is a non-empty string asking about grainy texture

#### Scenario: Hint for grainy texture question
- **WHEN** Prolog queries `question_hint(q_tastes_grainy, Hint)`
- **THEN** `Hint` is a non-empty string explaining that grainy texture suggests curdled dairy proteins

### Requirement: Dairy explanation step annotations
The dairy module SHALL define `step/4` facts providing human-readable summaries and details for each causal transition in the dairy diagnosis chain.

#### Scenario: Step from grainy texture to curdled dairy
- **WHEN** Prolog queries `step(grainy_texture, curdled_dairy, Summary, Detail)`
- **THEN** it returns a non-empty summary and detail string

#### Scenario: Step from casein coagulation to casein coagulation by heat
- **WHEN** Prolog queries `step(casein_coagulation, casein_coagulation_heat, Summary, Detail)`
- **THEN** it returns a summary mentioning heat and a detail about casein denaturation above 80°C

### Requirement: Dairy observation mapping
The dairy module SHALL define `observed_answer/2` facts mapping each dairy question ID and answer to `observed/2` attribute-value pairs, consistent with the `observed_answer` pattern in `emulsions.pl`.

#### Scenario: Mapping grainy texture yes answer
- **WHEN** the user answers yes to `q_tastes_grainy`
- **THEN** `observed_answer(q_tastes_grainy, yes)` maps to `observed(texture, grainy)`

#### Scenario: Mapping added acid yes answer
- **WHEN** the user answers yes to `q_added_acid`
- **THEN** `observed_answer(q_added_acid, yes)` maps to `observed(acid_ingredient, yes)`
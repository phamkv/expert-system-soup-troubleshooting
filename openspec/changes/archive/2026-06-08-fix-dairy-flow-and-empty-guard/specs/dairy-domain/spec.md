## MODIFIED Requirements

### Requirement: Dairy hypothesis space
The dairy module SHALL define `symptom/2` facts mapping observable symptoms to root-cause hypotheses: `casein_coagulation_heat`, `casein_coagulation_acid`, `inadequate_reduction`, `excess_fat_content`, and `low_fat_content`.

#### Scenario: All dairy hypotheses enumerated
- **WHEN** Prolog queries `possible_hypothesis(H)` for the dairy category
- **THEN** it returns all five hypotheses: `casein_coagulation_heat`, `casein_coagulation_acid`, `inadequate_reduction`, `excess_fat_content`, `low_fat_content`

### Requirement: Dairy question implication table
The dairy module SHALL define `question_implication/3` facts such that every question discriminates among the five dairy hypotheses. Every answer (yes or no) SHALL eliminate at least one hypothesis. The implication table SHALL be complete and acyclic, with each answer path eventually narrowing to a single hypothesis.

#### Scenario: Grainy texture question yes answer
- **WHEN** Prolog queries `question_implication(q_tastes_grainy, yes, Hypotheses)`
- **THEN** it returns `[casein_coagulation_heat, casein_coagulation_acid]`

#### Scenario: Grainy texture question no answer
- **WHEN** Prolog queries `question_implication(q_tastes_grainy, no, Hypotheses)`
- **THEN** it returns `[inadequate_reduction, excess_fat_content, low_fat_content]`

#### Scenario: Added acid question yes answer
- **WHEN** Prolog queries `question_implication(q_added_acid, yes, Hypotheses)`
- **THEN** it returns `[casein_coagulation_acid]`

#### Scenario: Greasy sauce question yes answer
- **WHEN** Prolog queries `question_implication(q_sauce_is_greasy, yes, Hypotheses)`
- **THEN** it returns `[excess_fat_content]`

#### Scenario: Simmered long enough question yes answer
- **WHEN** Prolog queries `question_implication(q_simmered_long_enough, yes, Hypotheses)`
- **THEN** it returns `[low_fat_content]`

#### Scenario: Simmered long enough question no answer
- **WHEN** Prolog queries `question_implication(q_simmered_long_enough, no, Hypotheses)`
- **THEN** it returns `[inadequate_reduction]`

### Requirement: Dairy observation mapping
The dairy module SHALL define `observed_answer/2` facts mapping each dairy question ID and answer to `observed/2` attribute-value pairs, consistent with the `observed_answer` pattern in `emulsions.pl`. A mapping SHALL exist for the new `q_simmered_long_enough` question.

#### Scenario: Mapping grainy texture yes answer
- **WHEN** the user answers yes to `q_tastes_grainy`
- **THEN** `observed_answer(q_tastes_grainy, yes)` maps to `observed(texture, grainy)`

#### Scenario: Mapping added acid yes answer
- **WHEN** the user answers yes to `q_added_acid`
- **THEN** `observed_answer(q_added_acid, yes)` maps to `observed(acid_ingredient, yes)`

#### Scenario: Mapping simmered long enough yes answer
- **WHEN** the user answers yes to `q_simmered_long_enough`
- **THEN** `observed_answer(q_simmered_long_enough, yes)` maps to `observed(simmered_enough, yes)`

## ADDED Requirements

### Requirement: Dairy hypothesis reachability
Every dairy hypothesis SHALL be reachable via at least one valid answer sequence through the implication table, ending with exactly one live hypothesis.

#### Scenario: Reach casein_coagulation_heat
- **WHEN** the user answers `q_tastes_grainy=yes`, `q_added_acid=no`
- **THEN** `live_hypothesis/1` returns only `casein_coagulation_heat`

#### Scenario: Reach casein_coagulation_acid
- **WHEN** the user answers `q_tastes_grainy=yes`, `q_added_acid=yes`
- **THEN** `live_hypothesis/1` returns only `casein_coagulation_acid`

#### Scenario: Reach excess_fat_content
- **WHEN** the user answers `q_tastes_grainy=no`, `q_sauce_is_greasy=yes`
- **THEN** `live_hypothesis/1` returns only `excess_fat_content`

#### Scenario: Reach inadequate_reduction
- **WHEN** the user answers `q_tastes_grainy=no`, `q_sauce_is_greasy=no`, `q_simmered_long_enough=no`
- **THEN** `live_hypothesis/1` returns only `inadequate_reduction`

#### Scenario: Reach low_fat_content
- **WHEN** the user answers `q_tastes_grainy=no`, `q_sauce_is_greasy=no`, `q_simmered_long_enough=yes`
- **THEN** `live_hypothesis/1` returns only `low_fat_content`

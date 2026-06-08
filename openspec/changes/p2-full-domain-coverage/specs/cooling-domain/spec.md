## ADDED Requirements

### Requirement: Cooling causal mechanism rules
The cooling knowledge module SHALL define causal rules for separation after cooling, including `causes(fat_solidification, separation_after_cooling)` and `causes(emulsifier_deactivated, separation_after_cooling)`.

#### Scenario: Fat solidification causes separation
- **WHEN** Prolog queries `causes(fat_solidification, separation_after_cooling)`
- **THEN** it succeeds

#### Scenario: Emulsifier deactivation causes separation
- **WHEN** Prolog queries `causes(emulsifier_deactivated, separation_after_cooling)`
- **THEN** it succeeds

### Requirement: Cooling hypothesis space
The cooling module SHALL define `symptom/2` facts mapping observable symptoms to root-cause hypotheses: `fat_solidification` and `emulsifier_deactivated`.

#### Scenario: All cooling hypotheses enumerated
- **WHEN** Prolog queries `possible_hypothesis(H)` for the cooling category
- **THEN** it returns both hypotheses: `fat_solidification` and `emulsifier_deactivated`

### Requirement: Cooling question implication table
The cooling module SHALL define `question_implication/3` facts such that every question discriminates between the two cooling hypotheses.

#### Scenario: Oil layer when cold question yes answer
- **WHEN** Prolog queries `question_implication(q_oil_layer_when_cold, yes, Hypotheses)`
- **THEN** it returns `[fat_solidification, emulsifier_deactivated]`

#### Scenario: Oil layer when cold question no answer
- **WHEN** Prolog queries `question_implication(q_oil_layer_when_cold, no, Hypotheses)`
- **THEN** it returns `[]` (empty — this answer contradicts the observed symptom that triggered the consultation)

#### Scenario: Was stable when warm question yes answer
- **WHEN** Prolog queries `question_implication(q_was_stable_when_warm, yes, Hypotheses)`
- **THEN** it returns `[emulsifier_deactivated]`

#### Scenario: Was stable when warm question no answer
- **WHEN** Prolog queries `question_implication(q_was_stable_when_warm, no, Hypotheses)`
- **THEN** it returns `[fat_solidification]`

### Requirement: Cooling question text and hints
The cooling module SHALL define `question_text/2` and `question_hint/2` for each question ID.

#### Scenario: Question text for oil layer when cold
- **WHEN** Prolog queries `question_text(q_oil_layer_when_cold, Text)`
- **THEN** `Text` is a non-empty string asking about an oil layer appearing when the sauce is cold

#### Scenario: Hint for stable when warm question
- **WHEN** Prolog queries `question_hint(q_was_stable_when_warm, Hint)`
- **THEN** `Hint` is a non-empty string explaining that stability when warm suggests the emulsifier was deactivated by cooling

### Requirement: Cooling explanation step annotations
The cooling module SHALL define `step/4` facts providing human-readable summaries and details for each causal transition in the cooling diagnosis chain.

#### Scenario: Step from oil layer cold to separation after cooling
- **WHEN** Prolog queries `step(oil_layer_cold, separation_after_cooling, Summary, Detail)`
- **THEN** it returns a non-empty summary and detail

#### Scenario: Step from separation to fat solidification
- **WHEN** Prolog queries `step(separation_after_cooling, fat_solidification, Summary, Detail)`
- **THEN** it returns a summary about fat solidifying and detail about fat freezing point

#### Scenario: Step from separation to emulsifier deactivated
- **WHEN** Prolog queries `step(separation_after_cooling, emulsifier_deactivated, Summary, Detail)`
- **THEN** it returns a summary about emulsifier deactivation and detail about emulsifiers becoming less effective at low temperatures

### Requirement: Cooling observation mapping
The cooling module SHALL define `observed_answer/2` facts mapping each cooling question ID and answer to `observed/2` attribute-value pairs.

#### Scenario: Mapping oil layer when cold yes answer
- **WHEN** the user answers yes to `q_oil_layer_when_cold`
- **THEN** `observed_answer(q_oil_layer_when_cold, yes)` maps to `observed(oil_layer_cold, yes)`

#### Scenario: Mapping stable when warm yes answer
- **WHEN** the user answers yes to `q_was_stable_when_warm`
- **THEN** `observed_answer(q_was_stable_when_warm, yes)` maps to `observed(stable_warm, yes)`
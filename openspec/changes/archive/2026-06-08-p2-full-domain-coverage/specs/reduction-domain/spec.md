## ADDED Requirements

### Requirement: Reduction hypothesis space
The reduction module SHALL define `symptom/2` facts mapping observable symptoms to root-cause hypotheses: `over_reduction` and `under_reduction`.

#### Scenario: All reduction hypotheses enumerated
- **WHEN** Prolog queries `possible_hypothesis(H)` for the reduction category
- **THEN** it returns both hypotheses: `over_reduction` and `under_reduction`

### Requirement: Reduction question implication table
The reduction module SHALL define `question_implication/3` facts such that every question discriminates between the two reduction hypotheses. With only two hypotheses, each question SHALL produce a binary split.

#### Scenario: Bitter taste question yes answer
- **WHEN** Prolog queries `question_implication(q_tastes_bitter, yes, Hypotheses)`
- **THEN** it returns `[over_reduction]`

#### Scenario: Bitter taste question no answer
- **WHEN** Prolog queries `question_implication(q_tastes_bitter, no, Hypotheses)`
- **THEN** it returns `[under_reduction]`

#### Scenario: Watery mouthfeel question yes answer
- **WHEN** Prolog queries `question_implication(q_feels_watery, yes, Hypotheses)`
- **THEN** it returns `[under_reduction]`

#### Scenario: Watery mouthfeel question no answer
- **WHEN** Prolog queries `question_implication(q_feels_watery, no, Hypotheses)`
- **THEN** it returns `[over_reduction]`

### Requirement: Reduction question text and hints
The reduction module SHALL define `question_text/2` and `question_hint/2` for each question ID, providing human-readable question text and a reasoning hint.

#### Scenario: Question text for bitter taste
- **WHEN** Prolog queries `question_text(q_tastes_bitter, Text)`
- **THEN** `Text` is a non-empty string asking about bitter taste

#### Scenario: Hint for watery mouthfeel question
- **WHEN** Prolog queries `question_hint(q_feels_watery, Hint)`
- **THEN** `Hint` is a non-empty string explaining that watery consistency indicates insufficient reduction time

### Requirement: Reduction explanation step annotations
The reduction module SHALL define `step/4` facts providing human-readable summaries and details for each causal transition in the reduction diagnosis chain.

#### Scenario: Step from bitter taste to over reduction
- **WHEN** Prolog queries `step(bitter_taste, over_reduction, Summary, Detail)`
- **THEN** it returns a summary about over-concentration and detail about flavor compounds concentrating through evaporation

#### Scenario: Step from watery mouthfeel to under reduction
- **WHEN** Prolog queries `step(watery_mouthfeel, under_reduction, Summary, Detail)`
- **THEN** it returns a summary about insufficient reduction and detail about water not evaporating enough

### Requirement: Reduction observation mapping
The reduction module SHALL define `observed_answer/2` facts mapping each reduction question ID and answer to `observed/2` attribute-value pairs.

#### Scenario: Mapping bitter taste yes answer
- **WHEN** the user answers yes to `q_tastes_bitter`
- **THEN** `observed_answer(q_tastes_bitter, yes)` maps to `observed(taste, bitter)`

#### Scenario: Mapping watery mouthfeel yes answer
- **WHEN** the user answers yes to `q_feels_watery`
- **THEN** `observed_answer(q_feels_watery, yes)` maps to `observed(texture, watery)`

### Requirement: Procedural fixes for reduction problems
The reduction module SHALL NOT define ingredient-based `can_fix/2` solutions. Instead, `procedural_fix/3` facts SHALL provide actionable advice for reduction problems: what to do (not what ingredient to add).

#### Scenario: Over-reduction has procedural fix
- **WHEN** Prolog queries `procedural_fix(over_reduction, Action, Detail)`
- **THEN** it returns an action like "Start over with fresh ingredients" and detail about why over-reduced sauce cannot be meaningfully fixed

#### Scenario: Under-reduction has procedural fix
- **WHEN** Prolog queries `procedural_fix(under_reduction, Action, Detail)`
- **THEN** it returns an action like "Continue simmering" and detail about evaporating excess water
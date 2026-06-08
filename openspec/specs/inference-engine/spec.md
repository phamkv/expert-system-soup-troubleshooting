## ADDED Requirements

### Requirement: Entropy-based question selection
The question selector SHALL compute the information gain of each unasked question against the current set of live hypotheses and select the question that maximizes entropy (i.e., produces the most even split of hypotheses across yes/no branches).

#### Scenario: Best question with four live hypotheses
- **WHEN** there are four live emulsion hypotheses and no questions have been asked yet
- **THEN** `best_question(Q)` returns the question whose yes and no branches most evenly split the four hypotheses

#### Scenario: Best question with two live hypotheses
- **WHEN** observations have narrowed hypotheses to two possibilities
- **THEN** `best_question(Q)` returns a question that eliminates one hypothesis regardless of the answer

#### Scenario: No questions remain
- **WHEN** all questions have been asked or only one hypothesis remains
- **THEN** `best_question/1` fails (no question needed)

### Requirement: Hypothesis ruling
The diagnosis engine SHALL maintain a set of live hypotheses and rule out any hypothesis that is inconsistent with the accumulated observations. P2 extends `possible_hypothesis/1` to support category-scoped hypothesis filtering. When `current_category/1` is set to a specific domain, `possible_hypothesis/1` SHALL only return hypotheses from that domain's `<domain>_hypothesis/1` predicate. When `current_category(unsure)` is set, it SHALL return hypotheses from all domains.

#### Scenario: Observation eliminates hypothesis
- **WHEN** the user answers "yes" to `q_surface_oily` and the observed answer is consistent with `protein_denaturation` and `fat_ratio_imbalance`
- **THEN** `insufficient_emulsifier` and `wrong_addition_order` are ruled out

#### Scenario: Consistent hypothesis survives
- **WHEN** the user answers "yes" to `q_surface_oily`
- **THEN** `protein_denaturation` remains in the live hypothesis set

#### Scenario: Dairy category scopes hypotheses
- **WHEN** `current_category(dairy)` is asserted and Prolog queries `possible_hypothesis(H)`
- **THEN** only dairy hypotheses (`casein_coagulation_heat`, `casein_coagulation_acid`, `inadequate_reduction`) are returned

#### Scenario: Unsure category includes all hypotheses
- **WHEN** `current_category(unsure)` is asserted and Prolog queries `possible_hypothesis(H)`
- **THEN** hypotheses from all domains are returned

### Requirement: Diagnosis completion detection
The consultation flow SHALL detect when exactly one hypothesis remains and return a completed diagnosis with explanation and fix suggestions.

#### Scenario: Single remaining hypothesis triggers completion
- **WHEN** all but one hypothesis has been ruled out by observations
- **THEN** the system returns `complete: true` with the diagnosis, explanation chain, and fix suggestions

#### Scenario: Multiple hypotheses require more questions
- **WHEN** two or more hypotheses remain live
- **THEN** the system returns the best next question instead of a diagnosis

### Requirement: Explanation chain assembly
The explain module SHALL walk the diagnosis chain from symptom to root cause, looking up `step/4` entries for each transition and assembling them into a sequential narrative.

#### Scenario: Full explanation chain for protein denaturation
- **WHEN** the diagnosis is `protein_denaturation` and the user reported `oily_surface`
- **THEN** the explanation includes steps from `oily_surface` → `broken_emulsion` → `loses_emulsification` → `protein_denaturation`

### Requirement: Fix suggestion derivation
The diagnosis engine SHALL derive fix suggestions by querying `can_fix(Diagnosis, Ingredient)` for the diagnosed root cause and returning the results with explanations of why each ingredient works. For diagnoses where no ingredient fix exists (e.g., over_reduction, under_reduction), the engine SHALL query `procedural_fix/3` instead and return procedural advice.

#### Scenario: Fixes for protein denaturation causing broken emulsion
- **WHEN** the diagnosis is `protein_denaturation` causing a broken emulsion
- **THEN** the system suggests mustard (emulsifier via mucilage) and egg_yolk (emulsifier via lecithin)

#### Scenario: Ingredient fixes for dairy diagnosis
- **WHEN** the diagnosis is `casein_coagulation_acid` causing curdled dairy
- **THEN** the system suggests ingredients that can fix curdled dairy via `can_fix/2`

#### Scenario: Procedural fixes for over-reduction
- **WHEN** the diagnosis is `over_reduction`
- **THEN** the system returns procedural advice via `procedural_fix/3` instead of ingredient suggestions

### Requirement: Consultation flow orchestration
The consultation module SHALL orchestrate the full flow: start → ask questions → collect answers → select next question or complete diagnosis. P2 extends `start_consultation/2` to accept new category values (`"dairy"`, `"starch"`, `"reduction"`, `"cooling"`, `"unsure"`) and route to the appropriate domain hypothesis space. The `"unsure"` category SHALL include hypotheses from all domains in the live hypothesis set.

#### Scenario: Full consultation flow for heated emulsion
- **WHEN** the user starts an emulsion consultation and answers questions
- **THEN** the system asks questions in entropy-optimal order and terminates with a diagnosis when one hypothesis remains

#### Scenario: Start consultation with dairy category
- **WHEN** `start_consultation(dairy, Response)` is called
- **THEN** it resets session state, sets `current_category(dairy)`, and returns the best question from the dairy hypothesis space

#### Scenario: Start consultation with starch category
- **WHEN** `start_consultation(starch, Response)` is called
- **THEN** it resets session state, sets `current_category(starch)`, and returns the best question from the starch hypothesis space

#### Scenario: Start consultation with reduction category
- **WHEN** `start_consultation(reduction, Response)` is called
- **THEN** it resets session state, sets `current_category(reduction)`, and returns the best question from the reduction hypothesis space

#### Scenario: Start consultation with cooling category
- **WHEN** `start_consultation(cooling, Response)` is called
- **THEN** it resets session state, sets `current_category(cooling)`, and returns the best question from the cooling hypothesis space

#### Scenario: Start consultation with unsure category
- **WHEN** `start_consultation(unsure, Response)` is called
- **THEN** it resets session state, sets `current_category(unsure)`, and returns the best question from the combined hypothesis space across all domains

### Requirement: Session state management
The engine SHALL manage session state using `observed/2` and `already_asked/1` dynamic predicates. `record_observation/2` SHALL assert new observations. `mark_asked/1` SHALL track asked questions. `reset_consultation/0` SHALL retract all session state.

#### Scenario: Record observation and mark question
- **WHEN** `record_observation(surface, oily)` and `mark_asked(q_surface_oily)` are called
- **THEN** `observed(surface, oily)` and `already_asked(q_surface_oily)` are asserted

#### Scenario: Reset clears all session state
- **WHEN** `reset_consultation/0` is called
- **THEN** all `observed/2` and `already_asked/1` facts are retracted
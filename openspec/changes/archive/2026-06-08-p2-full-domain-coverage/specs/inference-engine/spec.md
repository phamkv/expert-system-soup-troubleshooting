## MODIFIED Requirements

### Requirement: Consultation flow orchestration
The consultation module SHALL orchestrate the full flow: start → ask questions → collect answers → select next question or complete diagnosis. P2 extends `start_consultation/2` to accept new category values (`"dairy"`, `"starch"`, `"reduction"`, `"cooling"`, `"unsure"`) and route to the appropriate domain hypothesis space. The `"unsure"` category SHALL include hypotheses from all domains in the live hypothesis set.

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

### Requirement: Hypothesis ruling
The diagnosis engine SHALL maintain a set of live hypotheses and rule out any hypothesis that is inconsistent with the accumulated observations. P2 extends `possible_hypothesis/1` to support category-scoped hypothesis filtering. When `current_category/1` is set to a specific domain, `possible_hypothesis/1` SHALL only return hypotheses from that domain's `<domain>_hypothesis/1` predicate. When `current_category(unsure)` is set, it SHALL return hypotheses from all domains.

#### Scenario: Dairy category scopes hypotheses
- **WHEN** `current_category(dairy)` is asserted and Prolog queries `possible_hypothesis(H)`
- **THEN** only dairy hypotheses (`casein_coagulation_heat`, `casein_coagulation_acid`, `inadequate_reduction`) are returned

#### Scenario: Unsure category includes all hypotheses
- **WHEN** `current_category(unsure)` is asserted and Prolog queries `possible_hypothesis(H)`
- **THEN** hypotheses from all domains are returned

### Requirement: Fix suggestion derivation
The diagnosis engine SHALL derive fix suggestions by querying `can_fix(Diagnosis, Ingredient)` for the diagnosed root cause. For diagnoses where no ingredient fix exists (e.g., over_reduction, under_reduction), the engine SHALL query `procedural_fix/3` instead and return procedural advice.

#### Scenario: Ingredient fixes for dairy diagnosis
- **WHEN** the diagnosis is `casein_coagulation_acid` causing curdled dairy
- **THEN** the system suggests ingredients that can fix curdled dairy via `can_fix/2`

#### Scenario: Procedural fixes for over-reduction
- **WHEN** the diagnosis is `over_reduction`
- **THEN** the system returns procedural advice via `procedural_fix/3` instead of ingredient suggestions
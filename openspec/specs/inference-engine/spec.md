## ADDED Requirements

### Requirement: Entropy-based question selection
The question selector SHALL compute the information gain of each unasked question against the current set of live hypotheses and select the question that maximizes entropy (i.e., produces the most even split of hypotheses across yes/no branches). A question is only eligible for selection if the union of its yes and no branches covers every live hypothesis (`subset(LiveHypotheses, YesHyps ∪ NoHyps)`). A question SHALL additionally be rejected if any branch (yes or no) yields zero survivors when intersected with the current live hypothesis set, except when the implication list is empty (gating question pattern). Questions with incomplete coverage or zero-survivor branches SHALL be rejected before entropy scoring.

#### Scenario: Best question with four live hypotheses
- **WHEN** there are four live emulsion hypotheses and no questions have been asked yet
- **THEN** `best_question(Q)` returns the question whose yes and no branches most evenly split the four hypotheses

#### Scenario: Best question with two live hypotheses
- **WHEN** observations have narrowed hypotheses to two possibilities
- **THEN** `best_question(Q)` returns a question that eliminates one hypothesis regardless of the answer

#### Scenario: No questions remain
- **WHEN** all questions have been asked or only one hypothesis remains
- **THEN** `best_question/1` fails (no question needed)

#### Scenario: Incomplete-coverage question rejected
- **WHEN** a live hypothesis exists that is neither in `question_implication(Q, yes, _)` nor `question_implication(Q, no, _)` for any unasked question Q
- **THEN** `best_question(Q)` never selects such a Q, and the system either finds a valid question or returns an error if no question fully covers the remaining hypotheses

#### Scenario: Zero-survivor-branch question rejected
- **WHEN** every remaining unasked question has at least one branch that would leave zero hypotheses alive
- **THEN** `best_question(Q)` fails, and `process_answer/3` returns an `unsure` response instead of an unbound variable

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
- **THEN** only dairy hypotheses (`casein_coagulation_heat`, `casein_coagulation_acid`, `inadequate_reduction`, `excess_fat_content`, `low_fat_content`) are returned

#### Scenario: Unsure category includes all hypotheses
- **WHEN** `current_category(unsure)` is asserted and Prolog queries `possible_hypothesis(H)`
- **THEN** hypotheses from all domains are returned

### Requirement: Diagnosis completion detection
The consultation flow SHALL detect when exactly one hypothesis remains and return a completed diagnosis with explanation and fix suggestions. When zero hypotheses remain or no safe next question exists, the flow SHALL return an `unsure` response with `complete: false` and a diagnostic status of `unsure`, rather than leaving the response unbound or silently failing.

#### Scenario: Single remaining hypothesis triggers completion
- **WHEN** all but one hypothesis has been ruled out by observations
- **THEN** the system returns `complete: true` with the diagnosis, explanation chain, and fix suggestions

#### Scenario: Multiple hypotheses require more questions
- **WHEN** two or more hypotheses remain live
- **THEN** the system returns the best next question instead of a diagnosis

#### Scenario: Empty live set returns unsure
- **WHEN** observations eliminate every remaining hypothesis
- **THEN** the system returns `complete: false` with `status: unsure` and no further questions

### Requirement: Explanation chain assembly
The explain module SHALL walk the diagnosis chain from symptom to root cause using `build_explanation/3` with transitive closure over `step/4`, looking up only the steps on the diagnosed path. It SHALL NOT collect all `step/4` facts from all domains via unconstrained `findall`. The symptom SHALL be derived from `symptom(Symptom, Diagnosis)` dispatched across domain modules.

#### Scenario: Full explanation chain for protein denaturation
- **WHEN** the diagnosis is `protein_denaturation` and the user reported `oily_surface`
- **THEN** the explanation includes steps from `oily_surface` → `broken_emulsion` → `loses_emulsification` → `protein_denaturation` and NO steps from dairy, starch, reduction, or cooling domains

#### Scenario: Explanation chain for cooling diagnosis
- **WHEN** the diagnosis is `emulsifier_deactivated` and the symptom is `oil_layer_cold`
- **THEN** the explanation includes only steps from the cooling domain (e.g., `oil_layer_cold → separation_after_cooling → emulsifier_deactivated`)

#### Scenario: Steps connect in a chain
- **WHEN** the explanation chain has steps `[S1, S2, S3]`
- **THEN** `S1.to` equals `S2.from` and `S2.to` equals `S3.from` (no disconnected steps)

### Requirement: Fix suggestion derivation
The diagnosis engine SHALL derive fix suggestions by querying `can_fix(Diagnosis, Ingredient)` where `Diagnosis` is the specific hypothesis atom (e.g., `protein_denaturation`), not a coarse problem type. For diagnoses where no ingredient fix exists, the engine SHALL query `procedural_fix/3` instead and return procedural advice.

#### Scenario: Fixes for protein denaturation — heat-stable emulsifiers only
- **WHEN** the diagnosis is `protein_denaturation`
- **THEN** the system suggests mustard (heat-stable emulsifier via mucilage) but NOT egg_yolk (same emulsifier will denature again)

#### Scenario: Fixes for wrong addition order — any emulsifier
- **WHEN** the diagnosis is `wrong_addition_order`
- **THEN** the system suggests both mustard and egg_yolk (any emulsifier can re-emulsify if added slowly)

#### Scenario: Different fixes for different emulsion diagnoses
- **WHEN** the diagnosis is `protein_denaturation` versus `wrong_addition_order`
- **THEN** the fix suggestions differ (protein_denaturation excludes egg_yolk; wrong_addition_order includes it)

### Requirement: Symptom dispatch across domain modules
The explain module SHALL dispatch `symptom/2` queries across all domain modules in the same pattern as `step/4` and `question_text/2`, enabling the engine to look up the symptom for any diagnosis regardless of domain.

#### Scenario: Look up symptom for cooling diagnosis
- **WHEN** Prolog queries `explain:symptom(Symptom, emulsifier_deactivated)`
- **THEN** it returns `Symptom = oil_layer_cold` from the cooling domain

#### Scenario: Look up symptom for emulsion diagnosis
- **WHEN** Prolog queries `explain:symptom(Symptom, protein_denaturation)`
- **THEN** it returns `Symptom = oily_surface` from the emulsions domain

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

### Requirement: Dynamic string fact access
The inference engine SHALL access `question_text/2`, `question_hint/2`, `step/4`, `fix_detail/3`, and `procedural_fix/3` via dynamically loaded facts. The engine SHALL NOT depend on these predicates being compiled into domain modules.

#### Scenario: Explain module finds step from TSV
- **WHEN** the explain module queries `step(oily_surface, broken_emulsion, Summary, Detail)` for a diagnosis explanation
- **THEN** it succeeds because the fact was dynamically loaded from `data/steps.tsv`

#### Scenario: Fix derivation finds fix detail from TSV
- **WHEN** the diagnosis engine queries `fix_detail(mustard, protein_denaturation, Detail)`
- **THEN** it returns the detail loaded from `data/fix_details.tsv`

#### Scenario: Question selector finds text from TSV
- **WHEN** the question module queries `question_text(q_surface_oily, Text)` to build the next question payload
- **THEN** it returns the text loaded from `data/questions.tsv`

### Requirement: No engine code changes for string loading
The inference engine SHALL require no code changes to continue functioning after strings are externalized. The engine queries the same predicates (`question_text/2`, `step/4`, `fix_detail/3`, etc.) with the same arguments and expects the same results.

#### Scenario: Existing tests pass without engine modification
- **WHEN** the existing test suite runs after string externalization
- **THEN** all `test_explanation.pl`, `test_consultation_paths.pl`, and `test_api.pl` tests pass with no changes to engine modules
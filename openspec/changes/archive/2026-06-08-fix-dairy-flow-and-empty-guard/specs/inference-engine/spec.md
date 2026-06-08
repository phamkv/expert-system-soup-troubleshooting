## MODIFIED Requirements

### Requirement: Entropy-based question selection
The question selector SHALL compute the information gain of each unasked question against the current set of live hypotheses and select the question that maximizes entropy (i.e., produces the most even split of hypotheses across yes/no branches). A question is only eligible for selection if the union of its yes and no branches covers every live hypothesis (`subset(LiveHypotheses, YesHyps ∪ NoHyps)`). **Amended:** A question SHALL additionally be rejected if any branch (yes or no) yields zero survivors when intersected with the current live hypothesis set. Questions with incomplete coverage or zero-survivor branches SHALL be rejected before entropy scoring.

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

### Requirement: Diagnosis completion detection
The consultation flow SHALL detect when exactly one hypothesis remains and return a completed diagnosis with explanation and fix suggestions. **Amended:** When zero hypotheses remain or no safe next question exists, the flow SHALL return an `unsure` response with `complete: false` and a diagnostic status of `unsure`, rather than leaving the response unbound or silently failing.

#### Scenario: Single remaining hypothesis triggers completion
- **WHEN** all but one hypothesis has been ruled out by observations
- **THEN** the system returns `complete: true` with the diagnosis, explanation chain, and fix suggestions

#### Scenario: Multiple hypotheses require more questions
- **WHEN** two or more hypotheses remain live
- **THEN** the system returns the best next question instead of a diagnosis

#### Scenario: Empty live set returns unsure
- **WHEN** observations eliminate every remaining hypothesis
- **THEN** the system returns `complete: false` with `status: unsure` and no further questions

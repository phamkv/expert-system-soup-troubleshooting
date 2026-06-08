## MODIFIED Requirements

### Requirement: Entropy-based question selection
The question selector SHALL compute the information gain of each unasked question against the current set of live hypotheses and select the question that maximizes entropy (i.e., produces the most even split of hypotheses across yes/no branches). **Amended:** A question is only eligible for selection if the union of its yes and no branches covers every live hypothesis (`subset(LiveHypotheses, YesHyps ∪ NoHyps)`). Questions with incomplete coverage SHALL be rejected before entropy scoring.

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
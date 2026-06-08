## ADDED Requirements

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

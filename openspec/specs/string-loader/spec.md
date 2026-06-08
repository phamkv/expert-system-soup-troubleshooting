## Purpose

The string loader module loads human-readable strings from TSV files into dynamic Prolog facts at startup. It provides `load_all_strings/0` for loading and `validate_strings/0` for referential integrity validation. This separates content editing (TSV) from causal logic (Prolog rules).

## Requirements

### Requirement: TSV file loading
The string loader SHALL read TSV files from the `data/` directory at startup, parsing each row into the corresponding Prolog fact. Each TSV file SHALL map to a specific predicate: `data/questions.tsv` → `question_text/2` and `question_hint/2`, `data/steps.tsv` → `step/4`, `data/fix_details.tsv` → `fix_detail/3`, `data/procedural_fixes.tsv` → `procedural_fix/3`.

#### Scenario: Load questions from TSV
- **WHEN** the system starts and `load_all_strings/0` is called
- **THEN** all `question_text/2` and `question_hint/2` facts from `data/questions.tsv` are asserted dynamically

#### Scenario: Load steps from TSV
- **WHEN** the system starts
- **THEN** all `step/4` facts from `data/steps.tsv` are asserted dynamically

#### Scenario: Load fix details from TSV
- **WHEN** the system starts
- **THEN** all `fix_detail/3` facts from `data/fix_details.tsv` are asserted dynamically

#### Scenario: Load procedural fixes from TSV
- **WHEN** the system starts
- **THEN** all `procedural_fix/3` facts from `data/procedural_fixes.tsv` are asserted dynamically

### Requirement: Startup validation
The string loader SHALL validate referential integrity after loading, throwing an error if any `question_implication/3` references a `question_text/2` that was not loaded, or if any `step/4` from/to node is not declared in `symptom/2` or a domain hypothesis fact.

#### Scenario: Missing question reference detected
- **WHEN** `data/questions.tsv` lacks a question that `question_implication/3` references
- **THEN** `load_all_strings/0` throws an error and startup fails

#### Scenario: Orphan step node detected
- **WHEN** `data/steps.tsv` contains a step with a `From` or `To` node that does not appear in any `symptom/2` or `<domain>_hypothesis/1` fact
- **THEN** `load_all_strings/0` throws an error and startup fails

### Requirement: Duplicate detection
The string loader SHALL detect duplicate question IDs within `questions.tsv`, duplicate `(Ingredient, Diagnosis)` pairs within `fix_details.tsv`, and duplicate `Diagnosis` within `procedural_fixes.tsv`. Duplicates SHALL cause `load_all_strings/0` to throw an error.

#### Scenario: Duplicate question ID in TSV
- **WHEN** `data/questions.tsv` contains two rows with the same question ID
- **THEN** `load_all_strings/0` throws an error

#### Scenario: Duplicate fix detail pair in TSV
- **WHEN** `data/fix_details.tsv` contains two rows with the same `(Ingredient, Diagnosis)` pair
- **THEN** `load_all_strings/0` throws an error

#### Scenario: Duplicate procedural fix diagnosis in TSV
- **WHEN** `data/procedural_fixes.tsv` contains two rows with the same `Diagnosis`
- **THEN** `load_all_strings/0` throws an error

### Requirement: No runtime mutation
After `load_all_strings/0` completes, the string predicates SHALL be treated as read-only. No module SHALL assert or retract string facts during a consultation.

#### Scenario: Consultation does not mutate strings
- **WHEN** a full consultation runs from start to diagnosis
- **THEN** the count of `question_text/2`, `step/4`, and `fix_detail/3` facts remains unchanged
## MODIFIED Requirements

### Requirement: Explanation step annotations
The knowledge base SHALL provide `step/4` facts providing human-readable summaries and details for each causal transition in the diagnosis chain. The human-readable text SHALL be loaded from `data/steps.tsv` via the string loader, not hardcoded in domain modules.

#### Scenario: Step from oily surface to broken emulsion
- **WHEN** Prolog queries `step(oily_surface, broken_emulsion, Summary, Detail)`
- **THEN** it returns a non-empty summary and detail string loaded from `data/steps.tsv`

### Requirement: Procedural fix support
The knowledge base SHALL provide `procedural_fix/3` facts for problems that cannot be fixed by adding ingredients. These provide actionable advice rather than ingredient suggestions. The text SHALL be loaded from `data/procedural_fixes.tsv`, not hardcoded in `kb/fixes.pl`.

#### Scenario: Over-reduction has procedural fix
- **WHEN** Prolog queries `procedural_fix(over_reduction_scorching, Action, Detail)`
- **THEN** it returns an actionable recommendation loaded from `data/procedural_fixes.tsv`

#### Scenario: Under-reduction has procedural fix
- **WHEN** Prolog queries `procedural_fix(under_reduction_insufficient_time, Action, Detail)`
- **THEN** it returns a recommendation to continue simmering loaded from `data/procedural_fixes.tsv`

### Requirement: Diagnosis-keyed fix_detail
The knowledge base SHALL provide `fix_detail/3` keyed to `(Ingredient, Diagnosis)` pairs, providing diagnosis-specific explanations of why each fix works. The text SHALL be loaded from `data/fix_details.tsv`, not hardcoded in `kb/fixes.pl`.

#### Scenario: Different explanation for same ingredient, different diagnosis
- **WHEN** Prolog queries `fix_detail(mustard, wrong_addition_order, D1)` and `fix_detail(mustard, insufficient_emulsifier, D2)`
- **THEN** `D1` and `D2` are loaded from `data/fix_details.tsv` and differ by diagnosis

### Requirement: Diagnoses with no ingredient fixes use procedural_fix
The knowledge base SHALL provide `procedural_fix/3` facts for diagnoses that cannot be fixed by adding ingredients. These SHALL be keyed to specific diagnosis atoms. The text SHALL be loaded from `data/procedural_fixes.tsv`.

#### Scenario: Over-reduction scorching has procedural fix
- **WHEN** Prolog queries `procedural_fix(over_reduction_scorching, Action, Detail)`
- **THEN** it returns an actionable recommendation loaded from `data/procedural_fixes.tsv`

#### Scenario: Under-reduction insufficient time has procedural fix
- **WHEN** Prolog queries `procedural_fix(under_reduction_insufficient_time, Action, Detail)`
- **THEN** it returns a recommendation to continue simmering loaded from `data/procedural_fixes.tsv`

## ADDED Requirements

### Requirement: Question text loaded from external TSV
The knowledge base SHALL load `question_text/2` and `question_hint/2` from `data/questions.tsv` via the string loader. Domain modules SHALL NOT contain hardcoded question strings.

#### Scenario: Emulsion question text from TSV
- **WHEN** Prolog queries `question_text(q_surface_oily, Text)`
- **THEN** it returns the text loaded from `data/questions.tsv`, not from `kb/emulsions.pl`

#### Scenario: Dairy question hint from TSV
- **WHEN** Prolog queries `question_hint(q_dairy_texture, Hint)`
- **THEN** it returns the hint loaded from `data/questions.tsv`, not from `kb/dairy.pl`

### Requirement: Referential integrity between logic and content
The knowledge base SHALL validate that every `question_implication/3` fact references an existing `question_text/2` loaded from TSV. If a referenced question is missing, the system SHALL fail at startup.

#### Scenario: Missing question reference blocks startup
- **WHEN** a domain module defines `question_implication(q_missing, yes, [...])` but `data/questions.tsv` has no `q_missing`
- **THEN** `load_all_strings/0` throws a validation error

### Requirement: Domain modules contain only logic
After migration, domain modules (`kb/emulsions.pl`, `kb/dairy.pl`, `kb/starch.pl`, `kb/reduction.pl`, `kb/cooling.pl`) SHALL contain only causal logic, hypothesis definitions, implication tables, and observation mappings. They SHALL NOT contain `question_text/2`, `question_hint/2`, or `step/4` facts with human-readable text.

#### Scenario: Emulsions module has no hardcoded strings
- **WHEN** `kb/emulsions.pl` is inspected after migration
- **THEN** it contains no quoted string facts for questions, hints, or steps

#### Scenario: Fixes module has no hardcoded strings
- **WHEN** `kb/fixes.pl` is inspected after migration
- **THEN** it contains no quoted string facts for `fix_detail/3` or `procedural_fix/3`

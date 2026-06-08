## Purpose

Specifies the behavioral testing requirements for the emulsion diagnostic system, covering consultation paths, edge cases, derivation chains, and HTTP API behavior.

## Requirements

### Requirement: All four emulsion diagnosis paths are reachable via consultation
Each of the four emulsion root-cause hypotheses (protein_denaturation, insufficient_emulsifier, wrong_addition_order, fat_ratio_imbalance) SHALL be diagnosable through a unique question-answer sequence via `start_consultation` and `process_answer`.

#### Scenario: Diagnose protein_denaturation via consultation
- **WHEN** the user starts an emulsion consultation and answers "yes" to surface oily and "yes" to split while heating
- **THEN** the system SHALL return a completed diagnosis with `diagnosis=protein_denaturation`

#### Scenario: Diagnose insufficient_emulsifier via consultation
- **WHEN** the user starts an emulsion consultation and answers "no" to surface oily, "no" to split while heating, and "yes" to added oil slowly
- **THEN** the system SHALL return a completed diagnosis with `diagnosis=insufficient_emulsifier`

#### Scenario: Diagnose wrong_addition_order via consultation
- **WHEN** the user starts an emulsion consultation and answers "no" to surface oily, "no" to split while heating, and "no" to added oil slowly
- **THEN** the system SHALL return a completed diagnosis with `diagnosis=wrong_addition_order`

#### Scenario: Diagnose fat_ratio_imbalance via consultation
- **WHEN** the user starts an emulsion consultation and answers "yes" to surface oily, "no" to split while heating, and "yes" to more oil than liquid
- **THEN** the system SHALL return a completed diagnosis with `diagnosis=fat_ratio_imbalance`

### Requirement: Consultation flow handles edge cases
The consultation flow SHALL handle invalid inputs and session state transitions gracefully.

#### Scenario: Invalid category returns error
- **WHEN** `start_consultation` is called with an unrecognized category atom (e.g., `dairy`)
- **THEN** the system SHALL still return a valid first question (fallback to emulsion) or signal an error without crashing

#### Scenario: Answering after diagnosis completion
- **WHEN** a consultation has already reached a diagnosis and `process_answer` is called again
- **THEN** the system SHALL handle the call without crashing (either return the diagnosis again or signal that consultation is complete)

#### Scenario: Reset mid-consultation restores full hypothesis space
- **WHEN** the user has answered some questions and then calls `reset_consultation`
- **THEN** all four emulsion hypotheses SHALL be live again and a subsequent `start_consultation` SHALL produce a fresh question

### Requirement: Property derivation chains work end-to-end
The system SHALL derive emulsifier status, acidity, and fix suggestions through the full property chain without direct predicate calls to intermediate steps.

#### Scenario: Mustard derives as emulsifier through property chain
- **WHEN** the system evaluates `emulsifier(mustard)`
- **THEN** it SHALL succeed because `contains(mustard, mucilage)` and the rule `emulsifier(X) :- contains(X, mucilage)` derive it

#### Scenario: Can_fix derives through needs_property and has_derived_property
- **WHEN** the system evaluates `can_fix(broken_emulsion, mustard)`
- **THEN** it SHALL succeed through the chain: `needs_property(broken_emulsion, emulsifier)` → `has_derived_property(mustard, emulsifier)` → `emulsifier(mustard)` → `contains(mustard, mucilage)`

#### Scenario: Substitution derives through shared properties
- **WHEN** the system evaluates `can_substitute(arrowroot, cornstarch)`
- **THEN** it SHALL succeed because both share the `starch` key property

### Requirement: HTTP API endpoints handle requests correctly
The HTTP endpoints SHALL accept and return well-formed JSON and handle both valid and invalid requests.

#### Scenario: POST /start with emulsion category returns question
- **WHEN** a POST request is sent to `/start` with body `{"category": "emulsion"}`
- **THEN** the response SHALL contain `question_id`, `text`, `type`, and `hint` fields

#### Scenario: POST /start with invalid category returns error
- **WHEN** a POST request is sent to `/start` with body `{"category": "invalid"}`
- **THEN** the response SHALL return a 400 status with an error description

#### Scenario: POST /answer with valid data returns next question or diagnosis
- **WHEN** a POST request is sent to `/answer` with a valid `question_id` and `answer`
- **THEN** the response SHALL contain either a next question or a complete diagnosis with `complete=true`

#### Scenario: POST /reset clears session
- **WHEN** a POST request is sent to `/reset`
- **THEN** the response SHALL return `{"status": "reset"}` and subsequent `/start` SHALL produce a fresh consultation

#### Scenario: GET /explain after diagnosis returns chain
- **WHEN** a GET request is sent to `/explain` after a consultation has completed
- **THEN** the response SHALL contain `chains` and `fixes` arrays

#### Scenario: GET /explain before diagnosis returns error
- **WHEN** a GET request is sent to `/explain` before any diagnosis
- **THEN** the response SHALL return a 400 status with a message about no diagnosis
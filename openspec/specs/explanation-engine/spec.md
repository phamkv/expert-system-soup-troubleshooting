## Purpose
TBD

## Requirements

### Requirement: Causal chain walking from symptom to root cause
The explanation engine SHALL walk the `step/4` graph from the reported symptom to the diagnosed root cause using transitive closure, returning only the steps on the diagnosed causal path.

#### Scenario: Emulsion diagnosis shows only emulsion steps
- **WHEN** the diagnosis is `protein_denaturation` with symptom `oily_surface`
- **THEN** the explanation chain includes steps `oily_surface → broken_emulsion → loses_emulsification → protein_denaturation` and NO steps from dairy, starch, reduction, or cooling domains

#### Scenario: Dairy diagnosis shows only dairy steps
- **WHEN** the diagnosis is `casein_coagulation_acid` with symptom `grainy_texture`
- **THEN** the explanation chain includes only steps from the dairy domain's `step/4` facts

#### Scenario: Cooling diagnosis shows only cooling steps
- **WHEN** the diagnosis is `emulsifier_deactivated` with symptom `oil_layer_cold`
- **THEN** the explanation chain includes only steps from the cooling domain's `step/4` facts

### Requirement: Symptom lookup from diagnosis
The explanation engine SHALL derive the starting symptom for a diagnosis by querying `symptom(Symptom, Diagnosis)` from the domain modules. This SHALL be dispatched across all domain modules in the same way `step/4` is dispatched.

#### Scenario: Look up symptom for protein_denaturation
- **WHEN** Prolog queries `explain:symptom(Symptom, protein_denaturation)`
- **THEN** it returns `Symptom = oily_surface` from the emulsions domain

#### Scenario: Look up symptom for starch_overcooked
- **WHEN** Prolog queries `explain:symptom(Symptom, starch_overcooked)`
- **THEN** it returns `Symptom = thin_sauce` from the starch domain

### Requirement: Explanation chain filtered by diagnosis
`format_diagnosis/2` in the consultation module SHALL use `build_explanation/3` from `explain.pl` to assemble the causal chain instead of collecting all `step/4` facts from all domains via unconstrained `findall`.

#### Scenario: Diagnosed emulsion returns 3-5 steps
- **WHEN** an emulsion consultation reaches a diagnosis
- **THEN** the `explanation` field in the JSON response contains between 3 and 5 step objects (not 25)

#### Scenario: Each step in chain connects to the next
- **WHEN** the explanation chain has steps `[S1, S2, S3]`
- **THEN** `S1.to` equals `S2.from` and `S2.to` equals `S3.from`

### Requirement: Explain endpoint applies same filtering
The `/explain` API endpoint SHALL use `build_explanation/3` to assemble the chain instead of raw `findall` over all domain `step/4` facts.

#### Scenario: Explain endpoint for emulsion diagnosis
- **WHEN** a GET request to `/explain` is made after an emulsion diagnosis
- **THEN** the `chains` field contains only steps on the diagnosed causal path

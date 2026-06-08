## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Symptom dispatch across domain modules
The explain module SHALL dispatch `symptom/2` queries across all domain modules in the same pattern as `step/4` and `question_text/2`, enabling the engine to look up the symptom for any diagnosis regardless of domain.

#### Scenario: Look up symptom for cooling diagnosis
- **WHEN** Prolog queries `explain:symptom(Symptom, emulsifier_deactivated)`
- **THEN** it returns `Symptom = oil_layer_cold` from the cooling domain

#### Scenario: Look up symptom for emulsion diagnosis
- **WHEN** Prolog queries `explain:symptom(Symptom, protein_denaturation)`
- **THEN** it returns `Symptom = oily_surface` from the emulsions domain
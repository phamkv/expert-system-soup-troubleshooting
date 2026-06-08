## MODIFIED Requirements

### Requirement: Diagnosis and discovery display
When the API returns `complete: true`, the SPA SHALL display the diagnosis name, the causal chain (filtered to only the steps on the diagnosed path, 3-5 steps instead of 25), and suggested fixes that are specific to the diagnosed root cause. For diagnosis results that include `procedural_fix` entries, the SPA SHALL display a "What to do" section. Fix suggestions SHALL differ between different root causes in the same category.

#### Scenario: Diagnosis displayed with filtered causal chain
- **WHEN** the API returns a completed emulsion diagnosis
- **THEN** the frontend displays 3-5 causal steps (not 25) showing only the path from symptom to root cause

#### Scenario: Fix suggestions differ by root cause within emulsion category
- **WHEN** the diagnosis is `protein_denaturation` versus `wrong_addition_order` (both emulsion)
- **THEN** the fix suggestions are different (protein_denaturation shows heat-stable emulsifiers only; wrong_addition_order shows all emulsifiers)

#### Scenario: Diagnosis with ingredient fixes displayed
- **WHEN** the API returns a completed diagnosis with `can_fix` suggestions
- **THEN** the frontend displays the diagnosis name, filtered causal chain, and a list of ingredient suggestions with diagnosis-specific reasons

#### Scenario: Diagnosis with procedural fixes displayed
- **WHEN** the API returns a completed diagnosis with `procedural_fix` suggestions
- **THEN** the frontend displays the diagnosis name, filtered causal chain, and a "What to do" section with actionable advice
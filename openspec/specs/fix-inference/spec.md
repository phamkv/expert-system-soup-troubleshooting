## Purpose
TBD

## Requirements

### Requirement: Property-based fix discovery via contraindication rules
The fix inference module SHALL derive `can_fix/2` from property matching and contraindication rules, not from explicit per-pair whitelists. An ingredient SHALL be a valid fix candidate if it has a derived property matching the diagnosis's `needs_property/2` requirement AND is not contraindicated for that specific diagnosis.

#### Scenario: New emulsifier auto-discovered as fix
- **WHEN** a new ingredient has `emulsifier(NewIngredient)` derived from `contains/2` composition
- **THEN** `can_fix(protein_denaturation, NewIngredient)` succeeds without adding any explicit compatible_with or can_fix fact

#### Scenario: Contraindicated ingredient excluded
- **WHEN** `contraindicated(lemon_juice, casein_coagulation_acid)` is defined (acid worsens acid-caused curdling)
- **THEN** `can_fix(casein_coagulation_acid, lemon_juice)` fails even though lemon_juice is acidic

### Requirement: Contraindication rules
The fix inference module SHALL define `contraindicated/2` rules that block ingredient suggestions that would worsen the specific diagnosis. These rules SHALL be negative (block by default compatibility) and session-context-aware.

#### Scenario: Acid contraindicated in acid-caused curdling
- **WHEN** the diagnosis is `casein_coagulation_acid` and an ingredient is acidic
- **THEN** `contraindicated(AcidIngredient, casein_coagulation_acid)` succeeds

#### Scenario: More oil contraindicated in fat ratio imbalance
- **WHEN** the diagnosis is `fat_ratio_imbalance` and an ingredient has high fat content
- **THEN** `contraindicated(HighFatIngredient, fat_ratio_imbalance)` succeeds

#### Scenario: Heat-destroyed emulsifier contraindicates re-adding same emulsifier
- **WHEN** the diagnosis is `protein_denaturation` and the ingredient is egg_yolk
- **THEN** `contraindicated(egg_yolk, protein_denaturation)` succeeds because the same emulsifier will denature again under the same heat conditions

### Requirement: Diagnosis-keyed property requirements
`needs_property/2` SHALL be keyed to specific diagnosis atoms, not coarse problem types. Each diagnosis SHALL declare which derived properties an ingredient must have to qualify as a fix.

#### Scenario: Protein denaturation needs a heat-stable emulsifier
- **WHEN** Prolog queries `needs_property(protein_denaturation, Property)`
- **THEN** it returns a property that identifies heat-stable emulsifiers (e.g., `heat_stable_emulsifier`)

#### Scenario: Wrong addition order needs emulsifier
- **WHEN** Prolog queries `needs_property(wrong_addition_order, Property)`
- **THEN** it returns `emulsifier` (any emulsifier can fix re-emulsification after improper addition)

#### Scenario: Starch overcooked needs starch
- **WHEN** Prolog queries `needs_property(starch_overcooked, Property)`
- **THEN** it returns `starch` (needs fresh starch to replace what broke down)

### Requirement: Diagnosis-keyed fix details
`fix_detail/3` SHALL be keyed to `(Ingredient, Diagnosis)` pairs so that the explanation of why an ingredient works is specific to the root cause, not generic per problem type.

#### Scenario: Mustard fix detail differs between emulsion diagnoses
- **WHEN** Prolog queries `fix_detail(mustard, protein_denaturation, DetailP)` and `fix_detail(mustard, wrong_addition_order, DetailW)`
- **THEN** `DetailP` explains that mustard is a heat-stable emulsifier that won't denature at cooking temperatures, while `DetailW` explains that mustard can re-emulsify the sauce when whisked in slowly

#### Scenario: Cornstarch fix detail for starch overcooked
- **WHEN** Prolog queries `fix_detail(cornstarch, starch_overcooked, Detail)`
- **THEN** `Detail` explains that fresh starch replaces what broke down from overcooking

### Requirement: Compatible_with whitelist removed
The `compatible_with/2` predicate SHALL be removed from `fixes.pl`. All compatibility filtering SHALL be handled by contraindication rules.

#### Scenario: No compatible_with facts exist
- **WHEN** Prolog queries `fixes:compatible_with(_, _)`
- **THEN** it fails (predicate no longer exists)

### Requirement: can_fix uses contraindication check
`can_fix/2` SHALL be defined as: an ingredient can fix a diagnosis if the ingredient has a derived property matching the diagnosis's `needs_property` requirement AND the ingredient is not contraindicated for that diagnosis.

#### Scenario: can_fix derives mustard for wrong_addition_order
- **WHEN** Prolog queries `can_fix(wrong_addition_order, mustard)`
- **THEN** it succeeds because `needs_property(wrong_addition_order, emulsifier)` and `emulsifier(mustard)` and `\+ contraindicated(mustard, wrong_addition_order)`

#### Scenario: can_fix blocks egg_yolk for protein_denaturation
- **WHEN** Prolog queries `can_fix(protein_denaturation, egg_yolk)`
- **THEN** it fails because `contraindicated(egg_yolk, protein_denaturation)` (same emulsifier will denature again)

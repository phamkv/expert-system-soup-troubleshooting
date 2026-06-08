## MODIFIED Requirements

### Requirement: Fix derivation rules
The knowledge base SHALL define `can_fix/2` rules that derive which ingredients can fix a **diagnosis** from property requirements and contraindication rules, not from lookup tables. The `can_fix/2` predicate SHALL accept a **diagnosis atom** (e.g., `protein_denaturation`) as its first argument instead of a problem type.

#### Scenario: Mustard can fix wrong addition order
- **WHEN** Prolog queries `can_fix(wrong_addition_order, mustard)`
- **THEN** it succeeds because `needs_property(wrong_addition_order, emulsifier)` and `emulsifier(mustard)` is derived and mustard is not contraindicated

#### Scenario: Mustard can fix insufficient emulsifier
- **WHEN** Prolog queries `can_fix(insufficient_emulsifier, mustard)`
- **THEN** it succeeds because `needs_property(insufficient_emulsifier, emulsifier)` and `emulsifier(mustard)` is derived and mustard is not contraindicated

#### Scenario: Egg yolk cannot fix protein denaturation
- **WHEN** Prolog queries `can_fix(protein_denaturation, egg_yolk)`
- **THEN** it fails because `contraindicated(egg_yolk, protein_denaturation)` (same emulsifier will denature again under same heat)

## REMOVED Requirements

### Requirement: Compatible ingredients for new problem types
**Reason**: Replaced by contraindication-based inference. The `compatible_with/2` whitelist defeated property-based discovery by requiring explicit per-pair wiring.
**Migration**: All compatibility filtering is now handled by `contraindicated/2` rules in `fixes.pl`. Ingredients that were on the whitelist are now automatically discovered via `needs_property` + `has_derived_property`; those that were excluded are now blocked by explicit contraindication rules.

### Requirement: Procedural fix support
**Reason**: Re-keyed to diagnosis atoms instead of problem types. The requirement is not removed but the predicate signature changes — `procedural_fix/3` now uses specific diagnosis atoms (e.g., `over_reduction_scorching`) not coarse problem types.
**Migration**: Existing `procedural_fix/3` facts already use some diagnosis atoms. Ensure all use diagnosis atoms consistently.

## ADDED Requirements

### Requirement: Contraindication rules for fix filtering
The `fixes.pl` module SHALL define `contraindicated/2` rules that block ingredient suggestions that would worsen a specific diagnosis. Contraindications SHALL be defined as Prolog rules, not lookup tables, so new ingredients are automatically checked against contraindication logic.

#### Scenario: Acidic ingredient contraindicated for acid-caused curdling
- **WHEN** Prolog queries `contraindicated(lemon_juice, casein_coagulation_acid)`
- **THEN** it succeeds because lemon_juice is acidic and the diagnosis was acid-induced curdling

#### Scenario: High-fat ingredient contraindicated for fat ratio imbalance
- **WHEN** Prolog queries `contraindicated(butter, fat_ratio_imbalance)`
- **THEN** it succeeds because butter has high fat content and the diagnosis was excess fat

### Requirement: Diagnosis-keyed needs_property
The `fixes.pl` module SHALL define `needs_property/2` keyed to specific diagnosis atoms instead of coarse problem types, enabling different root causes to require different ingredient properties.

#### Scenario: Different emulsion diagnoses need different properties
- **WHEN** Prolog queries `needs_property(protein_denaturation, P1)` and `needs_property(wrong_addition_order, P2)`
- **THEN** `P1` may be `heat_stable_emulsifier` while `P2` is `emulsifier` — protein denaturation specifically needs a heat-stable emulsifier

#### Scenario: Starch overcooked needs fresh starch
- **WHEN** Prolog queries `needs_property(starch_overcooked, Property)`
- **THEN** it returns `starch` (fresh starch to replace what broke down)

### Requirement: Diagnosis-keyed fix_detail
The `fixes.pl` module SHALL define `fix_detail/3` keyed to `(Ingredient, Diagnosis)` pairs, providing diagnosis-specific explanations of why each fix works.

#### Scenario: Different explanation for same ingredient, different diagnosis
- **WHEN** Prolog queries `fix_detail(mustard, wrong_addition_order, D1)` and `fix_detail(mustard, insufficient_emulsifier, D2)`
- **THEN** `D1` mentions re-emulsification technique while `D2` mentions adding the missing emulsifier

### Requirement: Diagnoses with no ingredient fixes use procedural_fix
The `fixes.pl` module SHALL define `procedural_fix/3` facts for diagnoses that cannot be fixed by adding ingredients. These SHALL be keyed to specific diagnosis atoms.

#### Scenario: Over-reduction scorching has procedural fix
- **WHEN** Prolog queries `procedural_fix(over_reduction_scorching, Action, Detail)`
- **THEN** it returns an actionable recommendation about the irreparable burned residue

#### Scenario: Under-reduction insufficient time has procedural fix
- **WHEN** Prolog queries `procedural_fix(under_reduction_insufficient_time, Action, Detail)`
- **THEN** it returns a recommendation to continue simmering

### Requirement: Heat-stable emulsifier derived property
The knowledge base SHALL derive `heat_stable_emulsifier/1` from composition: an ingredient is a heat-stable emulsifier if it contains an emulsifying agent (lecithin, mucilage) AND does NOT contain a protein that denatures at cooking temperatures. This Enables `can_fix/2` to distinguish between emulsifiers that survive heat and those that don't.

#### Scenario: Mustard is derived as heat-stable emulsifier
- **WHEN** Prolog queries `heat_stable_emulsifier(mustard)`
- **THEN** it succeeds because `contains(mustard, mucilage)` and mustard has no albumin/casein that denatures

#### Scenario: Egg yolk is NOT a heat-stable emulsifier
- **WHEN** Prolog queries `heat_stable_emulsifier(egg_yolk)`
- **THEN** it fails because `contains(egg_yolk, albumin)` and `denatures_at(albumin, 65)`
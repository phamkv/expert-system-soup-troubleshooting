## MODIFIED Requirements

### Requirement: Base facts for ingredient composition
The knowledge base SHALL define `contains/2` facts mapping ingredients to their chemical components. P2 adds composition facts for ingredients needed by dairy, starch, reduction, and cooling domains: `contains(vinegar, acetic_acid)`, `contains(flour, amylose)`, `contains(flour, amylopectin)`, `contains(cornstarch, amylose)`, `contains(cornstarch, amylopectin)`, `contains(arrowroot, amylose)`, `contains(arrowroot, amylopectin)`, `contains(gelatin, collagen)`, `contains(milk, casein)`, `contains(milk, milk_fat)`.

#### Scenario: Query dairy ingredient composition
- **WHEN** Prolog queries `contains(milk, X)`
- **THEN** it returns `casein` and `milk_fat`

#### Scenario: Query starch ingredient composition
- **WHEN** Prolog queries `contains(flour, X)`
- **THEN** it returns `amylose` and `amylopectin`

### Requirement: Derived property rules for coagulators
The knowledge base SHALL derive `coagulator/1` from composition facts: an ingredient is a coagulator if it contains a protein that can coagulate (casein, albumin). This MUST be derived, not hardcoded.

#### Scenario: Milk is NOT derived as coagulator (it contains casein which IS a protein that coagulates)
- **WHEN** Prolog queries `coagulator(milk)`
- **THEN** it succeeds because `contains(milk, casein)` and `protein(casein)` and the coagulator rule derives it

### Requirement: Property-based fix derivation extended for new problem types
The `fixes.pl` module SHALL define `needs_property/2` entries for curdled dairy, lumpy sauce, and separation after cooling problems, enabling `can_fix/2` to derive ingredient suggestions for these problem types via property reasoning.

#### Scenario: Starch can fix lumpy sauce
- **WHEN** Prolog queries `can_fix(lumpy_sauce, cornstarch)`
- **THEN** it succeeds if `needs_property(lumpy_sauce, starch)` and `starch(cornstarch)` are both true

#### Scenario: Emulsifier can fix separation after cooling
- **WHEN** Prolog queries `can_fix(separation_after_cooling, mustard)`
- **THEN** it succeeds if `needs_property(separation_after_cooling, emulsifier)` and `emulsifier(mustard)` are both true

### Requirement: Procedural fix support
The `fixes.pl` module SHALL define `procedural_fix/3` facts for problems that cannot be fixed by adding ingredients. These provide actionable advice rather than ingredient suggestions.

#### Scenario: Over-reduction has procedural fix
- **WHEN** Prolog queries `procedural_fix(over_reduction, Action, Detail)`
- **THEN** it returns an actionable recommendation like "Start over with fresh ingredients"

#### Scenario: Under-reduction has procedural fix
- **WHEN** Prolog queries `procedural_fix(under_reduction, Action, Detail)`
- **THEN** it returns an actionable recommendation like "Continue simmering to reduce further"

### Requirement: Compatible ingredients for new problem types
The `fixes.pl` module SHALL define `compatible_with/2` facts for ingredient-problem compatibility for curdled dairy, lumpy sauce, and separation after cooling.

#### Scenario: Cream is compatible with lumpy sauce
- **WHEN** Prolog queries `compatible_with(cream, lumpy_sauce)`
- **THEN** it succeeds

#### Scenario: Mustard is compatible with separation after cooling
- **WHEN** Prolog queries `compatible_with(mustard, separation_after_cooling)`
- **THEN** it succeeds

### Requirement: Fix details for new problem types
The `fixes.pl` module SHALL define `fix_detail/3` facts providing human-readable descriptions of why each suggested fix works and how to apply it for curdled dairy, lumpy sauce, and separation after cooling.

#### Scenario: Fix detail for cream fixing lumpy sauce
- **WHEN** Prolog queries `fix_detail(cream, lumpy_sauce, Detail)`
- **THEN** `Detail` is a non-empty string explaining how cream helps fix lumpy sauce

#### Scenario: Fix detail for mustard fixing separation after cooling
- **WHEN** Prolog queries `fix_detail(mustard, separation_after_cooling, Detail)`
- **THEN** `Detail` is a non-empty string explaining how mustard's emulsifying properties help

## ADDED Requirements

### Requirement: Sauce type facts for new categories
The knowledge base SHALL define `sauce_type/2` facts mapping sauce names to their categories, including dairy, starch-thickened, and reduced sauce types already in `core.pl`, plus any additional ones needed for the new domains.

#### Scenario: Cream sauce is categorized as dairy
- **WHEN** Prolog queries `sauce_type(cream_sauce, dairy)`
- **THEN** it succeeds (already exists from P1)
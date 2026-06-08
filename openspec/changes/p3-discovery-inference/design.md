## Context

P2 delivered six domain modules with deep hypothesis spaces, but three architectural flaws undermine the system's core promise of "knowledge discovery from first principles":

1. **Explanation dumps all steps**: `format_diagnosis/2` uses `findall` over `explain:step/4` with zero constraints, collecting all 25 steps from all 5 domains. The existing `build_explanation/3` in `explain.pl` already walks the causal path correctly but is never called.

2. **fixes.pl is a lookup table**: `compatible_with/2` is an 18-entry explicit whitelist that defeats property-based inference. Adding a new emulsifier to `ingredients.pl` won't surface as a fix unless someone also hardcodes a `compatible_with` pair. The real inference in `can_fix/2` is only 1 hop of derivation sandwiched between 2 hops of lookup.

3. **Diagnoses collapse to same fixes**: `diagnosis_problem/2` maps multiple hypotheses to one problem type (emulsion: 4→1, cooling: 4→1). Since fixes are keyed to problem types, all hypotheses within a category get identical suggestions. The diagnostic specificity gained through 3-4 questions is discarded.

## Goals / Non-Goals

**Goals:**
- Show only the relevant causal chain in the discovery view (3-5 steps per diagnosis, not 25)
- Enable property-based fix discovery so any ingredient matching the required properties auto-surfaces
- Make fix suggestions diagnosis-specific so different root causes get different advice
- Preserve backward compatibility with the API contract (JSON structure stays the same)

**Non-Goals:**
- Multi-user session scoping (future)
- Undo/retract last observation (future)
- New domain modules or new hypotheses
- Changing the question selection algorithm
- Changing the API endpoint structure

## Decisions

### D1: Use `build_explanation/3` as the primary path, remove raw `findall`

The existing `build_explanation/3` in `engine/explain.pl` (lines 22-38) already walks the causal chain from symptom to root cause via transitive closure. Wire `format_diagnosis/2` and `get_explanation/2` through it instead of doing a raw `findall` over `explain:step/4`.

**Implementation**: `format_diagnosis/2` looks up the symptom from `symptom/2` for the current category, then calls `build_explanation(Symptom, Diagnosis, Steps)` and maps the `step/4` terms to JSON. The discovery view shows only the 3-5 steps on the diagnosed path.

**Alternative considered**: Filtering after the fact (collect all, then filter). Rejected because `build_explanation/3` already does it correctly and more efficiently.

### D2: Replace `compatible_with/2` whitelist with `contraindicated/2` rules

Instead of listing every valid (ingredient, problem) pair, define rules for when an ingredient is **not** compatible. Default is compatible; only explicit contraindications block a candidate.

```prolog
can_fix(Diagnosis, Ingredient) :-
    needs_property(Diagnosis, Property),
    has_derived_property(Ingredient, Property),
    \+ contraindicated(Ingredient, Diagnosis).
```

Contraindication rules:
- `contraindicated(Ingredient, Diagnosis)` when adding that ingredient would worsen the specific root cause (e.g., adding an emulsifier to `fat_ratio_imbalance` adds more oil-phase material; adding acid to an already-acidic context)
- `contraindicated(Ingredient, Diagnosis)` when the ingredient's properties conflict with the specific diagnosis (e.g., egg yolk for `starch_overcooked` — a coagulator added to already-broken-down starch will just curdle)

**Alternative considered**: Full property-based compatibility (infer compatible from shared properties). Rejected because compatibility is fundamentally about what NOT to do in a specific context — it's easier to express as negative rules than to enumerate all valid combinations from positive properties.

### D3: Key `can_fix/2`, `needs_property/2`, `fix_detail/3`, `procedural_fix/3` to diagnosis atoms

Remove the `diagnosis_problem/2` indirection layer. `can_fix/2` accepts a diagnosis atom (e.g., `protein_denaturation`) instead of a problem type (e.g., `broken_emulsion`). This gives every hypothesis its own fix suggestions.

**Migration**: For each current `needs_property(ProblemType, Property)` fact, create one `needs_property(Diagnosis, Property)` fact per hypothesis that mapped to that problem type. Same for `fix_detail/3`. `procedural_fix/3` already uses some diagnosis atoms — complete the migration.

**Alternative considered**: Keep `diagnosis_problem/2` but add diagnosis-specific overrides. Rejected because it adds complexity without benefit — the mapping is static and many-to-one, so removing it entirely is simpler.

### D4: Symptom lookup for explanation chain

`build_explanation/3` needs the symptom atom as a starting point. Add a helper that finds the symptom for the current category's diagnosis by querying `symptom(Symptom, Diagnosis)` from the domain module.

**Approach**: `explain.pl` dispatches `symptom/2` across domain modules (like it already dispatches `step/4`). `format_diagnosis/2` calls this to get the symptom before calling `build_explanation/3`.

## Risks / Trade-offs

- **[Contraindication completeness]** → If we miss a contraindication rule, an inappropriate ingredient could be suggested. Mitigation: start with known safe contraindications from domain knowledge; the whitelist was 18 pairs, so contraindication rules will be fewer and easier to reason about.
- **[Explanation chain assumes single symptom path]** → `build_explanation/3` walks one path from symptom to root cause. If a diagnosis appears in multiple symptom chains (e.g., emulsifier_deactivated appears under oil_layer_cold AND potentially under another symptom), we need to pick the right chain. Mitigation: use the symptom from the domain's `symptom/2` mapping for the current category.
- **[Breaking change to can_fix/2 signature]** → All tests and engine code calling `can_fix/2` need updating. Mitigation: mechanical rename; the logic stays the same, just keyed to diagnosis atoms.
- **[Proliferation of needs_property entries]** → One entry per diagnosis instead of one per problem type means more facts. Mitigation: many diagnoses share the same property needs (e.g., all emulsion diagnoses need emulsifier); group via rule rather than duplicating facts.
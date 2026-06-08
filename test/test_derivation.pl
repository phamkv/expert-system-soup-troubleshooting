:- module(test_derivation, []).
:- use_module(library(plunit)).
:- use_module(kb(ingredients)).
:- use_module(kb(core)).
:- use_module(kb(fixes)).

:- begin_tests(derivation).

test(emulsifier_mustard_derives_from_contains) :-
    ingredients:contains(mustard, mucilage),
    core:emulsifier(mustard).

test(emulsifier_egg_yolk_derives_from_contains) :-
    ingredients:contains(egg_yolk, lecithin),
    core:emulsifier(egg_yolk).

test(acidic_lemon_juice_derives_from_contains) :-
    ingredients:contains(lemon_juice, citric_acid),
    core:acidic(lemon_juice).

test(can_fix_mustard_derives_through_property_chain) :-
    fixes:needs_property(wrong_addition_order, emulsifier),
    fixes:has_derived_property(mustard, emulsifier),
    \+ fixes:contraindicated(mustard, wrong_addition_order),
    fixes:can_fix(wrong_addition_order, mustard).

test(can_fix_egg_yolk_contraindicated_for_protein_denaturation) :-
    core:emulsifier(egg_yolk),
    fixes:contraindicated(egg_yolk, protein_denaturation),
    \+ fixes:can_fix(protein_denaturation, egg_yolk).

test(denaturation_derivates_from_threshold) :-
    ingredients:denatures_at(albumin, 65),
    ingredients:contains(egg_yolk, albumin),
    core:protein(albumin).

test(thickener_derives_from_starch) :-
    core:starch(flour),
    core:thickener(flour).

test(key_emulsifier_lookup) :-
    ingredients:key_emulsifier(hollandaise, egg_yolk).

test(can_substitute_arrowroot_for_cornstarch) :-
    fixes:key_properties(cornstarch, [starch]),
    fixes:shares_all_key_properties(arrowroot, cornstarch),
    fixes:can_substitute(arrowroot, cornstarch).

test(substitution_fails_for_incompatible) :-
    fixes:key_properties(cornstarch, [starch]),
    \+ fixes:shares_all_key_properties(lemon_juice, cornstarch).

test(milk_contains_casein) :-
    ingredients:contains(milk, casein).

test(milk_contains_milk_fat) :-
    ingredients:contains(milk, milk_fat).

test(vinegar_contains_acetic_acid) :-
    ingredients:contains(vinegar, acetic_acid).

test(flour_is_starch) :-
    ingredients:contains(flour, amylose),
    core:starch(flour).

test(cornstarch_is_starch) :-
    ingredients:contains(cornstarch, amylose),
    core:starch(cornstarch).

test(gelatin_contains_collagen) :-
    ingredients:contains(gelatin, collagen).

test(milk_is_coagulator) :-
    core:coagulator(milk).

test(egg_yolk_is_coagulator) :-
    core:coagulator(egg_yolk).

test(can_fix_casein_coagulation_heat) :-
    fixes:can_fix(casein_coagulation_heat, _Ingredient).

test(can_fix_dry_starch_in_hot_liquid) :-
    fixes:can_fix(dry_starch_in_hot_liquid, _Ingredient).

test(can_fix_emulsifier_deactivated) :-
    fixes:can_fix(emulsifier_deactivated, _Ingredient).

test(procedural_fix_over_reduction_scorching) :-
    fixes:procedural_fix(over_reduction_scorching, _Action, _Detail).

test(procedural_fix_under_reduction_insufficient_time) :-
    fixes:procedural_fix(under_reduction_insufficient_time, _Action, _Detail).

test(heat_stable_emulsifier_mustard) :-
    core:heat_stable_emulsifier(mustard).

test(heat_stable_emulsifier_not_egg_yolk) :-
    \+ core:heat_stable_emulsifier(egg_yolk).

test(contraindicated_acid_in_acid_curdling) :-
    fixes:contraindicated(lemon_juice, casein_coagulation_acid).

test(contraindicated_fat_in_fat_imbalance) :-
    fixes:contraindicated(butter, fat_ratio_imbalance).

:- end_tests(derivation).
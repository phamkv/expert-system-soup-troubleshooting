:- module(test_derivation, []).
:- use_module(library(plunit)).
:- use_module(kb(ingredients)).
:- use_module(kb(core)).
:- use_module(kb(emulsions)).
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
    fixes:needs_property(broken_emulsion, emulsifier),
    fixes:has_derived_property(mustard, emulsifier),
    fixes:compatible_with(mustard, broken_emulsion),
    fixes:can_fix(broken_emulsion, mustard).

test(can_fix_egg_yolk_derives_through_property_chain) :-
    core:emulsifier(egg_yolk),
    fixes:compatible_with(egg_yolk, broken_emulsion),
    fixes:can_fix(broken_emulsion, egg_yolk).

test(denaturation_derivates_from_threshold) :-
    ingredients:denatures_at(albumin, 65),
    ingredients:contains(egg_yolk, albumin),
    core:protein(albumin),
    emulsions:denatures(egg_yolk, 75).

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

:- end_tests(derivation).
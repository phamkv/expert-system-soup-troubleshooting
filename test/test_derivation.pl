:- module(test_derivation, []).
:- use_module(library(plunit)).
:- use_module(load).
:- use_module(kb(ingredients)).
:- use_module(kb(core)).
:- use_module(kb(emulsions)).
:- use_module(kb(fixes)).

:- begin_tests(derivation).

test(emulsifier_mustard) :-
    ingredients:contains(mustard, mucilage),
    core:emulsifier(mustard).

test(emulsifier_egg_yolk) :-
    ingredients:contains(egg_yolk, lecithin),
    core:emulsifier(egg_yolk).

test(acidic_lemon_juice) :-
    ingredients:contains(lemon_juice, citric_acid),
    core:acidic(lemon_juice).

test(can_fix_mustard) :-
    fixes:needs_property(broken_emulsion, emulsifier),
    core:emulsifier(mustard),
    fixes:compatible_with(mustard, broken_emulsion),
    fixes:can_fix(broken_emulsion, mustard).

test(can_fix_egg_yolk) :-
    core:emulsifier(egg_yolk),
    fixes:compatible_with(egg_yolk, broken_emulsion),
    fixes:can_fix(broken_emulsion, egg_yolk).

test(derives_denaturation) :-
    ingredients:denatures_at(albumin, 65),
    ingredients:contains(egg_yolk, albumin),
    core:protein(albumin),
    emulsions:denatures(egg_yolk, 75).

test(thickener_from_starch) :-
    core:starch(flour),
    core:thickener(flour).

test(key_emulsifier_hollandaise) :-
    ingredients:key_emulsifier(hollandaise, egg_yolk).

:- end_tests(derivation).
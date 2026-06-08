:- module(test_derivation, []).
:- use_module(library(plunit)).

:- begin_tests(derivation).

test(emulsifier_mustard) :-
    contains(mustard, mucilage),
    emulsifier(mustard).

test(emulsifier_egg_yolk) :-
    contains(egg_yolk, lecithin),
    emulsifier(egg_yolk).

test(acidic_lemon_juice) :-
    contains(lemon_juice, citric_acid),
    acidic(lemon_juice).

test(acidic_vinegar) :-
    contains(vinegar, acetic_acid),
    acidic(vinegar).

test(can_fix_broken_emulsion_mustard) :-
    needs_property(broken_emulsion, emulsifier),
    emulsifier(mustard),
    compatible_with(mustard, broken_emulsion),
    can_fix(broken_emulsion, mustard).

test(can_fix_broken_emulsion_egg_yolk) :-
    emulsifier(egg_yolk),
    compatible_with(egg_yolk, broken_emulsion),
    can_fix(broken_emulsion, egg_yolk).

test(derives_denaturation) :-
    denatures_at(albumin, 65),
    contains(egg_yolk, albumin),
    protein(albumin),
    denatures(egg_yolk, 75).

test(loses_emulsification_under_heat) :-
    emulsifier(egg_yolk),
    denatures(egg_yolk, 75),
    loses_emulsification(egg_yolk, 75).

test(thickener_from_starch) :-
    starch(flour),
    thickener(flour).

test(key_emulsifier_hollandaise) :-
    key_emulsifier(hollandaise, egg_yolk).

:- end_tests(derivation).
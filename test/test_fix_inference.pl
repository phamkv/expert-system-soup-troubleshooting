:- module(test_fix_inference, []).
:- use_module(library(plunit)).
:- use_module(kb(fixes)).
:- use_module(kb(core)).
:- use_module(kb(ingredients)).

:- begin_tests(fix_inference).

test(can_fix_wrong_addition_order_mustard) :-
    fixes:can_fix(wrong_addition_order, mustard).

test(can_fix_protein_denaturation_egg_yolk_fails) :-
    \+ fixes:can_fix(protein_denaturation, egg_yolk).

test(can_fix_protein_denaturation_mustard) :-
    fixes:can_fix(protein_denaturation, mustard).

test(contraindicated_lemon_juice_acid_curdling) :-
    fixes:contraindicated(lemon_juice, casein_coagulation_acid).

test(contraindicated_butter_fat_ratio_imbalance) :-
    fixes:contraindicated(butter, fat_ratio_imbalance).

test(contraindicated_egg_yolk_protein_denaturation) :-
    fixes:contraindicated(egg_yolk, protein_denaturation).

test(can_fix_derives_from_properties_not_whitelist) :-
    fixes:can_fix(wrong_addition_order, mustard),
    core:emulsifier(mustard),
    \+ fixes:contraindicated(mustard, wrong_addition_order).

test(fix_detail_differs_between_emulsion_diagnoses) :-
    fixes:fix_detail(mustard, wrong_addition_order, Detail1),
    fixes:fix_detail(mustard, protein_denaturation, Detail2),
    Detail1 \= Detail2.

test(procedural_fix_over_reduction_scorching) :-
    fixes:procedural_fix(over_reduction_scorching, _, _).

test(procedural_fix_over_reduction_concentration) :-
    fixes:procedural_fix(over_reduction_concentration, _, _).

test(heat_stable_emulsifier_mustard) :-
    core:heat_stable_emulsifier(mustard).

test(heat_stable_emulsifier_egg_yolk_fails) :-
    \+ core:heat_stable_emulsifier(egg_yolk).

:- end_tests(fix_inference).
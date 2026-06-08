:- module(fixes, [
    can_fix/2,
    needs_property/2,
    has_derived_property/2,
    contraindicated/2,
    can_substitute/2,
    shares_all_key_properties/2,
    key_properties/2,
    fix_detail/3,
    procedural_fix/3
]).

:- multifile fix_detail/3.
:- multifile procedural_fix/3.

:- dynamic fix_detail/3.
:- dynamic procedural_fix/3.

:- use_module(kb(core)).
:- use_module(kb(ingredients)).
:- use_module(server(session)).

can_fix(Diagnosis, Ingredient) :-
    needs_property(Diagnosis, Property),
    has_derived_property(Ingredient, Property),
    \+ contraindicated(Ingredient, Diagnosis).

needs_property(protein_denaturation, heat_stable_emulsifier).
needs_property(insufficient_emulsifier, emulsifier).
needs_property(wrong_addition_order, emulsifier).
needs_property(fat_ratio_imbalance, emulsifier).
needs_property(casein_coagulation_heat, emulsifier).
needs_property(casein_coagulation_acid, emulsifier).
needs_property(inadequate_reduction, starch).
needs_property(excess_fat_content, emulsifier).
needs_property(low_fat_content, emulsifier).
needs_property(dry_starch_in_hot_liquid, starch).
needs_property(insufficient_stirring, starch).
needs_property(undercooked_starch, starch).
needs_property(starch_overcooked, starch).
needs_property(wrong_starch_type, starch).
needs_property(under_reduction_insufficient_time, starch).
needs_property(under_reduction_wrong_liquid_ratio, starch).
needs_property(fat_solidification, emulsifier).
needs_property(emulsifier_deactivated, emulsifier).
needs_property(insufficient_emulsifier_cold, emulsifier).
needs_property(improper_cooling_rate, emulsifier).

has_derived_property(X, emulsifier) :- emulsifier(X).
has_derived_property(X, starch) :- starch(X).
has_derived_property(X, acid) :- acidic(X).
has_derived_property(X, heat_stable_emulsifier) :- heat_stable_emulsifier(X).

contraindicated(Ingredient, casein_coagulation_acid) :-
    acidic(Ingredient).
contraindicated(Ingredient, fat_ratio_imbalance) :-
    fat_content(Ingredient, high).
contraindicated(egg_yolk, protein_denaturation).
contraindicated(_Ingredient, over_reduction_scorching).
contraindicated(_Ingredient, over_reduction_concentration).

can_substitute(X, Y) :-
    shares_all_key_properties(X, Y),
    \+ incompatible(X, Y).
can_substitute(X, Z) :-
    can_substitute(X, Y),
    can_substitute(Y, Z),
    \+ incompatible(X, Z).

shares_all_key_properties(X, Y) :-
    key_properties(Y, Props),
    forall(member(P, Props), has_derived_property(X, P)).

key_properties(cornstarch, [starch]).
key_properties(arrowroot, [starch]).
key_properties(flour, [starch]).

incompatible(lemon_juice, broken_emulsion) :-
    observed(acid_ingredient, _),
    acidic(_).
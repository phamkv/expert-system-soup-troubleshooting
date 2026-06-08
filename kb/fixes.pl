:- module(fixes, [
    can_fix/2,
    needs_property/2,
    has_derived_property/2,
    compatible_with/2,
    can_substitute/2,
    shares_all_key_properties/2,
    key_properties/2,
    fix_detail/3
]).

:- use_module(kb(core)).
:- use_module(kb(ingredients)).
:- use_module(server(session)).

can_fix(Problem, Ingredient) :-
    needs_property(Problem, Property),
    has_derived_property(Ingredient, Property),
    compatible_with(Ingredient, Problem).

needs_property(broken_emulsion, emulsifier).

has_derived_property(X, emulsifier) :- emulsifier(X).
has_derived_property(X, starch) :- starch(X).
has_derived_property(X, acid) :- acidic(X).

compatible_with(mustard, broken_emulsion).
compatible_with(egg_yolk, broken_emulsion).
compatible_with(lemon_juice, broken_emulsion) :-
    \+ already_acidic_context.

already_acidic_context :-
    observed(acid_ingredient, _),
    acidic(_).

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
    already_acidic_context.

% Fix details for the discovery view
fix_detail(mustard, broken_emulsion,
    'Contains mucilage, a natural emulsifier that can rebind oil and water phases. Whisk 1 tsp Dijon mustard into the broken sauce over low heat.').
fix_detail(egg_yolk, broken_emulsion,
    'Contains lecithin -- the same emulsifier that was destroyed. Start with a fresh yolk and slowly whisk the broken sauce into it.').
fix_detail(lemon_juice, broken_emulsion,
    'Its acidity can help re-establish the emulsion interface. Add a few drops while whisking vigorously.').
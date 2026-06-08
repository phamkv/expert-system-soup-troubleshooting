:- module(fixes, [
    can_fix/2,
    needs_property/2,
    has_derived_property/2,
    compatible_with/2,
    can_substitute/2,
    shares_all_key_properties/2,
    key_properties/2,
    fix_detail/3,
    procedural_fix/3
]).

:- use_module(kb(core)).
:- use_module(kb(ingredients)).
:- use_module(server(session)).

can_fix(Problem, Ingredient) :-
    needs_property(Problem, Property),
    has_derived_property(Ingredient, Property),
    compatible_with(Ingredient, Problem).

needs_property(broken_emulsion, emulsifier).
needs_property(curdled_dairy, emulsifier).
needs_property(lumpy_sauce, starch).
needs_property(separation_after_cooling, emulsifier).

has_derived_property(X, emulsifier) :- emulsifier(X).
has_derived_property(X, starch) :- starch(X).
has_derived_property(X, acid) :- acidic(X).

compatible_with(mustard, broken_emulsion).
compatible_with(egg_yolk, broken_emulsion).
compatible_with(lemon_juice, broken_emulsion) :-
    \+ already_acidic_context.

compatible_with(cream, curdled_dairy).
compatible_with(mustard, curdled_dairy).
compatible_with(egg_yolk, curdled_dairy).

compatible_with(flour, lumpy_sauce).
compatible_with(cornstarch, lumpy_sauce).

compatible_with(egg_yolk, separation_after_cooling).
compatible_with(mustard, separation_after_cooling).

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

procedural_fix(over_reduction,
    'Start over with fresh ingredients',
    'Over-reduced sauce has concentrated flavors to the point of bitterness. The solvent (water) has evaporated too much, concentrating salts and bitter compounds. This is irreversible -- add fresh liquid and rebuild the sauce.').
procedural_fix(under_reduction,
    'Continue simmering to reduce further',
    'Under-reduced sauce has too much water remaining. Simmer uncovered for longer to evaporate excess liquid and concentrate flavors. Stir occasionally to prevent scorching.').

fix_detail(mustard, broken_emulsion,
    'Contains mucilage, a natural emulsifier that can rebind oil and water phases. Whisk 1 tsp Dijon mustard into the broken sauce over low heat.').
fix_detail(egg_yolk, broken_emulsion,
    'Contains lecithin -- the same emulsifier that was destroyed. Start with a fresh yolk and slowly whisk the broken sauce into it.').
fix_detail(lemon_juice, broken_emulsion,
    'Its acidity can help re-establish the emulsion interface. Add a few drops while whisking vigorously.').

fix_detail(cream, curdled_dairy,
    'Cream adds fat and casein proteins that can help smooth out curdled dairy. Temper the cream slowly into the sauce while whisking over low heat.').
fix_detail(mustard, curdled_dairy,
    'Mustard contains mucilage that can help stabilize the emulsion. Whisk in small amounts over low heat.').
fix_detail(egg_yolk, curdled_dairy,
    'Egg yolk contains lecithin, an emulsifier that can help rebind the separated phases. Use a fresh yolk and whisk in slowly over low heat.').

fix_detail(flour, lumpy_sauce,
    'Make a roux with flour and butter first, then whisk in your liquid gradually. This coats the starch granules with fat before they hit hot liquid.').
fix_detail(cornstarch, lumpy_sauce,
    'Cornstarch disperses more easily than flour. Mix with cold water first to make a slurry, then whisk into the sauce and bring to a simmer.').

fix_detail(egg_yolk, separation_after_cooling,
    'Contains lecithin which remains effective at lower temperatures. Gently reheat the sauce while whisking in egg yolk to re-establish the emulsion.').
fix_detail(mustard, separation_after_cooling,
    'Contains mucilage, an emulsifier that works well at lower temperatures. Whisk into the sauce while gently reheating.').
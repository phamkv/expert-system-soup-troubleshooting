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
needs_property(under_reduction, starch).
needs_property(excess_fat_dairy, emulsifier).
needs_property(thin_dairy, emulsifier).
needs_property(thin_sauce, starch).
needs_property(dull_sauce, starch).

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

compatible_with(cornstarch, under_reduction).
compatible_with(arrowroot, under_reduction).

compatible_with(mustard, excess_fat_dairy).
compatible_with(egg_yolk, excess_fat_dairy).

compatible_with(cream, thin_dairy).
compatible_with(egg_yolk, thin_dairy).

compatible_with(cornstarch, thin_sauce).
compatible_with(arrowroot, thin_sauce).

compatible_with(cornstarch, dull_sauce).
compatible_with(arrowroot, dull_sauce).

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
    'Dilute with a small amount of stock or water, or start over',
    'Over-reduced sauce has concentrated flavors to the point of bitterness. If the sauce has NOT scorched, try adding a small amount of warm stock or water and whisking to dilute. If scorched, the bitterness is irreversible -- start over with fresh ingredients.').
procedural_fix(over_reduction_scorching,
    'Start over with fresh ingredients',
    'Scorched sauce has irreversible bitter compounds from burnt proteins and sugars. The off-flavor has permeated the entire sauce and cannot be removed. Discard and start fresh, stirring more frequently over lower heat.').
procedural_fix(under_reduction_insufficient_time,
    'Continue simmering longer to reduce',
    'The sauce needs more time on the stove. Simmer uncovered over medium-low heat, stirring occasionally, until the sauce reaches the desired consistency. Use a wider pan to increase surface area for faster evaporation.').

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

fix_detail(cornstarch, under_reduction,
    'Make a cornstarch slurry (1 tbsp cornstarch in 2 tbsp cold water) and whisk into the thin sauce over medium heat. Bring to a brief simmer to activate the starch. This thickens without needing more reduction time.').
fix_detail(arrowroot, under_reduction,
    'Mix 1 tsp arrowroot with cold water and stir into the sauce at the end of cooking. Arrowroot thickens at lower temperatures than cornstarch and gives a glossy finish. Do not boil arrowroot or it loses thickening power.').

fix_detail(mustard, excess_fat_dairy,
    'Mustard contains mucilage that can help re-emulsify excess fat. Whisk 1 tsp into the sauce over gentle heat to bind the separated fat back into the emulsion.').
fix_detail(egg_yolk, excess_fat_dairy,
    'Egg yolk provides lecithin to bind excess fat. Temper a fresh yolk with a ladleful of warm sauce, then whisk the mixture back in over low heat.').

fix_detail(cream, thin_dairy,
    'Heavy cream adds fat and body. Whisk in a few tablespoons of warm cream to enrich and thicken a thin dairy sauce.').
fix_detail(egg_yolk, thin_dairy,
    'Egg yolk adds fat and emulsifying power. Temper with warm sauce first, then whisk in gently over low heat to thicken.').

fix_detail(cornstarch, thin_sauce,
    'Make a cornstarch slurry (1 tbsp cornstarch in 2 tbsp cold water) and whisk into the sauce. Bring to a simmer to activate. Works quickly for thin gravies and sauces.').
fix_detail(arrowroot, thin_sauce,
    'Arrowroot powder mixed with cold water and stirred in at the end of cooking. Gives a glossy, clear finish. Do not boil or it breaks down.').
fix_detail(cornstarch, dull_sauce,
    'Next time, use cornstarch instead of flour for a glossy, translucent sauce. Mix with cold water to make a slurry before adding.').
fix_detail(arrowroot, dull_sauce,
    'Arrowroot gives an even glossier finish than cornstarch. Mix with cold water, stir in at the very end of cooking, and do not boil.').
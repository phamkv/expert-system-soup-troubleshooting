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

procedural_fix(over_reduction_concentration,
    'Dilute with a small amount of stock or water',
    'Over-reduced sauce has concentrated flavors to the point of bitterness. If the sauce has NOT scorched, try adding a small amount of warm stock or water and whisking to dilute.').
procedural_fix(over_reduction_scorching,
    'Start over with fresh ingredients',
    'Scorched sauce has irreversible bitter compounds from burnt proteins and sugars. The off-flavor has permeated the entire sauce and cannot be removed. Discard and start fresh, stirring more frequently over lower heat.').
procedural_fix(under_reduction_insufficient_time,
    'Continue simmering longer to reduce',
    'The sauce needs more time on the stove. Simmer uncovered over medium-low heat, stirring occasionally, until the sauce reaches the desired consistency. Use a wider pan to increase surface area for faster evaporation.').

fix_detail(mustard, protein_denaturation,
    'Contains mucilage, a heat-stable emulsifier that will not denature at cooking temperatures. Whisk 1 tsp Dijon mustard into the broken sauce over low heat to re-establish the emulsion.').
fix_detail(mustard, wrong_addition_order,
    'Contains mucilage, a natural emulsifier that can re-emulsify the sauce. Whisk 1 tsp Dijon mustard into the sauce while whisking vigorously.').
fix_detail(mustard, insufficient_emulsifier,
    'Contains mucilage, a natural emulsifier. Whisk 1 tsp Dijon mustard into the sauce over low heat to add the missing emulsifying power.').
fix_detail(mustard, fat_ratio_imbalance,
    'Contains mucilage that can help re-emulsify excess fat. Whisk 1 tsp into the sauce over gentle heat.').
fix_detail(mustard, casein_coagulation_heat,
    'Mustard contains mucilage that can help stabilize the emulsion. Whisk in small amounts over low heat.').
fix_detail(mustard, casein_coagulation_acid,
    'Mustard contains mucilage that can help stabilize the emulsion. Whisk in small amounts over low heat.').
fix_detail(mustard, excess_fat_content,
    'Mustard contains mucilage that can help re-emulsify excess fat. Whisk 1 tsp into the sauce over gentle heat to bind the separated fat back into the emulsion.').
fix_detail(mustard, low_fat_content,
    'Mustard contains mucilage that can help stabilize a thin sauce. Whisk in small amounts over low heat.').

fix_detail(egg_yolk, wrong_addition_order,
    'Contains lecithin, an emulsifier that can re-emulsify the sauce. Start with a fresh yolk and slowly whisk the broken sauce into it.').
fix_detail(egg_yolk, insufficient_emulsifier,
    'Contains lecithin, the emulsifier the sauce was missing. Start with a fresh yolk and slowly whisk the sauce into it.').
fix_detail(egg_yolk, fat_ratio_imbalance,
    'Contains lecithin to help bind excess oil. Start with a fresh yolk and slowly whisk the broken sauce into it.').
fix_detail(egg_yolk, casein_coagulation_heat,
    'Egg yolk contains lecithin, an emulsifier that can help rebind the separated phases. Use a fresh yolk and whisk in slowly over low heat.').
fix_detail(egg_yolk, casein_coagulation_acid,
    'Egg yolk contains lecithin, an emulsifier that can help rebind the separated phases. Use a fresh yolk and whisk in slowly over low heat.').
fix_detail(egg_yolk, excess_fat_content,
    'Egg yolk provides lecithin to bind excess fat. Temper a fresh yolk with a ladleful of warm sauce, then whisk the mixture back in over low heat.').
fix_detail(egg_yolk, low_fat_content,
    'Egg yolk adds fat and emulsifying power. Temper with warm sauce first, then whisk in gently over low heat to thicken.').
fix_detail(egg_yolk, fat_solidification,
    'Contains lecithin which remains effective at lower temperatures. Gently reheat the sauce while whisking in egg yolk to re-establish the emulsion.').
fix_detail(egg_yolk, emulsifier_deactivated,
    'Contains lecithin which remains effective at lower temperatures. Gently reheat the sauce while whisking in egg yolk to re-establish the emulsion.').
fix_detail(egg_yolk, insufficient_emulsifier_cold,
    'Contains lecithin which can supplement the emulsifier. Gently reheat the sauce while whisking in egg yolk.').
fix_detail(egg_yolk, improper_cooling_rate,
    'Contains lecithin which remains effective at lower temperatures. Gently reheat while whisking to re-establish the emulsion.').

fix_detail(mustard, fat_solidification,
    'Contains mucilage, an emulsifier that works well at lower temperatures. Whisk into the sauce while gently reheating.').
fix_detail(mustard, emulsifier_deactivated,
    'Contains mucilage, an emulsifier that works well at lower temperatures. Whisk into the sauce while gently reheating.').
fix_detail(mustard, insufficient_emulsifier_cold,
    'Contains mucilage, an emulsifier that works well at lower temperatures. Whisk into the sauce to supplement the missing emulsifier.').
fix_detail(mustard, improper_cooling_rate,
    'Contains mucilage, an emulsifier that works well across temperatures. Whisk into the sauce while gently reheating.').

fix_detail(cream, casein_coagulation_heat,
    'Cream adds fat and casein proteins that can help smooth out curdled dairy. Temper the cream slowly into the sauce while whisking over low heat.').
fix_detail(cream, casein_coagulation_acid,
    'Cream adds fat and casein proteins that can help smooth out curdled dairy. Temper the cream slowly into the sauce while whisking over low heat.').
fix_detail(cream, low_fat_content,
    'Heavy cream adds fat and body. Whisk in a few tablespoons of warm cream to enrich and thicken a thin dairy sauce.').

fix_detail(flour, dry_starch_in_hot_liquid,
    'Make a roux with flour and butter first, then whisk in your liquid gradually. This coats the starch granules with fat before they hit hot liquid.').
fix_detail(flour, insufficient_stirring,
    'Make a roux with flour and butter first, then whisk in your liquid gradually. Proper roux method prevents starch from clumping.').

fix_detail(cornstarch, dry_starch_in_hot_liquid,
    'Cornstarch disperses more easily than flour. Mix with cold water first to make a slurry, then whisk into the sauce and bring to a simmer.').
fix_detail(cornstarch, insufficient_stirring,
    'Cornstarch disperses more easily than flour. Mix with cold water first to make a slurry, then whisk into the sauce and bring to a simmer.').
fix_detail(cornstarch, undercooked_starch,
    'Make a cornstarch slurry (1 tbsp cornstarch in 2 tbsp cold water) and whisk into the sauce. Bring to a simmer to activate the starch.').
fix_detail(cornstarch, starch_overcooked,
    'Make a cornstarch slurry and whisk into the sauce. The fresh starch replaces thickening power lost from overcooking.').
fix_detail(cornstarch, inadequate_reduction,
    'Make a cornstarch slurry (1 tbsp cornstarch in 2 tbsp cold water) and whisk into the thin sauce over medium heat. Bring to a brief simmer to activate the starch. This thickens without needing more reduction time.').
fix_detail(cornstarch, under_reduction_insufficient_time,
    'Make a cornstarch slurry and whisk into the sauce over medium heat. This thickens without needing more reduction time.').
fix_detail(cornstarch, under_reduction_wrong_liquid_ratio,
    'Make a cornstarch slurry and whisk into the sauce. This compensates for too much liquid by adding thickening power.').
fix_detail(cornstarch, wrong_starch_type,
    'Next time, use cornstarch instead of flour for a glossy, translucent sauce. Mix with cold water to make a slurry before adding.').
fix_detail(cornstarch, thin_sauce,
    'Make a cornstarch slurry (1 tbsp cornstarch in 2 tbsp cold water) and whisk into the sauce. Bring to a simmer to activate. Works quickly for thin gravies and sauces.').
fix_detail(cornstarch, dull_sauce,
    'Next time, use cornstarch instead of flour for a glossy, translucent sauce. Mix with cold water to make a slurry before adding.').

fix_detail(arrowroot, undercooked_starch,
    'Mix 1 tsp arrowroot with cold water and stir into the sauce. Arrowroot thickens at lower temperatures than cornstarch.').
fix_detail(arrowroot, starch_overcooked,
    'Mix arrowroot with cold water and stir in at the end of cooking. Replaces lost thickening power with fresh starch.').
fix_detail(arrowroot, inadequate_reduction,
    'Mix 1 tsp arrowroot with cold water and stir into the sauce at the end of cooking. Arrowroot thickens at lower temperatures than cornstarch and gives a glossy finish. Do not boil arrowroot or it loses thickening power.').
fix_detail(arrowroot, under_reduction_insufficient_time,
    'Mix arrowroot with cold water and stir into the sauce. Thickens without needing more reduction time.').
fix_detail(arrowroot, under_reduction_wrong_liquid_ratio,
    'Mix arrowroot with cold water and stir into the sauce. Compensates for excess liquid with additional thickening power.').
fix_detail(arrowroot, wrong_starch_type,
    'Arrowroot gives an even glossier finish than cornstarch. Mix with cold water, stir in at the very end of cooking, and do not boil.').
fix_detail(arrowroot, thin_sauce,
    'Arrowroot powder mixed with cold water and stirred in at the end of cooking. Gives a glossy, clear finish. Do not boil or it breaks down.').
fix_detail(arrowroot, dull_sauce,
    'Arrowroot gives an even glossier finish than cornstarch. Mix with cold water, stir in at the very end of cooking, and do not boil.').
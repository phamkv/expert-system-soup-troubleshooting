:- module(starch, [
    causes/2,
    symptom/2,
    question_implication/3,
    question_text/2,
    question_hint/2,
    step/4,
    observed_answer/2,
    starch_hypothesis/1,
    diagnosis_problem/2
]).

:- use_module(library(lists)).
:- use_module(kb(ingredients)).
:- use_module(kb(core)).
:- use_module(server(session)).

% ===== Layer 3: Causal Mechanisms =====

causes(dry_starch_in_hot_liquid, lumps).
causes(lumps, grainy_texture).
causes(insufficient_stirring, lumps).
causes(starch_overcooked, starch_breakdown).
causes(starch_breakdown, thin_gravy).

% ===== Layer 4b: Hypothesis Space =====

symptom(lumpy_sauce, dry_starch_in_hot_liquid).
symptom(lumpy_sauce, insufficient_stirring).
symptom(thin_sauce, undercooked_starch).
symptom(thin_sauce, starch_overcooked).
symptom(dull_sauce, wrong_starch_type).

starch_hypothesis(dry_starch_in_hot_liquid).
starch_hypothesis(insufficient_stirring).
starch_hypothesis(undercooked_starch).
starch_hypothesis(starch_overcooked).
starch_hypothesis(wrong_starch_type).

% ===== Layer 4c: Question Implication Table =====

question_implication(q_sauce_is_lumpy, yes, [dry_starch_in_hot_liquid, insufficient_stirring]).
question_implication(q_sauce_is_lumpy, no, [undercooked_starch, starch_overcooked, wrong_starch_type]).

question_implication(q_made_roux_first, yes, [insufficient_stirring]).
question_implication(q_made_roux_first, no, [dry_starch_in_hot_liquid]).

question_implication(q_thin_sauce, yes, [undercooked_starch, starch_overcooked]).
question_implication(q_thin_sauce, no, [dry_starch_in_hot_liquid, insufficient_stirring, wrong_starch_type]).

question_implication(q_cooked_very_long, yes, [starch_overcooked]).
question_implication(q_cooked_very_long, no, [undercooked_starch]).

question_implication(q_sauce_is_dull, yes, [wrong_starch_type]).
question_implication(q_sauce_is_dull, no, [dry_starch_in_hot_liquid, insufficient_stirring, undercooked_starch, starch_overcooked]).

% Question text mapping
question_text(q_sauce_is_lumpy, 'Is the sauce lumpy?').
question_text(q_made_roux_first, 'Did you make a roux (cook flour in butter) before adding liquid?').
question_text(q_thin_sauce, 'Is the sauce too thin or watery?').
question_text(q_cooked_very_long, 'Has the sauce been simmering for a very long time (over 30 minutes after thickening)?').
question_text(q_sauce_is_dull, 'Does the sauce have a dull, floury appearance instead of a glossy sheen?').

% Question hints
question_hint(q_sauce_is_lumpy, 'Asking because: lumps form when starch granules clump together, either from insufficient stirring or from raw starch hitting hot liquid.').
question_hint(q_made_roux_first, 'Asking because: making a roux coats starch granules with fat, preventing them from clumping when liquid is added.').
question_hint(q_thin_sauce, 'Asking because: a thin sauce that is not lumpy may indicate that the starch has not been cooked long enough or has broken down from overcooking.').
question_hint(q_cooked_very_long, 'Asking because: prolonged cooking breaks down starch granules, causing them to lose their thickening power and making the sauce thin again.').
question_hint(q_sauce_is_dull, 'Asking because: flour-based sauces have a dull, matte appearance while cornstarch-based sauces are glossy and translucent. The wrong starch type for the desired finish can be the problem.').

% ===== Layer 4d: Explanation Steps =====

step(lumpy_sauce, lumps,
    'Starch granules have clumped together',
    'Lumps form when starch granules stick together instead of dispersing evenly in the liquid.').

step(lumps, dry_starch_in_hot_liquid,
    'Raw starch hit hot liquid without fat coating',
    'When uncoated starch granules contact hot liquid, the outer layer gelatinizes instantly while the inside stays dry, creating a waterproof shell that prevents further dispersion.').

step(lumps, insufficient_stirring,
    'Not enough stirring during addition',
    'Without vigorous stirring, starch granules settle and clump together before they can disperse evenly.').

step(thin_sauce, undercooked_starch,
    'Starch was not cooked long enough',
    'Starch needs sustained heat to gelatinize fully and release its thickening power. Undercooked starch stays thin.').

step(thin_sauce, starch_overcooked,
    'Starch was cooked too long and broke down',
    'Prolonged cooking causes starch granules to rupture and release their starch into the liquid, which then thins out as the starch polymers break apart.').

step(dull_sauce, wrong_starch_type,
    'The wrong type of starch was used',
    'Flour produces a dull, opaque sauce while cornstarch or arrowroot produces a glossy, translucent one. Using flour when a glossy finish is needed gives a disappointing appearance.').

% ===== Observation Mapping =====

observed_answer(q_sauce_is_lumpy, yes) :- observed(texture, lumpy).
observed_answer(q_sauce_is_lumpy, no) :- observed(texture, not_lumpy).
observed_answer(q_made_roux_first, yes) :- observed(roux_made, yes).
observed_answer(q_made_roux_first, no) :- observed(roux_made, no).
observed_answer(q_thin_sauce, yes) :- observed(thickness, thin).
observed_answer(q_thin_sauce, no) :- observed(thickness, not_thin).
observed_answer(q_cooked_very_long, yes) :- observed(cook_time, long).
observed_answer(q_cooked_very_long, no) :- observed(cook_time, short).
observed_answer(q_sauce_is_dull, yes) :- observed(appearance, dull).
observed_answer(q_sauce_is_dull, no) :- observed(appearance, not_dull).

% ===== Diagnosis → Problem mapping =====

diagnosis_problem(dry_starch_in_hot_liquid, lumpy_sauce).
diagnosis_problem(insufficient_stirring, lumpy_sauce).
diagnosis_problem(undercooked_starch, thin_sauce).
diagnosis_problem(starch_overcooked, thin_sauce).
diagnosis_problem(wrong_starch_type, dull_sauce).
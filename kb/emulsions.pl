:- module(emulsions, [
    denatures/2,
    temp_exceeds/2,
    loses_emulsification/2,
    causes/2,
    symptom/2,
    question_implication/3,
    question_text/2,
    question_hint/2,
    step/4,
    observed_answer/2,
    emulsion_hypothesis/1,
    diagnosis_problem/2
]).

:- use_module(library(lists)).
:- use_module(kb(ingredients)).
:- use_module(kb(core)).
:- use_module(server(session)).

% ===== Layer 3: Causal Mechanisms =====

denatures(Ingredient, Temp) :-
    contains(Ingredient, P),
    protein(P),
    denatures_at(P, Threshold),
    Temp > Threshold.

temp_exceeds(Temp, Threshold) :-
    Temp > Threshold.

loses_emulsification(Ingredient, Temp) :-
    emulsifier(Ingredient),
    denatures(Ingredient, Temp).

causes(loses_emulsification(Ing, _Temp), broken_emulsion) :-
    sauce_type(Sauce, emulsion),
    key_emulsifier(Sauce, Ing).

% ===== Layer 4b: Hypothesis Space =====

symptom(oily_surface, protein_denaturation).
symptom(oily_surface, insufficient_emulsifier).
symptom(oily_surface, wrong_addition_order).
symptom(oily_surface, fat_ratio_imbalance).

emulsion_hypothesis(protein_denaturation).
emulsion_hypothesis(insufficient_emulsifier).
emulsion_hypothesis(wrong_addition_order).
emulsion_hypothesis(fat_ratio_imbalance).

% ===== Layer 4c: Question Implication Table =====

question_implication(q_surface_oily, yes, [protein_denaturation, fat_ratio_imbalance]).
question_implication(q_surface_oily, no, [insufficient_emulsifier, wrong_addition_order]).

question_implication(q_emulsion_split_while_heating, yes, [protein_denaturation]).
question_implication(q_emulsion_split_while_heating, no, [insufficient_emulsifier, wrong_addition_order, fat_ratio_imbalance]).

question_implication(q_added_oil_slowly, yes, [insufficient_emulsifier, fat_ratio_imbalance]).
question_implication(q_added_oil_slowly, no, [protein_denaturation, wrong_addition_order]).

question_implication(q_more_oil_than_liquid, yes, [fat_ratio_imbalance]).
question_implication(q_more_oil_than_liquid, no, [protein_denaturation, insufficient_emulsifier, wrong_addition_order]).

% Question text mapping
question_text(q_surface_oily, 'Is there an oily layer on the surface?').
question_text(q_emulsion_split_while_heating, 'Did the sauce split while you were heating it?').
question_text(q_added_oil_slowly, 'Did you add the oil slowly, a little at a time?').
question_text(q_more_oil_than_liquid, 'Is there more oil than water/liquid in the sauce?').

% Question hints
question_hint(q_surface_oily, 'Asking because: an oily layer suggests the emulsion has separated, which could mean the emulsifier failed or the fat ratio is off.').
question_hint(q_emulsion_split_while_heating, 'Asking because: if it separated during heating, the emulsifier proteins may have denatured from heat.').
question_hint(q_added_oil_slowly, 'Asking because: if the oil was added quickly, it may have overwhelmed the emulsifier; if slowly, the emulsifier itself may be insufficient.').
question_hint(q_more_oil_than_liquid, 'Asking because: too much oil relative to the liquid phase can exceed what the emulsifier can bind.').

% ===== Layer 4d: Explanation Steps =====

step(oily_surface, broken_emulsion,
    'The emulsion has separated',
    'An oily layer on the surface means fat and water are no longer bound together by an emulsifier.').

step(broken_emulsion, loses_emulsification,
    'The emulsifier stopped working',
    'Since this is an emulsion, something must have disabled the binding agent.').

step(loses_emulsification, protein_denaturation,
    'Proteins were damaged by heat',
    'Egg yolk contains lecithin and albumin -- proteins that denature above their threshold temperature and can no longer stabilize the emulsion.').

step(wrong_addition_order, broken_emulsion,
    'Oil was added too quickly',
    'When oil is poured in all at once, the emulsifier cannot coat the droplets fast enough, and the emulsion separates.').

step(fat_ratio_imbalance, broken_emulsion,
    'Too much oil for the amount of emulsifier',
    'Each emulsifier molecule can only coat so much oil. Exceed the ratio and the emulsion breaks.').

step(insufficient_emulsifier, broken_emulsion,
    'Not enough emulsifier was present',
    'Without sufficient emulsifying agent, the oil and water phases cannot stay bound together.').

% ===== Observation Mapping =====

observed_answer(q_surface_oily, yes) :- observed(surface, oily).
observed_answer(q_surface_oily, no) :- observed(surface, not_oily).
observed_answer(q_emulsion_split_while_heating, yes) :- observed(split_while_heating, yes).
observed_answer(q_emulsion_split_while_heating, no) :- observed(split_while_heating, no).
observed_answer(q_added_oil_slowly, yes) :- observed(added_oil_slowly, yes).
observed_answer(q_added_oil_slowly, no) :- observed(added_oil_slowly, no).
observed_answer(q_more_oil_than_liquid, yes) :- observed(oil_ratio, high).
observed_answer(q_more_oil_than_liquid, no) :- observed(oil_ratio, normal).

% ===== Diagnosis → Problem mapping =====

diagnosis_problem(protein_denaturation, broken_emulsion).
diagnosis_problem(insufficient_emulsifier, broken_emulsion).
diagnosis_problem(wrong_addition_order, broken_emulsion).
diagnosis_problem(fat_ratio_imbalance, broken_emulsion).
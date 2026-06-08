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
    emulsion_hypothesis/1
]).

:- multifile question_text/2.
:- multifile question_hint/2.
:- multifile step/4.

:- dynamic question_text/2.
:- dynamic question_hint/2.
:- dynamic step/4.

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

% ===== Observation Mapping =====

observed_answer(q_surface_oily, yes) :- observed(surface, oily).
observed_answer(q_surface_oily, no) :- observed(surface, not_oily).
observed_answer(q_emulsion_split_while_heating, yes) :- observed(split_while_heating, yes).
observed_answer(q_emulsion_split_while_heating, no) :- observed(split_while_heating, no).
observed_answer(q_added_oil_slowly, yes) :- observed(added_oil_slowly, yes).
observed_answer(q_added_oil_slowly, no) :- observed(added_oil_slowly, no).
observed_answer(q_more_oil_than_liquid, yes) :- observed(oil_ratio, high).
observed_answer(q_more_oil_than_liquid, no) :- observed(oil_ratio, normal).
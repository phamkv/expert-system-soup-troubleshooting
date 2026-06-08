:- module(cooling, [
    causes/2,
    symptom/2,
    question_implication/3,
    question_text/2,
    question_hint/2,
    step/4,
    observed_answer/2,
    cooling_hypothesis/1
]).

:- multifile question_text/2.
:- multifile question_hint/2.
:- multifile step/4.

:- dynamic question_text/2.
:- dynamic question_hint/2.
:- dynamic step/4.

:- use_module(library(lists)).
:- use_module(kb(core)).
:- use_module(server(session)).

% ===== Layer 3: Causal Mechanisms =====

causes(fat_solidification, separation_after_cooling).
causes(emulsifier_deactivated, separation_after_cooling).
causes(insufficient_emulsifier_initial, separation_after_cooling).
causes(thermal_shock, separation_after_cooling).

% ===== Layer 4b: Hypothesis Space =====

symptom(oil_layer_cold, fat_solidification).
symptom(oil_layer_cold, emulsifier_deactivated).
symptom(oil_layer_cold, insufficient_emulsifier_cold).
symptom(oil_layer_cold, improper_cooling_rate).

cooling_hypothesis(fat_solidification).
cooling_hypothesis(emulsifier_deactivated).
cooling_hypothesis(insufficient_emulsifier_cold).
cooling_hypothesis(improper_cooling_rate).

% ===== Layer 4c: Question Implication Table =====

question_implication(q_oil_layer_when_cold, yes, [fat_solidification, emulsifier_deactivated, insufficient_emulsifier_cold, improper_cooling_rate]).
question_implication(q_oil_layer_when_cold, no, []).

question_implication(q_was_stable_when_warm, yes, [emulsifier_deactivated]).
question_implication(q_was_stable_when_warm, no, [fat_solidification, insufficient_emulsifier_cold, improper_cooling_rate]).

question_implication(q_used_emulsifier, yes, [emulsifier_deactivated, fat_solidification, improper_cooling_rate]).
question_implication(q_used_emulsifier, no, [insufficient_emulsifier_cold]).

question_implication(q_cooled_quickly, yes, [improper_cooling_rate]).
question_implication(q_cooled_quickly, no, [fat_solidification, emulsifier_deactivated, insufficient_emulsifier_cold]).

% ===== Observation Mapping =====

observed_answer(q_oil_layer_when_cold, yes) :- observed(oil_layer_cold, yes).
observed_answer(q_oil_layer_when_cold, no) :- observed(oil_layer_cold, no).
observed_answer(q_was_stable_when_warm, yes) :- observed(stable_warm, yes).
observed_answer(q_was_stable_when_warm, no) :- observed(stable_warm, no).
observed_answer(q_used_emulsifier, yes) :- observed(emulsifier_used, yes).
observed_answer(q_used_emulsifier, no) :- observed(emulsifier_used, no).
observed_answer(q_cooled_quickly, yes) :- observed(cooling_rate, fast).
observed_answer(q_cooled_quickly, no) :- observed(cooling_rate, slow).
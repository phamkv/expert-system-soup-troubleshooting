:- module(reduction, [
    symptom/2,
    question_implication/3,
    question_text/2,
    question_hint/2,
    step/4,
    observed_answer/2,
    reduction_hypothesis/1
]).

:- multifile question_text/2.
:- multifile question_hint/2.
:- multifile step/4.

:- dynamic question_text/2.
:- dynamic question_hint/2.
:- dynamic step/4.

:- use_module(library(lists)).
:- use_module(server(session)).

% ===== Layer 4b: Hypothesis Space =====

symptom(bitter_taste, over_reduction_scorching).
symptom(bitter_taste, over_reduction_concentration).
symptom(watery_mouthfeel, under_reduction_insufficient_time).
symptom(watery_mouthfeel, under_reduction_wrong_liquid_ratio).

reduction_hypothesis(over_reduction_scorching).
reduction_hypothesis(over_reduction_concentration).
reduction_hypothesis(under_reduction_insufficient_time).
reduction_hypothesis(under_reduction_wrong_liquid_ratio).

% ===== Layer 4c: Question Implication Table =====

question_implication(q_tastes_bitter, yes, [over_reduction_scorching, over_reduction_concentration]).
question_implication(q_tastes_bitter, no, [under_reduction_insufficient_time, under_reduction_wrong_liquid_ratio]).

question_implication(q_feels_watery, yes, [under_reduction_insufficient_time, under_reduction_wrong_liquid_ratio]).
question_implication(q_feels_watery, no, [over_reduction_scorching, over_reduction_concentration]).

question_implication(q_bottom_burnt, yes, [over_reduction_scorching]).
question_implication(q_bottom_burnt, no, [over_reduction_concentration]).

question_implication(q_large_liquid_volume, yes, [under_reduction_wrong_liquid_ratio]).
question_implication(q_large_liquid_volume, no, [under_reduction_insufficient_time]).

% ===== Observation Mapping =====

observed_answer(q_tastes_bitter, yes) :- observed(taste, bitter).
observed_answer(q_tastes_bitter, no) :- observed(taste, not_bitter).
observed_answer(q_feels_watery, yes) :- observed(texture, watery).
observed_answer(q_feels_watery, no) :- observed(texture, not_watery).
observed_answer(q_bottom_burnt, yes) :- observed(bottom, burnt).
observed_answer(q_bottom_burnt, no) :- observed(bottom, not_burnt).
observed_answer(q_large_liquid_volume, yes) :- observed(liquid_volume, large).
observed_answer(q_large_liquid_volume, no) :- observed(liquid_volume, normal).
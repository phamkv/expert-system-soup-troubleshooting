:- module(reduction, [
    symptom/2,
    question_implication/3,
    question_text/2,
    question_hint/2,
    step/4,
    observed_answer/2,
    reduction_hypothesis/1
]).

:- use_module(library(lists)).
:- use_module(server(session)).

% ===== Layer 4b: Hypothesis Space =====

symptom(bitter_taste, over_reduction).
symptom(watery_mouthfeel, under_reduction).

reduction_hypothesis(over_reduction).
reduction_hypothesis(under_reduction).

% ===== Layer 4c: Question Implication Table =====

question_implication(q_tastes_bitter, yes, [over_reduction]).
question_implication(q_tastes_bitter, no, [under_reduction]).

question_implication(q_feels_watery, yes, [under_reduction]).
question_implication(q_feels_watery, no, [over_reduction]).

% Question text mapping
question_text(q_tastes_bitter, 'Does the sauce taste bitter or burnt?').
question_text(q_feels_watery, 'Does the sauce feel thin or watery in the mouth?').

% Question hints
question_hint(q_tastes_bitter, 'Asking because: a bitter taste means the sauce has been reduced too much, concentrating salts and bitter compounds.').
question_hint(q_feels_watery, 'Asking because: a watery mouthfeel means the sauce has not been reduced enough to concentrate flavors and thicken.').

% ===== Layer 4d: Explanation Steps =====

step(bitter_taste, over_reduction,
    'The sauce has been reduced too much',
    'Prolonged simmering evaporated too much water, concentrating salts and bitter compounds until the sauce tastes harsh.').

step(watery_mouthfeel, under_reduction,
    'The sauce has not been reduced enough',
    'Insufficient simmering left too much water in the sauce, so it remains thin and lacks concentrated flavor.').

% ===== Observation Mapping =====

observed_answer(q_tastes_bitter, yes) :- observed(taste, bitter).
observed_answer(q_tastes_bitter, no) :- observed(taste, not_bitter).
observed_answer(q_feels_watery, yes) :- observed(texture, watery).
observed_answer(q_feels_watery, no) :- observed(texture, not_watery).
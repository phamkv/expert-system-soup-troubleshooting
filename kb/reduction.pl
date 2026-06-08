:- module(reduction, [
    symptom/2,
    question_implication/3,
    question_text/2,
    question_hint/2,
    step/4,
    observed_answer/2,
    reduction_hypothesis/1,
    diagnosis_problem/2
]).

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

% Question text mapping
question_text(q_tastes_bitter, 'Does the sauce taste bitter or burnt?').
question_text(q_feels_watery, 'Does the sauce feel thin or watery in the mouth?').
question_text(q_bottom_burnt, 'Is there burnt or dark residue on the bottom of the pan?').
question_text(q_large_liquid_volume, 'Did you start with a large volume of liquid relative to the amount of flavor base?').

% Question hints
question_hint(q_tastes_bitter, 'Asking because: a bitter taste means the sauce has been reduced too much, concentrating salts and bitter compounds.').
question_hint(q_feels_watery, 'Asking because: a watery mouthfeel means the sauce has not been reduced enough to concentrate flavors and thicken.').
question_hint(q_bottom_burnt, 'Asking because: burnt residue means the sauce scorched on the bottom, which makes the bitterness irreversible. Without scorching, the over-concentration may be salvageable.').
question_hint(q_large_liquid_volume, 'Asking because: starting with too much liquid means even normal simmer time may not be enough to reduce properly. The ratio of liquid to flavor base matters.').

% ===== Layer 4d: Explanation Steps =====

step(bitter_taste, over_reduction_concentration,
    'The sauce has been concentrated too much',
    'Prolonged simmering evaporated too much water, concentrating salts and bitter compounds until the sauce tastes harsh.').

step(bitter_taste, over_reduction_scorching,
    'The sauce scorched on the bottom of the pan',
    'High heat or forgetting to stir caused the sauce to burn on the bottom, infusing bitter compounds throughout.').

step(watery_mouthfeel, under_reduction_insufficient_time,
    'The sauce has not been reduced enough',
    'Insufficient simmering left too much water in the sauce, so it remains thin and lacks concentrated flavor.').

step(watery_mouthfeel, under_reduction_wrong_liquid_ratio,
    'Too much liquid was added relative to the flavor base',
    'Adding too much stock, wine, or water means even proper simmering time may not be enough to reduce the sauce adequately.').

% ===== Observation Mapping =====

observed_answer(q_tastes_bitter, yes) :- observed(taste, bitter).
observed_answer(q_tastes_bitter, no) :- observed(taste, not_bitter).
observed_answer(q_feels_watery, yes) :- observed(texture, watery).
observed_answer(q_feels_watery, no) :- observed(texture, not_watery).
observed_answer(q_bottom_burnt, yes) :- observed(bottom, burnt).
observed_answer(q_bottom_burnt, no) :- observed(bottom, not_burnt).
observed_answer(q_large_liquid_volume, yes) :- observed(liquid_volume, large).
observed_answer(q_large_liquid_volume, no) :- observed(liquid_volume, normal).

% ===== Diagnosis → Problem mapping =====

diagnosis_problem(over_reduction_scorching, over_reduction).
diagnosis_problem(over_reduction_concentration, over_reduction).
diagnosis_problem(under_reduction_insufficient_time, under_reduction).
diagnosis_problem(under_reduction_wrong_liquid_ratio, under_reduction).
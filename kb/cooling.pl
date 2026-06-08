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

:- use_module(library(lists)).
:- use_module(kb(core)).
:- use_module(server(session)).

% ===== Layer 3: Causal Mechanisms =====

causes(fat_solidification, separation_after_cooling).
causes(emulsifier_deactivated, separation_after_cooling).

% ===== Layer 4b: Hypothesis Space =====

symptom(oil_layer_cold, fat_solidification).
symptom(oil_layer_cold, emulsifier_deactivated).

cooling_hypothesis(fat_solidification).
cooling_hypothesis(emulsifier_deactivated).

% ===== Layer 4c: Question Implication Table =====

question_implication(q_oil_layer_when_cold, yes, [fat_solidification, emulsifier_deactivated]).
question_implication(q_oil_layer_when_cold, no, []).

question_implication(q_was_stable_when_warm, yes, [emulsifier_deactivated]).
question_implication(q_was_stable_when_warm, no, [fat_solidification]).

% Question text mapping
question_text(q_oil_layer_when_cold, 'Is there an oil or fat layer on the sauce now that it has cooled?').
question_text(q_was_stable_when_warm, 'Was the sauce smooth and stable when it was warm?').

% Question hints
question_hint(q_oil_layer_when_cold, 'Asking because: an oil layer after cooling means fat and water have separated -- either fat solidified or the emulsifier became inactive at low temperature.').
question_hint(q_was_stable_when_warm, 'Asking because: if the sauce was fine when warm, the emulsifier likely became less effective at cold temperatures rather than fat solidifying independently.').

% ===== Layer 4d: Explanation Steps =====

step(oil_layer_cold, separation_after_cooling,
    'The sauce has separated after cooling',
    'Fat and water phases have come apart now that the sauce is cold.').

step(separation_after_cooling, fat_solidification,
    'Fat solidified when cooled',
    'When temperature drops, liquid fat can solidify and separate from the water phase, forming a visible layer on top.').

step(separation_after_cooling, emulsifier_deactivated,
    'Emulsifier became less effective at cold temperature',
    'Some emulsifiers work less effectively at low temperatures, losing their ability to keep oil and water mixed.').

% ===== Observation Mapping =====

observed_answer(q_oil_layer_when_cold, yes) :- observed(oil_layer_cold, yes).
observed_answer(q_oil_layer_when_cold, no) :- observed(oil_layer_cold, no).
observed_answer(q_was_stable_when_warm, yes) :- observed(stable_warm, yes).
observed_answer(q_was_stable_when_warm, no) :- observed(stable_warm, no).
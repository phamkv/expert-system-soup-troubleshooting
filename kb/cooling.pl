:- module(cooling, [
    causes/2,
    symptom/2,
    question_implication/3,
    question_text/2,
    question_hint/2,
    step/4,
    observed_answer/2,
    cooling_hypothesis/1,
    diagnosis_problem/2
]).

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

% Question text mapping
question_text(q_oil_layer_when_cold, 'Is there an oil or fat layer on the sauce now that it has cooled?').
question_text(q_was_stable_when_warm, 'Was the sauce smooth and stable when it was warm?').
question_text(q_used_emulsifier, 'Did you include an emulsifier (mustard, egg yolk) in the sauce?').
question_text(q_cooled_quickly, 'Was the sauce cooled rapidly (e.g., placed in the fridge or freezer while still warm)?').

% Question hints
question_hint(q_oil_layer_when_cold, 'Asking because: an oil layer after cooling means fat and water have separated -- either fat solidified, the emulsifier became inactive, there was not enough emulsifier, or cooling was too fast.').
question_hint(q_was_stable_when_warm, 'Asking because: if the sauce was fine when warm, the emulsifier likely became less effective at cold temperatures rather than fat solidifying independently.').
question_hint(q_used_emulsifier, 'Asking because: if no emulsifier was used, the sauce was relying on natural stabilizers that may not be enough at cold temperatures.').
question_hint(q_cooled_quickly, 'Asking because: rapid cooling (thermal shock) can cause fat to solidify before the emulsifier can maintain the structure, leading to separation.').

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

step(separation_after_cooling, insufficient_emulsifier_cold,
    'Not enough emulsifier was used',
    'Without sufficient emulsifier, the sauce has nothing keeping fat and water mixed once temperature drops and natural stability decreases.').

step(separation_after_cooling, improper_cooling_rate,
    'The sauce was cooled too quickly',
    'Rapid cooling causes thermal shock -- fat solidifies before the emulsifier can reorganize around the droplets, breaking the emulsion structure.').

% ===== Observation Mapping =====

observed_answer(q_oil_layer_when_cold, yes) :- observed(oil_layer_cold, yes).
observed_answer(q_oil_layer_when_cold, no) :- observed(oil_layer_cold, no).
observed_answer(q_was_stable_when_warm, yes) :- observed(stable_warm, yes).
observed_answer(q_was_stable_when_warm, no) :- observed(stable_warm, no).
observed_answer(q_used_emulsifier, yes) :- observed(emulsifier_used, yes).
observed_answer(q_used_emulsifier, no) :- observed(emulsifier_used, no).
observed_answer(q_cooled_quickly, yes) :- observed(cooling_rate, fast).
observed_answer(q_cooled_quickly, no) :- observed(cooling_rate, slow).

% ===== Diagnosis → Problem mapping =====

diagnosis_problem(fat_solidification, separation_after_cooling).
diagnosis_problem(emulsifier_deactivated, separation_after_cooling).
diagnosis_problem(insufficient_emulsifier_cold, separation_after_cooling).
diagnosis_problem(improper_cooling_rate, separation_after_cooling).
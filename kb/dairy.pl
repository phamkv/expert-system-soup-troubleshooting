:- module(dairy, [
    causes/2,
    symptom/2,
    question_implication/3,
    question_text/2,
    question_hint/2,
    step/4,
    observed_answer/2,
    dairy_hypothesis/1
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

causes(acid_plus_heat_on_casein, casein_coagulation).
causes(casein_coagulation, curdled_dairy).
causes(excess_fat, fat_separation).
causes(fat_separation, curdled_dairy).
causes(low_fat, thin_dairy_sauce).

% ===== Layer 4b: Hypothesis Space =====

symptom(grainy_texture, casein_coagulation_heat).
symptom(grainy_texture, casein_coagulation_acid).
symptom(watery_separation, inadequate_reduction).
symptom(greasy_separation, excess_fat_content).
symptom(thin_watery, low_fat_content).

dairy_hypothesis(casein_coagulation_heat).
dairy_hypothesis(casein_coagulation_acid).
dairy_hypothesis(inadequate_reduction).
dairy_hypothesis(excess_fat_content).
dairy_hypothesis(low_fat_content).

% ===== Layer 4c: Question Implication Table =====

question_implication(q_tastes_grainy, yes, [casein_coagulation_heat, casein_coagulation_acid]).
question_implication(q_tastes_grainy, no, [inadequate_reduction, excess_fat_content, low_fat_content]).

question_implication(q_added_acid, yes, [casein_coagulation_acid]).
question_implication(q_added_acid, no, [casein_coagulation_heat, inadequate_reduction, excess_fat_content, low_fat_content]).

question_implication(q_heated_above_simmer, yes, [casein_coagulation_heat]).
question_implication(q_heated_above_simmer, no, [casein_coagulation_acid, inadequate_reduction, excess_fat_content, low_fat_content]).

question_implication(q_sauce_is_greasy, yes, [excess_fat_content]).
question_implication(q_sauce_is_greasy, no, [casein_coagulation_heat, casein_coagulation_acid, inadequate_reduction, low_fat_content]).

question_implication(q_used_high_fat_dairy, yes, [excess_fat_content]).
question_implication(q_used_high_fat_dairy, no, [low_fat_content]).

question_implication(q_simmered_long_enough, yes, [low_fat_content]).
question_implication(q_simmered_long_enough, no, [inadequate_reduction]).

% ===== Observation Mapping =====

observed_answer(q_tastes_grainy, yes) :- observed(texture, grainy).
observed_answer(q_tastes_grainy, no) :- observed(texture, not_grainy).
observed_answer(q_added_acid, yes) :- observed(acid_ingredient, yes).
observed_answer(q_added_acid, no) :- observed(acid_ingredient, no).
observed_answer(q_heated_above_simmer, yes) :- observed(heated_above_simmer, yes).
observed_answer(q_heated_above_simmer, no) :- observed(heated_above_simmer, no).
observed_answer(q_sauce_is_greasy, yes) :- observed(texture, greasy).
observed_answer(q_sauce_is_greasy, no) :- observed(texture, not_greasy).
observed_answer(q_used_high_fat_dairy, yes) :- observed(fat_level, high).
observed_answer(q_used_high_fat_dairy, no) :- observed(fat_level, low).

observed_answer(q_simmered_long_enough, yes) :- observed(simmered_enough, yes).
observed_answer(q_simmered_long_enough, no) :- observed(simmered_enough, no).
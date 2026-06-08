:- module(starch, [
    causes/2,
    symptom/2,
    question_implication/3,
    question_text/2,
    question_hint/2,
    step/4,
    observed_answer/2,
    starch_hypothesis/1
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
question_implication(q_cooked_very_long, no, [undercooked_starch, wrong_starch_type]).

question_implication(q_sauce_is_dull, yes, [wrong_starch_type]).
question_implication(q_sauce_is_dull, no, [dry_starch_in_hot_liquid, insufficient_stirring, undercooked_starch, starch_overcooked]).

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
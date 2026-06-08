:- module(diagnose, [
    live_hypothesis/1,
    ruled_out/1,
    diagnosis_reached/1,
    current_diagnosis/1,
    possible_hypothesis/1,
    diagnosis_problem/2
]).

:- use_module(library(lists)).
:- use_module(server(session)).
% Import domain modules without auto-importing clashing predicates
:- load_files([kb(emulsions), kb(dairy), kb(starch), kb(reduction), kb(cooling)], [imports([])]).

possible_hypothesis(H) :-
    (   current_category(emulsion)
    ->  emulsions:emulsion_hypothesis(H)
    ;   current_category(dairy)
    ->  dairy:dairy_hypothesis(H)
    ;   current_category(starch)
    ->  starch:starch_hypothesis(H)
    ;   current_category(reduction)
    ->  reduction:reduction_hypothesis(H)
    ;   current_category(cooling)
    ->  cooling:cooling_hypothesis(H)
    ;   current_category(unsure)
    ->  (   emulsions:emulsion_hypothesis(H)
        ;   dairy:dairy_hypothesis(H)
        ;   starch:starch_hypothesis(H)
        ;   reduction:reduction_hypothesis(H)
        ;   cooling:cooling_hypothesis(H)
        )
    ;   emulsions:emulsion_hypothesis(H)
    ).

observed_answer(Q, Answer) :-
    (   emulsions:observed_answer(Q, Answer)
    ;   dairy:observed_answer(Q, Answer)
    ;   starch:observed_answer(Q, Answer)
    ;   reduction:observed_answer(Q, Answer)
    ;   cooling:observed_answer(Q, Answer)
    ).

question_implication(Q, Answer, Hypotheses) :-
    (   emulsions:question_implication(Q, Answer, Hypotheses)
    ;   dairy:question_implication(Q, Answer, Hypotheses)
    ;   starch:question_implication(Q, Answer, Hypotheses)
    ;   reduction:question_implication(Q, Answer, Hypotheses)
    ;   cooling:question_implication(Q, Answer, Hypotheses)
    ).

question_text(Q, Text) :-
    (   emulsions:question_text(Q, Text)
    ;   dairy:question_text(Q, Text)
    ;   starch:question_text(Q, Text)
    ;   reduction:question_text(Q, Text)
    ;   cooling:question_text(Q, Text)
    ).

question_hint(Q, Hint) :-
    (   emulsions:question_hint(Q, Hint)
    ;   dairy:question_hint(Q, Hint)
    ;   starch:question_hint(Q, Hint)
    ;   reduction:question_hint(Q, Hint)
    ;   cooling:question_hint(Q, Hint)
    ).

diagnosis_problem(Diagnosis, Problem) :-
    (   emulsions:diagnosis_problem(Diagnosis, Problem)
    ;   dairy:diagnosis_problem(Diagnosis, Problem)
    ;   starch:diagnosis_problem(Diagnosis, Problem)
    ;   reduction:diagnosis_problem(Diagnosis, Problem)
    ;   cooling:diagnosis_problem(Diagnosis, Problem)
    ).

ruled_out(Hypothesis) :-
    possible_hypothesis(Hypothesis),
    already_asked(Q),
    observed_answer(Q, GivenAnswer),
    question_implication(Q, GivenAnswer, ImpliedHypotheses),
    \+ member(Hypothesis, ImpliedHypotheses).

live_hypothesis(H) :-
    possible_hypothesis(H),
    \+ ruled_out(H).

diagnosis_reached(Diagnosis) :-
    findall(H, live_hypothesis(H), Live),
    Live = [Diagnosis].

current_diagnosis(Diagnosis) :-
    findall(H, live_hypothesis(H), [Diagnosis]).
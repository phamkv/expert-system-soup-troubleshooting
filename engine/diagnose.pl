:- module(diagnose, [
    ruled_out/1,
    consistent_with_observations/1,
    live_hypothesis/1,
    diagnosis_reached/1,
    current_diagnosis/1,
    observed_answer/2
]).

:- use_module(library(lists)).

ruled_out(Hypothesis) :-
    possible_hypothesis(Hypothesis),
    \+ consistent_with_observations(Hypothesis).

consistent_with_observations(Hypothesis) :-
    question_implication(Q, Answer, ImpliedHypotheses),
    member(Hypothesis, ImpliedHypotheses),
    observed_answer(Q, Answer).

live_hypothesis(H) :-
    possible_hypothesis(H),
    \+ ruled_out(H).

diagnosis_reached(Diagnosis) :-
    findall(H, live_hypothesis(H), Live),
    Live = [Diagnosis].

current_diagnosis(Diagnosis) :-
    findall(H, live_hypothesis(H), [Diagnosis]).
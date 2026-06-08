:- module(diagnose, [
    live_hypothesis/1,
    ruled_out/1,
    diagnosis_reached/1,
    current_diagnosis/1,
    possible_hypothesis/1
]).

:- use_module(library(lists)).
:- use_module(server(session)).
:- use_module(kb(emulsions)).

possible_hypothesis(H) :-
    symptom(_, H).

% A hypothesis is ruled out if there exists an already-asked question
% where the user's answer's implication list does NOT contain this hypothesis.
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
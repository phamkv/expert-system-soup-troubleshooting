:- module(explain, [
    build_explanation/3,
    get_fixes/2
]).

:- use_module(library(lists)).
:- use_module(kb(emulsions)).
:- use_module(kb(fixes)).

build_explanation(Symptom, RootCause, Steps) :-
    findall(step(From, To, Summary, Detail),
            chain_step(Symptom, RootCause, From, To, Summary, Detail),
            Steps).

chain_step(Symptom, RootCause, From, To, Summary, Detail) :-
    step(From, To, Summary, Detail),
    step_connects(Symptom, RootCause, From, To).

step_connects(Symptom, _, Symptom, To) :-
    step(Symptom, To, _, _).
step_connects(Symptom, RootCause, From, To) :-
    step(From, To, _, _),
    From \= Symmetric,
    step_connects(Symptom, RootCause, Symmetric, From).
step_connects(_, RootCause, From, RootCause) :-
    step(From, RootCause, _, _).

get_fixes(Diagnosis, Fixes) :-
    findall(fix(Ingredient, Detail),
            (can_fix(Diagnosis, Ingredient),
             fix_detail(Ingredient, Diagnosis, Detail)),
            Fixes).
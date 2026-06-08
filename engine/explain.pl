:- module(explain, [
    build_explanation/3,
    get_fixes/2
]).

:- use_module(library(lists)).

build_explanation(Symptom, RootCause, Steps) :-
    findall(step(From, To, Summary, Detail),
            chain_step(Symptom, RootCause, From, To, Summary, Detail),
            StepsRaw),
    Steps = StepsRaw.

chain_step(Symptom, RootCause, From, To, Summary, Detail) :-
    step(From, To, Summary, Detail),
    step_connects(Symptom, RootCause, From, To).

step_connects(Symptom, _, Symptom, _) :-
    step(Symptom, _, _, _).
step_connects(Symptom, RootCause, From, To) :-
    step(From, To, _, _),
    step_connects(Symptom, RootCause, Symptom, From).
step_connects(_, RootCause, _, RootCause) :-
    step(_, RootCause, _, _).

get_fixes(Diagnosis, Fixes) :-
    findall(fix(Ingredient, Detail),
            (can_fix(Diagnosis, Ingredient),
             fix_detail(Ingredient, Diagnosis, Detail)),
            Fixes).
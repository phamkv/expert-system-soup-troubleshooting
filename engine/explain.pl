:- module(explain, [
    build_explanation/3,
    steps_to_json/2,
    symptom/2,
    get_fixes/2
]).

:- use_module(library(lists)).
% Load domain modules without auto-importing (same predicate names clash)
:- load_files([kb(emulsions), kb(dairy), kb(starch), kb(reduction), kb(cooling)], [imports([])]).
:- use_module(kb(fixes)).

step(From, To, Summary, Detail) :-
    emulsions:step(From, To, Summary, Detail).
step(From, To, Summary, Detail) :-
    dairy:step(From, To, Summary, Detail).
step(From, To, Summary, Detail) :-
    starch:step(From, To, Summary, Detail).
step(From, To, Summary, Detail) :-
    reduction:step(From, To, Summary, Detail).
step(From, To, Summary, Detail) :-
    cooling:step(From, To, Summary, Detail).

symptom(Symptom, Diagnosis) :-
    emulsions:symptom(Symptom, Diagnosis).
symptom(Symptom, Diagnosis) :-
    dairy:symptom(Symptom, Diagnosis).
symptom(Symptom, Diagnosis) :-
    starch:symptom(Symptom, Diagnosis).
symptom(Symptom, Diagnosis) :-
    reduction:symptom(Symptom, Diagnosis).
symptom(Symptom, Diagnosis) :-
    cooling:symptom(Symptom, Diagnosis).

build_explanation(Symptom, RootCause, Steps) :-
    (   step(RootCause, Symptom, Summary, Detail)
    ->  Steps = [step(RootCause, Symptom, Summary, Detail)]
    ;   step(RootCause, Intermediate, Summary, Detail),
        step(Symptom, Intermediate, _, _)
    ->  walk_forward(Symptom, Intermediate, ForwardSteps),
        append(ForwardSteps, [step(RootCause, Intermediate, Summary, Detail)], Steps)
    ;   walk_forward(Symptom, RootCause, Steps)
    ).

walk_forward(Current, Target, [step(Current, Next, Summary, Detail) | Rest]) :-
    step(Current, Next, Summary, Detail),
    (   Next = Target
    ->  Rest = []
    ;   walk_forward(Next, Target, Rest)
    ).

steps_to_json(Steps, JSON) :-
    findall(json([from=From, to=To, summary=Summary, detail=Detail]),
            member(step(From, To, Summary, Detail), Steps),
            JSON).

get_fixes(Diagnosis, Fixes) :-
    findall(fix(Ingredient, Detail),
            (can_fix(Diagnosis, Ingredient),
             fix_detail(Ingredient, Diagnosis, Detail)),
            IngredientFixes),
    findall(procedural(Action, Detail),
            procedural_fix(Diagnosis, Action, Detail),
            ProceduralFixes),
    append(IngredientFixes, ProceduralFixes, Fixes).
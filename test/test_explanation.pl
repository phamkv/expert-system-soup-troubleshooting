:- module(test_explanation, []).
:- use_module(library(plunit)).
:- use_module(server(session)).
:- use_module(engine(consult)).
:- use_module(engine(explain)).
:- use_module(engine(diagnose)).

:- begin_tests(explanation).

test(emulsion_explanation_contains_only_emulsion_steps) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    drive_to_emulsion_diagnosis(Q1, Diagnosis),
    explain:symptom(Symptom, Diagnosis),
    explain:build_explanation(Symptom, Diagnosis, Steps),
    length(Steps, Len),
    Len >= 2,
    Len =< 6,
    forall(member(step(From, To, _, _), Steps),
           (   emulsions:step(From, To, _, _)
           )).

test(cooling_explanation_contains_only_cooling_steps) :-
    session:reset_consultation,
    consult:start_consultation(cooling, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    drive_to_cooling_diagnosis(Q1, Diagnosis),
    explain:symptom(Symptom, Diagnosis),
    explain:build_explanation(Symptom, Diagnosis, Steps),
    length(Steps, Len),
    Len >= 1,
    Len =< 6,
    forall(member(step(From, To, _, _), Steps),
           (   cooling:step(From, To, _, _)
           )).

test(explanation_steps_are_connected) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    drive_to_emulsion_diagnosis(Q1, Diagnosis),
    explain:symptom(Symptom, Diagnosis),
    explain:build_explanation(Symptom, Diagnosis, Steps),
    Steps = [_|_],
    check_connected(Steps).

test(format_diagnosis_returns_filtered_explanation) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    drive_to_emulsion_diagnosis(Q1, _Diagnosis),
    findall(H, diagnose:live_hypothesis(H), [_Single]),
    format_diagnosis_helper(Explanation),
    length(Explanation, Len),
    Len =< 6.

test(symptom_lookup_for_emulsion_diagnosis) :-
    explain:symptom(Symptom, protein_denaturation),
    Symptom = oily_surface.

test(symptom_lookup_for_cooling_diagnosis) :-
    explain:symptom(Symptom, emulsifier_deactivated),
    Symptom = oil_layer_cold.

drive_to_emulsion_diagnosis(Q, Diagnosis) :-
    diagnose:question_implication(Q, Answer, Implied),
    member(H, Implied),
    consult:process_answer(Q, Answer, json(Fields)),
    (   memberchk(complete=true, Fields)
    ->  memberchk(diagnosis=Diagnosis, Fields)
    ;   memberchk(question_id=NextQ, Fields),
        drive_to_emulsion_diagnosis(NextQ, Diagnosis)
    ).

drive_to_cooling_diagnosis(Q, Diagnosis) :-
    diagnose:question_implication(Q, Answer, Implied),
    member(H, Implied),
    consult:process_answer(Q, Answer, json(Fields)),
    (   memberchk(complete=true, Fields)
    ->  memberchk(diagnosis=Diagnosis, Fields)
    ;   memberchk(question_id=NextQ, Fields),
        drive_to_cooling_diagnosis(NextQ, Diagnosis)
    ).

check_connected([_]).
check_connected([step(From1, To1, _, _), step(From2, _, _, _) | Rest]) :-
    To1 = From2,
    check_connected([step(From2, _, _, _) | Rest]).

format_diagnosis_helper(Explanation) :-
    findall(H, diagnose:live_hypothesis(H), [Diagnosis]),
    diagnose:diagnosis_reached(Diagnosis),
    explain:symptom(Symptom, Diagnosis),
    explain:build_explanation(Symptom, Diagnosis, Steps),
    findall(json([from=From, to=To, summary=Summary, detail=Detail]),
            member(step(From, To, Summary, Detail), Steps),
            Explanation).

:- end_tests(explanation).
:- module(test_reduction, []).
:- use_module(library(plunit)).
:- use_module(server(session)).
:- use_module(kb(reduction)).
:- use_module(kb(fixes)).
:- use_module(engine(consult)).
:- use_module(engine(diagnose)).

:- begin_tests(reduction).

test(reduction_hypotheses_count) :-
    findall(H, reduction:reduction_hypothesis(H), Hyps),
    length(Hyps, 4).

test(reduction_symptoms) :-
    reduction:symptom(bitter_taste, over_reduction_scorching),
    reduction:symptom(bitter_taste, over_reduction_concentration),
    reduction:symptom(watery_mouthfeel, under_reduction_insufficient_time),
    reduction:symptom(watery_mouthfeel, under_reduction_wrong_liquid_ratio).

test(reduction_question_implication_completeness) :-
    forall(
        reduction:question_implication(Q, yes, _),
        reduction:question_implication(Q, no, _)
    ).

test(reduction_all_questions_have_text_and_hint) :-
    forall(
        reduction:question_implication(Q, _, _),
        (reduction:question_text(Q, _), reduction:question_hint(Q, _))
    ).

test(reduction_step_annotations) :-
    reduction:step(bitter_taste, over_reduction_concentration, _, _),
    reduction:step(watery_mouthfeel, under_reduction_insufficient_time, _, _).

test(reduction_observation_mappings) :-
    session:reset_consultation,
    session:record_observation(taste, bitter),
    reduction:observed_answer(q_tastes_bitter, yes),
    session:reset_consultation.

test(procedural_fix_for_over_reduction) :-
    fixes:procedural_fix(over_reduction_scorching, _, _).

test(procedural_fix_for_under_reduction) :-
    fixes:procedural_fix(under_reduction_insufficient_time, _, _).

test(over_reduction_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(reduction, json(Fields)),
    memberchk(question_id=Q1, Fields),
    consult:process_answer(Q1, yes, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(diagnosis=over_reduction_scorching, Fields3).

test(under_reduction_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(reduction, json(Fields)),
    memberchk(question_id=Q1, Fields),
    consult:process_answer(Q1, no, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(diagnosis=under_reduction_wrong_liquid_ratio, Fields3).

:- end_tests(reduction).
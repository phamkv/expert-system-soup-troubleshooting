:- module(test_cooling, []).
:- use_module(library(plunit)).
:- use_module(server(session)).
:- use_module(kb(cooling)).
:- use_module(engine(consult)).
:- use_module(engine(diagnose)).

:- begin_tests(cooling).

test(cooling_hypotheses_count) :-
    findall(H, cooling:cooling_hypothesis(H), Hyps),
    length(Hyps, 4).

test(cooling_symptoms) :-
    cooling:symptom(oil_layer_cold, fat_solidification),
    cooling:symptom(oil_layer_cold, emulsifier_deactivated),
    cooling:symptom(oil_layer_cold, insufficient_emulsifier_cold),
    cooling:symptom(oil_layer_cold, improper_cooling_rate).

test(cooling_question_implication_completeness) :-
    forall(
        cooling:question_implication(Q, yes, _),
        cooling:question_implication(Q, no, _)
    ).

test(cooling_all_questions_have_text_and_hint) :-
    forall(
        cooling:question_implication(Q, _, _),
        (cooling:question_text(Q, _), cooling:question_hint(Q, _))
    ).

test(cooling_causes_chain) :-
    cooling:causes(fat_solidification, separation_after_cooling),
    cooling:causes(emulsifier_deactivated, separation_after_cooling).

test(cooling_step_annotations) :-
    cooling:step(oil_layer_cold, separation_after_cooling, _, _),
    cooling:step(separation_after_cooling, fat_solidification, _, _),
    cooling:step(separation_after_cooling, emulsifier_deactivated, _, _).

test(cooling_observation_mappings) :-
    session:reset_consultation,
    session:record_observation(oil_layer_cold, yes),
    cooling:observed_answer(q_oil_layer_when_cold, yes),
    session:reset_consultation.

test(emulsifier_deactivated_diagnosis) :-
    drive_cooling_diagnosis(emulsifier_deactivated).

test(fat_solidification_diagnosis) :-
    drive_cooling_diagnosis(fat_solidification).

test(insufficient_emulsifier_cold_diagnosis) :-
    drive_cooling_diagnosis(insufficient_emulsifier_cold).

test(improper_cooling_rate_diagnosis) :-
    drive_cooling_diagnosis(improper_cooling_rate).

drive_cooling_diagnosis(Target) :-
    session:reset_consultation,
    consult:start_consultation(cooling, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    drive_to_target(Q1, Target).

drive_to_target(Q, Target) :-
    diagnose:question_implication(Q, Answer, Implied),
    member(Target, Implied),
    !,
    consult:process_answer(Q, Answer, json(Fields)),
    (   memberchk(complete=true, Fields)
    ->  memberchk(diagnosis=Target, Fields)
    ;   memberchk(question_id=NextQ, Fields),
        drive_to_target(NextQ, Target)
    ).

:- end_tests(cooling).
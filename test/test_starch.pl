:- module(test_starch, []).
:- use_module(library(plunit)).
:- use_module(server(session)).
:- use_module(kb(starch)).
:- use_module(engine(consult)).
:- use_module(engine(diagnose)).

:- begin_tests(starch).

test(starch_hypotheses_count) :-
    findall(H, starch:starch_hypothesis(H), Hyps),
    length(Hyps, 5).

test(starch_symptoms_map_to_hypotheses) :-
    starch:symptom(lumpy_sauce, dry_starch_in_hot_liquid),
    starch:symptom(lumpy_sauce, insufficient_stirring),
    starch:symptom(thin_sauce, undercooked_starch).

test(starch_question_implication_completeness) :-
    forall(
        starch:question_implication(Q, yes, _),
        starch:question_implication(Q, no, _)
    ).

test(starch_all_questions_have_text_and_hint) :-
    forall(
        starch:question_implication(Q, _, _),
        (starch:question_text(Q, _), starch:question_hint(Q, _))
    ).

test(starch_causes_chain) :-
    starch:causes(dry_starch_in_hot_liquid, lumps),
    starch:causes(lumps, grainy_texture),
    starch:causes(insufficient_stirring, lumps).

test(starch_step_annotations) :-
    starch:step(lumpy_sauce, lumps, _, _),
    starch:step(thin_sauce, undercooked_starch, _, _).

test(starch_observation_mappings) :-
    session:reset_consultation,
    session:record_observation(texture, lumpy),
    starch:observed_answer(q_sauce_is_lumpy, yes),
    session:reset_consultation.

test(dry_starch_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(starch, json(Fields1)),
    memberchk(question_id=_, Fields1).

:- end_tests(starch).
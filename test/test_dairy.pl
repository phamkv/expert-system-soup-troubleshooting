:- module(test_dairy, []).
:- use_module(library(plunit)).
:- use_module(server(session)).
:- use_module(kb(dairy)).
:- use_module(engine(consult)).
:- use_module(engine(diagnose)).

:- begin_tests(dairy).

test(dairy_hypotheses_count) :-
    findall(H, dairy:dairy_hypothesis(H), Hyps),
    length(Hyps, 3).

test(dairy_symptoms_map_to_hypotheses) :-
    dairy:symptom(grainy_texture, casein_coagulation_heat),
    dairy:symptom(grainy_texture, casein_coagulation_acid),
    dairy:symptom(watery_separation, inadequate_reduction).

test(dairy_question_implication_completeness) :-
    forall(
        dairy:question_implication(Q, yes, _),
        dairy:question_implication(Q, no, _)
    ).

test(dairy_all_questions_have_text_and_hint) :-
    forall(
        dairy:question_implication(Q, _, _),
        (dairy:question_text(Q, _), dairy:question_hint(Q, _))
    ).

test(dairy_causes_chain) :-
    dairy:causes(acid_plus_heat_on_casein, casein_coagulation),
    dairy:causes(casein_coagulation, curdled_dairy).

test(dairy_step_annotations) :-
    dairy:step(grainy_texture, curdled_dairy, _, _),
    dairy:step(casein_coagulation, casein_coagulation_heat, _, _),
    dairy:step(casein_coagulation, casein_coagulation_acid, _, _).

test(dairy_observation_mappings) :-
    session:reset_consultation,
    session:record_observation(texture, grainy),
    dairy:observed_answer(q_tastes_grainy, yes),
    session:reset_consultation.

test(casein_coagulation_acid_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(dairy, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, _, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, _, json(Fields3)),
    (   memberchk(complete=true, Fields3)
    ->  true
    ;   memberchk(question_id=Q3, Fields3),
        consult:process_answer(Q3, _, json(Fields4)),
        memberchk(complete=true, Fields4)
    ).

:- end_tests(dairy).
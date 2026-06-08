:- module(test_consultation_paths, []).
:- use_module(library(plunit)).
:- use_module(server(session)).
:- use_module(engine(consult)).

:- begin_tests(consultation_paths).

test(protein_denaturation_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, yes, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(diagnosis=protein_denaturation, Fields3).

test(fat_ratio_imbalance_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, yes, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, no, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(diagnosis=fat_ratio_imbalance, Fields3).

test(insufficient_emulsifier_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, no, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(diagnosis=insufficient_emulsifier, Fields3).

test(wrong_addition_order_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, no, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, no, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(diagnosis=wrong_addition_order, Fields3).

test(diagnosis_includes_fixes) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, yes, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(suggestions=_, Fields3),
    memberchk(explanation=_, Fields3).

test(consultation_reaches_diagnosis_within_4_questions) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, yes, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, no, json(Fields3)),
    memberchk(complete=true, Fields3).

:- end_tests(consultation_paths).
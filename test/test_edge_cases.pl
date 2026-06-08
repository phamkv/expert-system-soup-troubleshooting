:- module(test_edge_cases, []).
:- use_module(library(plunit)).
:- use_module(server(session)).
:- use_module(engine(consult)).
:- use_module(engine(diagnose)).

:- begin_tests(edge_cases).

test(reset_restores_full_hypothesis_space) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, _),
    consult:process_answer(q_surface_oily, yes, _),
    session:reset_consultation,
    findall(H, diagnose:live_hypothesis(H), Hyps),
    length(Hyps, 4),
    consult:start_consultation(emulsion, json(Fields)),
    memberchk(question_id=_, Fields).

test(reset_allows_fresh_consultation) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(F1)),
    memberchk(question_id=Q1, F1),
    consult:process_answer(Q1, yes, _),
    session:reset_consultation,
    consult:start_consultation(emulsion, json(F2)),
    memberchk(question_id=Q2, F2),
    Q2 \= Q1.

test(start_consultation_with_unsure_category) :-
    session:reset_consultation,
    consult:start_consultation(unsure, json(Fields)),
    memberchk(question_id=_, Fields),
    memberchk(text=_, Fields).

test(start_consultation_with_unknown_category_does_not_crash) :-
    session:reset_consultation,
    consult:start_consultation(dairy, json(Fields)),
    memberchk(question_id=_, Fields).

test(process_answer_after_diagnosis_returns_result) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(F1)),
    memberchk(question_id=Q1, F1),
    consult:process_answer(Q1, yes, _),
    consult:process_answer(q_emulsion_split_while_heating, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    session:reset_consultation.

test(question_types_are_yes_no) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields)),
    memberchk(type=yes_no, Fields).

test(category_is_set_on_start) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, _),
    session:current_category(emulsion).

test(category_is_cleared_on_reset) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, _),
    session:current_category(emulsion),
    session:reset_consultation,
    \+ session:current_category(_).

test(unsure_category_includes_all_hypotheses) :-
    session:reset_consultation,
    consult:start_consultation(unsure, _),
    findall(H, diagnose:live_hypothesis(H), Hyps),
    length(Hyps, Count),
    Count >= 10.

:- end_tests(edge_cases).
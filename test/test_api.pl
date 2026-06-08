:- module(test_api, []).
:- use_module(library(plunit)).
:- use_module(load).
:- use_module(server(session)).
:- use_module(engine(consult)).

:- begin_tests(api).

test(start_returns_question) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields)),
    memberchk(question_id=_, Fields),
    memberchk(text=_, Fields).

test(start_resets_session) :-
    session:reset_consultation,
    session:record_observation(some, thing),
    consult:start_consultation(emulsion, _),
    session:get_observations([]).

test(answer_records_observation) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, _),
    consult:process_answer(q_surface_oily, yes, _),
    findall(A, session:observed(A, _), Obs),
    Obs \= [].

test(reset_clears_session) :-
    session:reset_consultation,
    session:record_observation(surface, oily),
    session:mark_asked(q_surface_oily),
    session:reset_consultation,
    session:get_observations([]),
    session:get_asked_questions([]).

:- end_tests(api).
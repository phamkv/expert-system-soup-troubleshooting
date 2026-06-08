:- module(test_api, []).
:- use_module(library(plunit)).
:- use_module(library(http/http_client)).
:- use_module(library(http/json)).

:- begin_tests(api).

test(start_emulsion_returns_question) :-
    reset_consultation,
    start_consultation(emulsion, Response),
    (  is_dict(Response)
    -> get_dict(question_id, Response, _QID),
       get_dict(text, Response, _Text)
    ;  memberchk(question_id=_, Response)
    ).

test(start_resets_session) :-
    reset_consultation,
    record_observation(surface, oily),
    \+ (get_observations([])),
    start_consultation(emulsion, _),
    get_observations(Obs),
    Obs = [].

test(answer_records_observation_and_produces_next_question_or_diagnosis) :-
    reset_consultation,
    start_consultation(emulsion, Response),
    (  is_dict(Response)
    -> get_dict(question_id, Response, QID)
    ;  memberchk(question_id=QID, Response)
    ),
    process_answer(QID, yes, Response2),
    (  is_dict(Response2)
    -> true
    ;  is_list(Response2)
    -> true
    ).

test(reset_clears_session) :-
    reset_consultation,
    record_observation(surface, oily),
    mark_asked(q_surface_oily),
    get_observations([_]),
    reset_consultation,
    get_observations([]),
    get_asked_questions([]).

:- end_tests(api).
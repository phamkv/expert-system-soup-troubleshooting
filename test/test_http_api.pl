:- module(test_http_api, []).
:- use_module(library(plunit)).
:- use_module(library(http/http_client)).
:- use_module(library(http/http_server)).
:- use_module(library(http/http_json)).
:- use_module(server(session)).
:- use_module(engine(consult)).

:- dynamic test_port/1.

start_test_server :-
    test_port(_),
    !.
start_test_server :-
    between(49152, 65535, Port),
    catch(http_server([port(Port)]), error(socket_error(_,_),_), fail),
    !,
    assertz(test_port(Port)).

stop_test_server :-
    retract(test_port(Port)),
    http_stop_server(Port, []).

:- begin_tests(http_api, [setup(start_test_server), cleanup(stop_test_server)]).

test(start_emulsion_returns_question) :-
    test_port(Port),
    format(atom(URL), 'http://localhost:~w/start', [Port]),
    session:reset_consultation,
    http_post(URL, json(json([category=emulsion])), Reply, [json_object(dict)]),
    get_dict(question_id, Reply, _QID).

test(start_invalid_category_returns_400) :-
    test_port(Port),
    format(atom(URL), 'http://localhost:~w/start', [Port]),
    session:reset_consultation,
    http_post(URL, json(json([category=dairy])), _Reply, [json_object(dict), status_code(400)]).

test(answer_returns_next_question_or_diagnosis) :-
    test_port(Port),
    format(atom(StartURL), 'http://localhost:~w/start', [Port]),
    format(atom(AnswerURL), 'http://localhost:~w/answer', [Port]),
    session:reset_consultation,
    http_post(StartURL, json(json([category=emulsion])), StartReply, [json_object(dict)]),
    get_dict(question_id, StartReply, Q1Atom),
    atom_string(Q1, Q1Atom),
    http_post(AnswerURL, json(json([question_id=Q1, answer=yes])), _Reply, [json_object(dict)]).

test(reset_returns_status) :-
    test_port(Port),
    format(atom(URL), 'http://localhost:~w/reset', [Port]),
    catch(
        http_post(URL, json(json([dummy=true])), Reply, [json_object(dict)]),
        Error,
        (format('ERROR: ~w~n', [Error]), fail)
    ),
    get_dict(status, Reply, Status),
    atom_string(Status, StatusStr),
    StatusStr == "reset".

test(explain_before_diagnosis_returns_400) :-
    test_port(Port),
    format(atom(URL), 'http://localhost:~w/explain', [Port]),
    session:reset_consultation,
    http_get(URL, _Reply, [json_object(dict), status_code(400)]).

:- end_tests(http_api).
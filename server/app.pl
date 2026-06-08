:- module(app, []).

:- use_module(library(http/http_server)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_files)).

:- use_module(session).
:- use_module(api).
:- use_module(core).
:- use_module(ingredients).
:- use_module(emulsions).
:- use_module(fixes).
:- use_module(question).
:- use_module(diagnose).
:- use_module(explain).
:- use_module(consult).

:- http_handler(root(start), start_handler, [method(post)]).
:- http_handler(root(answer), answer_handler, [method(post)]).
:- http_handler(root(reset), reset_handler, [method(post)]).
:- http_handler(root(explain), explain_handler, [method(get)]).

:- http_handler(root(.), http_reply_file('ui/index.html', []), [method(get)]).

server(Port) :-
    PortOption = [port(Port)],
    http_server(PortOption).

:- initialization(server(8000), main).
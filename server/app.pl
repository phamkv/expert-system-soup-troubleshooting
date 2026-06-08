:- module(app, []).

% Set up file search paths before loading modules
:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/', Base),
   assertz(user:file_search_path(project, Dir)).
:- assertz(user:file_search_path(kb, project(kb))).
:- assertz(user:file_search_path(engine, project(engine))).
:- assertz(user:file_search_path(server_dir, project(server))).

:- use_module(library(http/http_server)).
:- use_module(library(http/http_json)).

:- use_module(kb(ingredients)).
:- use_module(kb(core)).
:- use_module(kb(emulsions)).
:- use_module(kb(fixes)).
:- use_module(server(session)).
:- use_module(engine(diagnose)).
:- use_module(engine(question)).
:- use_module(engine(explain)).
:- use_module(engine(consult)).
:- use_module(server(api)).

:- http_handler(root(start), start_handler, [method(post)]).
:- http_handler(root(answer), answer_handler, [method(post)]).
:- http_handler(root(reset), reset_handler, [method(post)]).
:- http_handler(root(explain), explain_handler, [method(get)]).

% Serve static files from ui/ directory
:- http_handler(root(.), http_reply_from_files('ui', []), [prefix]).

server(Port) :-
    http_server([port(Port)]).

:- initialization(server(8000), main).
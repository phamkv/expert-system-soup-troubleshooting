% Entry point for the Sauce & Emulsion Troubleshooting expert system.
%
% Usage:
%   Start server:  swipl load.pl
%   (runs on port 8000 by default)
%
%   Custom port:   swipl load.pl -- --port=3000
%
%   Run tests:     swipl -g "consult(load),load_tests,run_tests" -t halt

:- use_module(library(http/http_server)).
:- use_module(library(http/http_files)).

% File search paths — resolves relative to this file's location
:- prolog_load_context(file, ThisFile),
   file_directory_name(ThisFile, ProjectRoot),
   assertz(user:file_search_path(project, ProjectRoot)).
:- assertz(user:file_search_path(kb, project(kb))).
:- assertz(user:file_search_path(engine, project(engine))).
:- assertz(user:file_search_path(server, project(server))).
:- assertz(user:file_search_path(data, project(data))).

% String loader (loads human-readable strings from TSV files)
:- use_module(data(string_loader)).

% Knowledge base modules
:- use_module(kb(ingredients)).
:- use_module(kb(core)).
:- use_module(kb(fixes)).
% Domain modules loaded without auto-import (predicates clash across modules)
:- assertz(user:file_search_path(kb, project(kb))),
   load_files([kb(emulsions), kb(dairy), kb(starch), kb(reduction), kb(cooling)], [imports([])]).

% Load strings from TSV into dynamic multifile predicates
:- initialization(string_loader:load_all_strings).

% Session state
:- use_module(server(session)).

% Inference engine
:- use_module(engine(diagnose)).
:- use_module(engine(question)).
:- use_module(engine(explain)).
:- use_module(engine(consult)).

% API handlers
:- use_module(server(api)).

% HTTP routes
:- http_handler(root(start), start_handler, [method(post)]).
:- http_handler(root(answer), answer_handler, [method(post)]).
:- http_handler(root(reset), reset_handler, [method(post)]).
:- http_handler(root(explain), explain_handler, [method(get)]).

% Serve static files from ui/ directory at root
:- prolog_load_context(file, ThisFile2),
   file_directory_name(ThisFile2, ProjectRoot2),
   atom_concat(ProjectRoot2, '/ui', UIDir),
   assertz(user:file_search_path(ui, UIDir)),
   http_handler(root(.), http_reply_from_files(UIDir, []), [prefix]).

% Start the HTTP server
run(Port) :-
    format('Starting Sauce Expert System on port ~w~n', [Port]),
    format('Open http://localhost:~w/ in your browser~n', [Port]),
    http_server([port(Port)]),
    wait.

run :-
    run(8000).

% Block the main thread so the server stays alive
wait :-
    thread_get_message(_).

% Helper for loading tests
load_tests :-
    use_module('test/test_derivation'),
    use_module('test/test_question_select'),
    use_module('test/test_api'),
    use_module('test/test_emulsions'),
    use_module('test/test_dairy'),
    use_module('test/test_starch'),
    use_module('test/test_reduction'),
    use_module('test/test_cooling'),
    use_module('test/test_consultation_paths'),
    use_module('test/test_edge_cases'),
    use_module('test/test_http_api'),
    use_module('test/test_fix_inference'),
    use_module('test/test_explanation'),
    use_module('test/test_string_loader').

:- initialization(run, main).
:- module(load, []).

:- assertz(user:file_search_path(project, '/Users/kevin.pham/PersonalProjects/einis_project/project2')).
:- assertz(user:file_search_path(kb, project('kb'))).
:- assertz(user:file_search_path(engine, project('engine'))).
:- assertz(user:file_search_path(server, project('server'))).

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
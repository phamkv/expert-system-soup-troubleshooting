:- module(session, [
    observed/2,
    already_asked/1,
    current_category/1,
    record_observation/2,
    mark_asked/1,
    set_category/1,
    reset_consultation/0,
    get_observations/1,
    get_asked_questions/1
]).

:- dynamic observed/2.
:- dynamic already_asked/1.
:- dynamic current_category/1.

record_observation(Attribute, Value) :-
    assertz(observed(Attribute, Value)).

mark_asked(QuestionID) :-
    assertz(already_asked(QuestionID)).

set_category(Category) :-
    retractall(current_category(_)),
    assertz(current_category(Category)).

reset_consultation :-
    retractall(observed(_, _)),
    retractall(already_asked(_)),
    retractall(current_category(_)).

get_observations(Observations) :-
    findall(observed(A, V), observed(A, V), Observations).

get_asked_questions(Questions) :-
    findall(Q, already_asked(Q), Questions).
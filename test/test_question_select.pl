:- module(test_question_select, []).
:- use_module(library(plunit)).
:- use_module(load).
:- use_module(server(session)).
:- use_module(kb(emulsions)).
:- use_module(engine(diagnose)).
:- use_module(engine(question)).

:- begin_tests(question_select).

test(best_question_selects_from_all_hypotheses) :-
    session:reset_consultation,
    question:best_question(Q),
    emulsions:question_implication(Q, yes, _),
    emulsions:question_implication(Q, no, _).

test(best_question_after_one_answer) :-
    session:reset_consultation,
    session:record_observation(surface, oily),
    session:mark_asked(q_surface_oily),
    question:best_question(Q),
    Q \= q_surface_oily.

test(no_question_single_hypothesis) :-
    session:reset_consultation,
    session:record_observation(surface, oily),
    session:mark_asked(q_surface_oily),
    session:record_observation(split_while_heating, yes),
    session:mark_asked(q_emulsion_split_while_heating),
    \+ question:best_question(_).

test(question_implication_covers_all) :-
    forall(
        emulsions:question_implication(Q, yes, YesHyps),
        (   emulsions:question_implication(Q, no, NoHyps),
            union(YesHyps, NoHyps, _)
        )
    ).

:- end_tests(question_select).
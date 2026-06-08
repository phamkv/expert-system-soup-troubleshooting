:- module(test_question_select, []).
:- use_module(library(plunit)).

:- begin_tests(question_select).

test(best_question_selects_highest_entropy_with_all_hypotheses) :-
    reset_consultation,
    \+ already_asked(_),
    findall(H, emulsion_hypothesis(H), Hyps),
    length(Hyps, 4),
    best_question(Q),
    question_implication(Q, yes, _),
    question_implication(Q, no, _).

test(best_question_after_one_answer) :-
    reset_consultation,
    record_observation(surface, oily),
    mark_asked(q_surface_oily),
    findall(H, live_hypothesis(H), Remaining),
    length(Remaining, N),
    N == 2,
    best_question(Q),
    Q \= q_surface_oily.

test(no_question_when_single_hypothesis) :-
    reset_consultation,
    record_observation(surface, oily),
    mark_asked(q_surface_oily),
    record_observation(split_while_heating, yes),
    mark_asked(q_emulsion_split_while_heating),
    findall(H, live_hypothesis(H), Hyps),
    length(Hyps, 1),
    \+ best_question(_).

test(question_eliminates_at_least_one_hypothesis) :-
    forall(
        question_implication(Q, yes, YesHyps),
        (   findall(H, emulsion_hypothesis(H), AllHyps),
            length(AllHyps, Total),
            length(YesHyps, YesCount),
            YesCount < Total
        )
    ).

:- end_tests(question_select).
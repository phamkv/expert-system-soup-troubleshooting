:- module(question, [
    best_question/1,
    live_hypothesis/1,
    candidate_question/2,
    question_score/4,
    entropy/3,
    possible_answer/2
]).

:- use_module(library(lists)).

live_hypothesis(H) :-
    possible_hypothesis(H),
    \+ ruled_out(H).

ruled_out(Hypothesis) :-
    possible_hypothesis(Hypothesis),
    \+ consistent_with_observations(Hypothesis).

consistent_with_observations(Hypothesis) :-
    question_implication(Q, Answer, ImpliedHypotheses),
    member(Hypothesis, ImpliedHypotheses),
    observed_answer(Q, Answer).

best_question(Question) :-
    findall(H, live_hypothesis(H), LiveHypotheses),
    LiveHypotheses \= [],
    length(LiveHypotheses, Total),
    Total > 1,
    candidate_question(Question, LiveHypotheses),
    question_score(Question, LiveHypotheses, Total, Score),
    \+ (candidate_question(OtherQ, LiveHypotheses),
        OtherQ \= Question,
        \+ already_asked(OtherQ),
        question_score(OtherQ, LiveHypotheses, Total, OtherScore),
        OtherScore > Score)).

candidate_question(Q, LiveHypotheses) :-
    question_implication(Q, _, ImpliedHypotheses),
    \+ already_asked(Q),
    intersection(LiveHypotheses, ImpliedHypotheses, SurvivorSet),
    SurvivorSet \= [].

question_score(Q, LiveHypotheses, Total, Score) :-
    findall(Count,
        (   possible_answer(Q, Answer),
            question_implication(Q, Answer, Implied),
            intersection(LiveHypotheses, Implied, Survivors),
            length(Survivors, Count)
        ),
        BranchCounts),
    entropy(BranchCounts, Total, Score).

possible_answer(Q, yes).
possible_answer(Q, no) :-
    question_implication(Q, no, _).

entropy(BranchCounts, Total, Score) :-
    findall(PiLogPi,
        (   member(Count, BranchCounts),
            Count > 0,
            Pi is Count / Total,
            PiLogPi is Pi * log(Pi)
        ),
        Terms),
    sum_list(Terms, Sum),
    Score is -Sum.
:- module(question, [
    best_question/1,
    candidate_question/2,
    question_score/4,
    entropy/3,
    possible_answer/2
]).

:- use_module(library(lists)).
:- use_module(server(session)).
:- use_module(engine(diagnose)).

best_question(Question) :-
    findall(H, live_hypothesis(H), LiveHypotheses),
    LiveHypotheses \= [],
    length(LiveHypotheses, Total),
    Total > 1,
    candidate_question(Question, LiveHypotheses),
    question_score(Question, LiveHypotheses, Total, Score),
    \+ worse_question(Question, LiveHypotheses, Total, Score).

worse_question(Question, LiveHypotheses, Total, Score) :-
    candidate_question(OtherQ, LiveHypotheses),
    OtherQ \= Question,
    \+ already_asked(OtherQ),
    question_score(OtherQ, LiveHypotheses, Total, OtherScore),
    OtherScore > Score.

candidate_question(Q, LiveHypotheses) :-
    diagnose:question_implication(Q, yes, YesHyps),
    diagnose:question_implication(Q, no, NoHyps),
    \+ already_asked(Q),
    union(YesHyps, NoHyps, Covered),
    subset(LiveHypotheses, Covered),
    (   YesHyps = []
    ->  true
    ;   intersection(LiveHypotheses, YesHyps, YesSurvivors),
        YesSurvivors \= []
    ),
    (   NoHyps = []
    ->  true
    ;   intersection(LiveHypotheses, NoHyps, NoSurvivors),
        NoSurvivors \= []
    ).

candidate_question(Q, LiveHypotheses) :-
    session:current_category(unsure),
    diagnose:question_implication(Q, yes, YesHyps),
    diagnose:question_implication(Q, no, NoHyps),
    \+ already_asked(Q),
    (   YesHyps = []
    ->  true
    ;   intersection(LiveHypotheses, YesHyps, YesSurvivors),
        YesSurvivors \= []
    ),
    (   NoHyps = []
    ->  true
    ;   intersection(LiveHypotheses, NoHyps, NoSurvivors),
        NoSurvivors \= []
    ).

question_score(Q, LiveHypotheses, Total, Score) :-
    findall(Count,
        (   possible_answer(Q, Answer),
            diagnose:question_implication(Q, Answer, Implied),
            intersection(LiveHypotheses, Implied, Survivors),
            length(Survivors, Count)
        ),
        BranchCounts),
    entropy(BranchCounts, Total, Score).

possible_answer(_Q, yes).
possible_answer(Q, no) :-
    diagnose:question_implication(Q, no, _).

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
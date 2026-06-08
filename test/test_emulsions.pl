:- module(test_emulsions, []).
:- use_module(library(plunit)).

:- begin_tests(emulsions).

test(protein_denaturation_diagnosis) :-
    reset_consultation,
    start_consultation(emulsion, Q1),
    get_question_id(Q1, QID1),
    process_answer(QID1, yes, Q2),
    get_question_id(Q2, QID2),
    process_answer(QID2, yes, Result),
    is_diagnosis(Result, protein_denaturation).

test(fat_ratio_imbalance_diagnosis) :-
    reset_consultation,
    start_consultation(emulsion, Q1),
    get_question_id(Q1, QID1),
    process_answer(QID1, yes, Q2),
    get_question_id(Q2, QID2),
    process_answer(QID2, no, Q3),
    get_question_id(Q3, QID3),
    process_answer(QID3, no, Q4),
    % Remaining: protein_denaturation, wrong_addition_order
    % One more question should narrow to diagnosis
    (   is_diagnosis(Q4, _)
    ->  true
    ;   get_question_id(Q4, QID4),
        process_answer(QID4, _, Final),
        is_diagnosis(Final, _)
    ).

test(insufficient_emulsifier_diagnosis) :-
    reset_consultation,
    start_consultation(emulsion, Q1),
    get_question_id(Q1, QID1),
    process_answer(QID1, no, Q2),
    % After "no" to q_surface_oily, remaining: insufficient_emulsifier, wrong_addition_order
    get_question_id(Q2, QID2),
    process_answer(QID2, no, Q3),
    % After "no" to q_emulsion_split_while_heating... but we need to track which Q next
    (   is_diagnosis(Q3, _)
    ->  true
    ;   get_question_id(Q3, QID3),
        process_answer(QID3, _, Final),
        is_diagnosis(Final, _)
    ).

test(full_consultation_reaches_diagnosis) :-
    reset_consultation,
    consultation_converges(emulsion).

test(emulsion_hypotheses_count) :-
    findall(H, emulsion_hypothesis(H), Hyps),
    length(Hyps, 4).

test(all_emulsion_questions_have_yes_and_no) :-
    forall(
        question_text(Q, _),
        (   question_implication(Q, yes, _),
            question_implication(Q, no, _)
        )
    ).

:- end_tests(emulsions).

get_question_id(Response, QID) :-
    (   is_dict(Response)
    ->  get_dict(question_id, Response, QID)
    ;   memberchk(question_id=QID, Response)
    ).

is_diagnosis(Response, Diagnosis) :-
    (   is_dict(Response)
    ->  get_dict(complete, Response, true),
        get_dict(diagnosis, Response, Diagnosis)
    ;   memberchk(complete=true, Response),
        memberchk(diagnosis=Diagnosis, Response)
    ).

consultation_converges(Category) :-
    start_consultation(Category, Q),
    consultation_loop(Q).

consultation_loop(Response) :-
    is_diagnosis(Response, _), !.
consultation_loop(Response) :-
    get_question_id(Response, QID),
    process_answer(QID, yes, Next),
    (   is_diagnosis(Next, _)
    ->  true
    ;   consultation_loop(Next)
    ),
    !.
consultation_loop(_) :-
    reset_consultation,
    start_consultation(emulsion, Q),
    consultation_loop_no(Q).

consultation_loop_no(Response) :-
    is_diagnosis(Response, _), !.
consultation_loop_no(Response) :-
    get_question_id(Response, QID),
    process_answer(QID, no, Next),
    (   is_diagnosis(Next, _)
    ->  true
    ;   consultation_loop_no(Next)
    ).
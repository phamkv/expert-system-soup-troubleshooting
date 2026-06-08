:- module(test_emulsions, []).
:- use_module(library(plunit)).
:- use_module(load).
:- use_module(server(session)).
:- use_module(kb(emulsions)).
:- use_module(engine(consult)).
:- use_module(engine(diagnose)).

:- begin_tests(emulsions).

test(protein_denaturation_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, _),
    consult:process_answer(q_surface_oily, yes, _R1),
    consult:process_answer(q_emulsion_split_while_heating, yes, json(Fields)),
    memberchk(complete=true, Fields),
    memberchk(diagnosis=protein_denaturation, Fields).

test(emulsion_hypotheses_count) :-
    findall(H, emulsions:emulsion_hypothesis(H), Hyps),
    length(Hyps, 4).

test(all_questions_have_text_and_hint) :-
    forall(
        emulsions:question_implication(Q, _, _),
        (emulsions:question_text(Q, _), emulsions:question_hint(Q, _))
    ).

test(reset_and_rediagnose) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, _),
    consult:process_answer(q_surface_oily, yes, _),
    session:reset_consultation,
    findall(H, diagnose:live_hypothesis(H), Hyps),
    length(Hyps, 4).

:- end_tests(emulsions).
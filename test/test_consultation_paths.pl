:- module(test_consultation_paths, []).
:- use_module(library(plunit)).
:- use_module(server(session)).
:- use_module(engine(consult)).
:- use_module(engine(diagnose)).

:- begin_tests(consultation_paths).

test(protein_denaturation_diagnosis) :-
    drive_to_emulsion_diagnosis(protein_denaturation).

test(fat_ratio_imbalance_diagnosis) :-
    drive_to_emulsion_diagnosis(fat_ratio_imbalance).

test(insufficient_emulsifier_diagnosis) :-
    drive_to_emulsion_diagnosis(insufficient_emulsifier).

test(wrong_addition_order_diagnosis) :-
    drive_to_emulsion_diagnosis(wrong_addition_order).

test(emulsion_diagnosis_includes_fixes) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, yes, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(suggestions=Suggestions, Fields3),
    Suggestions \= [],
    memberchk(explanation=_, Fields3).

test(emulsion_diagnosis_explanation_is_short) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, yes, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(explanation=Explanation, Fields3),
    length(Explanation, Len),
    Len =< 6.

test(dairy_diagnosis_includes_fixes) :-
    session:reset_consultation,
    consult:start_consultation(dairy, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, yes, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(suggestions=Suggestions, Fields3),
    Suggestions \= [].

test(dairy_acid_contraindicates_lemon) :-
    fixes:contraindicated(lemon_juice, casein_coagulation_acid).

test(emulsion_protein_denaturation_contraindicates_egg_yolk) :-
    fixes:contraindicated(egg_yolk, protein_denaturation).

test(emulsion_wrong_order_allows_egg_yolk) :-
    fixes:can_fix(wrong_addition_order, egg_yolk).

test(emulsion_protein_denaturation_only_heat_stable) :-
    fixes:can_fix(protein_denaturation, mustard),
    \+ fixes:can_fix(protein_denaturation, egg_yolk).

test(casein_coagulation_acid_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(dairy, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, yes, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(diagnosis=casein_coagulation_acid, Fields3).

test(dry_starch_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(starch, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    drive_to_target(starch, dry_starch_in_hot_liquid, Q1).

test(undercooked_starch_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(starch, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    drive_to_target(starch, undercooked_starch, Q1).

test(starch_overcooked_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(starch, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    drive_to_target(starch, starch_overcooked, Q1).

test(wrong_starch_type_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(starch, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    drive_to_target(starch, wrong_starch_type, Q1).



test(over_reduction_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(reduction, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, yes, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(diagnosis=over_reduction_scorching, Fields3).

test(under_reduction_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(reduction, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    consult:process_answer(Q1, no, json(Fields2)),
    memberchk(question_id=Q2, Fields2),
    consult:process_answer(Q2, yes, json(Fields3)),
    memberchk(complete=true, Fields3),
    memberchk(diagnosis=under_reduction_wrong_liquid_ratio, Fields3).

test(emulsifier_deactivated_cooling_diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(cooling, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    drive_to_target(cooling, emulsifier_deactivated, Q1).

drive_to_emulsion_diagnosis(Diagnosis) :-
    session:reset_consultation,
    consult:start_consultation(emulsion, json(Fields1)),
    memberchk(question_id=Q1, Fields1),
    drive_to_target(emulsion, Diagnosis, Q1).

drive_to_target(Category, Target, Q) :-
    diagnose:question_implication(Q, Answer, Implied),
    member(Target, Implied),
    !,
    consult:process_answer(Q, Answer, json(Fields)),
    (   memberchk(complete=true, Fields)
    ->  memberchk(diagnosis=Target, Fields)
    ;   memberchk(question_id=NextQ, Fields),
        drive_to_target(Category, Target, NextQ)
    ).

:- end_tests(consultation_paths).
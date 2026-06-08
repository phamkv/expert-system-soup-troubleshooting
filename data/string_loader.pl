:- module(string_loader, [
    load_all_strings/0,
    validate_strings/0
]).

:- use_module(library(csv)).
:- use_module(library(lists)).

load_all_strings :-
    load_questions('data/questions.tsv'),
    load_steps('data/steps.tsv'),
    load_fix_details('data/fix_details.tsv'),
    load_procedural_fixes('data/procedural_fixes.tsv').

load_questions(Path) :-
    csv_read_file(Path, Rows, [separator(0'\t), convert(false)]),
    Rows = [_Header | DataRows],
    forall(member(Row, DataRows), assert_question(Row)).

assert_question(row(Domain, QID, Text, Hint)) :-
    Module =.. [Domain],
    assertz(Module:question_text(QID, Text)),
    assertz(Module:question_hint(QID, Hint)).

load_steps(Path) :-
    csv_read_file(Path, Rows, [separator(0'\t), convert(false)]),
    Rows = [_Header | DataRows],
    forall(member(Row, DataRows), assert_step(Row)).

assert_step(row(Domain, From, To, Summary, Detail)) :-
    Module =.. [Domain],
    assertz(Module:step(From, To, Summary, Detail)).

load_fix_details(Path) :-
    csv_read_file(Path, Rows, [separator(0'\t), convert(false)]),
    Rows = [_Header | DataRows],
    forall(member(Row, DataRows), assert_fix_detail(Row)).

assert_fix_detail(row(Ingredient, Diagnosis, Detail)) :-
    assertz(fixes:fix_detail(Ingredient, Diagnosis, Detail)).

load_procedural_fixes(Path) :-
    csv_read_file(Path, Rows, [separator(0'\t), convert(false)]),
    Rows = [_Header | DataRows],
    forall(member(Row, DataRows), assert_procedural_fix(Row)).

assert_procedural_fix(row(Diagnosis, Action, Detail)) :-
    assertz(fixes:procedural_fix(Diagnosis, Action, Detail)).

validate_strings :-
    validate_question_references,
    validate_step_nodes,
    validate_duplicate_qids,
    validate_duplicate_fix_details,
    validate_duplicate_procedural_fixes.

validate_question_references :-
    forall(domain_question_implication(QID, _, _),
           (   once(domain_question_text(QID, _))
           ->  true
           ;   throw(missing_question_text(QID))
           )).

domain_question_implication(QID, Ans, Hyps) :-
    (   emulsions:question_implication(QID, Ans, Hyps)
    ;   dairy:question_implication(QID, Ans, Hyps)
    ;   starch:question_implication(QID, Ans, Hyps)
    ;   reduction:question_implication(QID, Ans, Hyps)
    ;   cooling:question_implication(QID, Ans, Hyps)
    ).

domain_question_text(QID, Text) :-
    (   emulsions:question_text(QID, Text)
    ;   dairy:question_text(QID, Text)
    ;   starch:question_text(QID, Text)
    ;   reduction:question_text(QID, Text)
    ;   cooling:question_text(QID, Text)
    ).

validate_step_nodes :-
    findall(Node, (domain_step_from(Node), \+ domain_step_to(Node)), Roots),
    findall(Node, (domain_step_to(Node), \+ domain_step_from(Node)), Leaves),
    forall(member(Node, Roots),
           (   domain_symptom(Node, _)
           ->  true
           ;   domain_hypothesis(Node)
           ->  true
           ;   throw(orphan_step_node(Node))
           )),
    forall(member(Node, Leaves),
           (   domain_hypothesis(Node)
           ->  true
           ;   throw(orphan_step_node(Node))
           )).

domain_step_from(Node) :- emulsions:step(Node, _, _, _).
domain_step_from(Node) :- dairy:step(Node, _, _, _).
domain_step_from(Node) :- starch:step(Node, _, _, _).
domain_step_from(Node) :- reduction:step(Node, _, _, _).
domain_step_from(Node) :- cooling:step(Node, _, _, _).

domain_step_to(Node) :- emulsions:step(_, Node, _, _).
domain_step_to(Node) :- dairy:step(_, Node, _, _).
domain_step_to(Node) :- starch:step(_, Node, _, _).
domain_step_to(Node) :- reduction:step(_, Node, _, _).
domain_step_to(Node) :- cooling:step(_, Node, _, _).

domain_step_node(Node) :-
    (   emulsions:step(Node, _, _, _)
    ;   emulsions:step(_, Node, _, _)
    ;   dairy:step(Node, _, _, _)
    ;   dairy:step(_, Node, _, _)
    ;   starch:step(Node, _, _, _)
    ;   starch:step(_, Node, _, _)
    ;   reduction:step(Node, _, _, _)
    ;   reduction:step(_, Node, _, _)
    ;   cooling:step(Node, _, _, _)
    ;   cooling:step(_, Node, _, _)
    ).

domain_symptom(Symptom, Diagnosis) :-
    (   emulsions:symptom(Symptom, Diagnosis)
    ;   dairy:symptom(Symptom, Diagnosis)
    ;   starch:symptom(Symptom, Diagnosis)
    ;   reduction:symptom(Symptom, Diagnosis)
    ;   cooling:symptom(Symptom, Diagnosis)
    ).

domain_hypothesis(H) :-
    emulsions:emulsion_hypothesis(H)
    ;   dairy:dairy_hypothesis(H)
    ;   starch:starch_hypothesis(H)
    ;   reduction:reduction_hypothesis(H)
    ;   cooling:cooling_hypothesis(H).

validate_duplicate_qids :-
    findall(QID, domain_question_text(QID, _), AllQIDs),
    sort(AllQIDs, Sorted),
    (   ord_duplicate(Sorted, Dup)
    ->  throw(duplicate_qid(Dup))
    ;   true
    ).

validate_duplicate_fix_details :-
    findall(Ing-Diag, fixes:fix_detail(Ing, Diag, _), AllPairs),
    sort(AllPairs, Sorted),
    (   ord_duplicate(Sorted, Dup)
    ->  throw(duplicate_fix_detail(Dup))
    ;   true
    ).

validate_duplicate_procedural_fixes :-
    findall(Diag, fixes:procedural_fix(Diag, _, _), AllDiags),
    sort(AllDiags, Sorted),
    (   ord_duplicate(Sorted, Dup)
    ->  throw(duplicate_procedural_fix(Dup))
    ;   true
    ).

ord_duplicate([X, X | _], X) :- !.
ord_duplicate([_, Y | Rest], Dup) :-
    ord_duplicate([Y | Rest], Dup).
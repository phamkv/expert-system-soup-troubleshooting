:- module(consult, [
    start_consultation/2,
    process_answer/3,
    get_explanation/2,
    format_question/2,
    format_diagnosis/2
]).

:- use_module(library(lists)).
:- use_module(server(session)).
:- use_module(kb(emulsions)).
:- use_module(kb(fixes)).
:- use_module(engine(question)).
:- use_module(engine(diagnose)).
:- use_module(engine(explain)).

start_consultation(Category, Response) :-
    reset_consultation,
    (   Category = emulsion
    ->  true
    ;   Category = unsure
    ->  true
    ;   true
    ),
    best_question(Question),
    format_question(Question, Response).

process_answer(QuestionID, Answer, Response) :-
    question_to_observation(QuestionID, Answer, Attribute, Value),
    record_observation(Attribute, Value),
    mark_asked(QuestionID),
    (   diagnosis_reached(Diagnosis)
    ->  format_diagnosis(Diagnosis, Response)
    ;   best_question(NextQuestion)
    ->  format_question(NextQuestion, Response)
    ).

get_explanation(Diagnosis, json([chains=Chains, fixes=Fixes])) :-
    findall(json([from=From, to=To, summary=Summary, detail=Detail]),
            step(From, To, Summary, Detail),
            Chains),
    get_fixes(Diagnosis, FixList),
    Fixes = FixList.

format_question(QuestionID, json([question_id=QuestionID, text=Text, type=Type, hint=Hint])) :-
    question_text(QuestionID, Text),
    Type = yes_no,
    question_hint(QuestionID, Hint).

format_diagnosis(Diagnosis, json([complete=true, diagnosis=Diagnosis, explanation=Explanation, suggestions=Suggestions])) :-
    findall(json([from=From, to=To, summary=Summary, detail=Detail]),
            step(From, To, Summary, Detail),
            Explanation),
    findall(json([ingredient=Ingredient, detail=Detail]),
            (can_fix(broken_emulsion, Ingredient),
             fix_detail(Ingredient, broken_emulsion, Detail)),
            Suggestions).

question_to_observation(q_surface_oily, yes, surface, oily).
question_to_observation(q_surface_oily, no, surface, not_oily).
question_to_observation(q_emulsion_split_while_heating, yes, split_while_heating, yes).
question_to_observation(q_emulsion_split_while_heating, no, split_while_heating, no).
question_to_observation(q_added_oil_slowly, yes, added_oil_slowly, yes).
question_to_observation(q_added_oil_slowly, no, added_oil_slowly, no).
question_to_observation(q_more_oil_than_liquid, yes, oil_ratio, high).
question_to_observation(q_more_oil_than_liquid, no, oil_ratio, normal).
:- module(consult, [
    start_consultation/2,
    process_answer/3,
    get_explanation/2,
    format_question/2,
    format_diagnosis/2
]).

:- use_module(library(lists)).
:- use_module(server(session)).
% Load domain modules without auto-importing (same predicate names clash)
:- load_files([kb(emulsions), kb(dairy), kb(starch), kb(reduction), kb(cooling)], [imports([])]).
:- use_module(kb(fixes)).
:- use_module(engine(question)).
:- use_module(engine(diagnose)).
:- use_module(engine(explain)).

start_consultation(Category, Response) :-
    reset_consultation,
    set_category(Category),
    best_question(Question),
    format_question(Question, Response).

process_answer(QuestionID, Answer, Response) :-
    question_to_observation(QuestionID, Answer, Attribute, Value),
    record_observation(Attribute, Value),
    mark_asked(QuestionID),
    (   diagnosis_reached(Diagnosis)
    ->  format_diagnosis(Diagnosis, Response)
    ;   live_hypotheses_empty
    ->  Response = json([complete=false, status=unsure, message='No hypothesis matches the observations provided'])
    ;   best_question(NextQuestion)
    ->  format_question(NextQuestion, Response)
    ;   Response = json([complete=false, status=unsure, message='Cannot determine a diagnosis with the available information'])
    ).

get_explanation(Diagnosis, json([chains=Chains, fixes=Fixes])) :-
    explain:symptom(Symptom, Diagnosis),
    explain:build_explanation(Symptom, Diagnosis, Steps),
    explain:steps_to_json(Steps, Chains),
    get_fixes(Diagnosis, FixList),
    Fixes = FixList.

format_question(QuestionID, json([question_id=QuestionID, text=Text, type=Type, hint=Hint])) :-
    diagnose:question_text(QuestionID, Text),
    Type = yes_no,
    diagnose:question_hint(QuestionID, Hint).

format_diagnosis(Diagnosis, json([complete=true, diagnosis=Diagnosis, explanation=Explanation, suggestions=Suggestions, procedural_fixes=ProceduralFixes])) :-
    explain:symptom(Symptom, Diagnosis),
    explain:build_explanation(Symptom, Diagnosis, Steps),
    explain:steps_to_json(Steps, Explanation),
    findall(json([ingredient=Ingredient, detail=Detail]),
            (can_fix(Diagnosis, Ingredient),
             fix_detail(Ingredient, Diagnosis, Detail)),
            Suggestions),
    findall(json([action=Action, detail=Detail]),
            procedural_fix(Diagnosis, Action, Detail),
            ProceduralFixes).

% Emulsion observations
question_to_observation(q_surface_oily, yes, surface, oily).
question_to_observation(q_surface_oily, no, surface, not_oily).
question_to_observation(q_emulsion_split_while_heating, yes, split_while_heating, yes).
question_to_observation(q_emulsion_split_while_heating, no, split_while_heating, no).
question_to_observation(q_added_oil_slowly, yes, added_oil_slowly, yes).
question_to_observation(q_added_oil_slowly, no, added_oil_slowly, no).
question_to_observation(q_more_oil_than_liquid, yes, oil_ratio, high).
question_to_observation(q_more_oil_than_liquid, no, oil_ratio, normal).

% Dairy observations
question_to_observation(q_tastes_grainy, yes, texture, grainy).
question_to_observation(q_tastes_grainy, no, texture, not_grainy).
question_to_observation(q_added_acid, yes, acid_ingredient, yes).
question_to_observation(q_added_acid, no, acid_ingredient, no).
question_to_observation(q_heated_above_simmer, yes, heated_above_simmer, yes).
question_to_observation(q_heated_above_simmer, no, heated_above_simmer, no).
question_to_observation(q_sauce_is_greasy, yes, texture, greasy).
question_to_observation(q_sauce_is_greasy, no, texture, not_greasy).
question_to_observation(q_used_high_fat_dairy, yes, fat_level, high).
question_to_observation(q_used_high_fat_dairy, no, fat_level, low).

question_to_observation(q_simmered_long_enough, yes, simmered_enough, yes).
question_to_observation(q_simmered_long_enough, no, simmered_enough, no).

% Starch observations
question_to_observation(q_sauce_is_lumpy, yes, texture, lumpy).
question_to_observation(q_sauce_is_lumpy, no, texture, not_lumpy).
question_to_observation(q_made_roux_first, yes, roux_made, yes).
question_to_observation(q_made_roux_first, no, roux_made, no).
question_to_observation(q_thin_sauce, yes, thickness, thin).
question_to_observation(q_thin_sauce, no, thickness, not_thin).
question_to_observation(q_cooked_very_long, yes, cook_time, long).
question_to_observation(q_cooked_very_long, no, cook_time, short).
question_to_observation(q_sauce_is_dull, yes, appearance, dull).
question_to_observation(q_sauce_is_dull, no, appearance, not_dull).

% Reduction observations
question_to_observation(q_tastes_bitter, yes, taste, bitter).
question_to_observation(q_tastes_bitter, no, taste, not_bitter).
question_to_observation(q_feels_watery, yes, texture, watery).
question_to_observation(q_feels_watery, no, texture, not_watery).
question_to_observation(q_bottom_burnt, yes, bottom, burnt).
question_to_observation(q_bottom_burnt, no, bottom, not_burnt).
question_to_observation(q_large_liquid_volume, yes, liquid_volume, large).
question_to_observation(q_large_liquid_volume, no, liquid_volume, normal).

% Cooling observations
question_to_observation(q_oil_layer_when_cold, yes, oil_layer_cold, yes).
question_to_observation(q_oil_layer_when_cold, no, oil_layer_cold, no).
question_to_observation(q_was_stable_when_warm, yes, stable_warm, yes).
question_to_observation(q_was_stable_when_warm, no, stable_warm, no).
question_to_observation(q_used_emulsifier, yes, emulsifier_used, yes).
question_to_observation(q_used_emulsifier, no, emulsifier_used, no).
question_to_observation(q_cooled_quickly, yes, cooling_rate, fast).
question_to_observation(q_cooled_quickly, no, cooling_rate, slow).
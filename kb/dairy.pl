:- module(dairy, [
    causes/2,
    symptom/2,
    question_implication/3,
    question_text/2,
    question_hint/2,
    step/4,
    observed_answer/2,
    dairy_hypothesis/1,
    diagnosis_problem/2
]).

:- use_module(library(lists)).
:- use_module(kb(ingredients)).
:- use_module(kb(core)).
:- use_module(server(session)).

% ===== Layer 3: Causal Mechanisms =====

causes(acid_plus_heat_on_casein, casein_coagulation).
causes(casein_coagulation, curdled_dairy).
causes(excess_fat, fat_separation).
causes(fat_separation, curdled_dairy).
causes(low_fat, thin_dairy_sauce).

% ===== Layer 4b: Hypothesis Space =====

symptom(grainy_texture, casein_coagulation_heat).
symptom(grainy_texture, casein_coagulation_acid).
symptom(watery_separation, inadequate_reduction).
symptom(greasy_separation, excess_fat_content).
symptom(thin_watery, low_fat_content).

dairy_hypothesis(casein_coagulation_heat).
dairy_hypothesis(casein_coagulation_acid).
dairy_hypothesis(inadequate_reduction).
dairy_hypothesis(excess_fat_content).
dairy_hypothesis(low_fat_content).

% ===== Layer 4c: Question Implication Table =====

question_implication(q_tastes_grainy, yes, [casein_coagulation_heat, casein_coagulation_acid]).
question_implication(q_tastes_grainy, no, [inadequate_reduction, excess_fat_content, low_fat_content]).

question_implication(q_added_acid, yes, [casein_coagulation_acid]).
question_implication(q_added_acid, no, [casein_coagulation_heat, inadequate_reduction, excess_fat_content, low_fat_content]).

question_implication(q_heated_above_simmer, yes, [casein_coagulation_heat]).
question_implication(q_heated_above_simmer, no, [casein_coagulation_acid, inadequate_reduction, excess_fat_content, low_fat_content]).

question_implication(q_sauce_is_greasy, yes, [excess_fat_content]).
question_implication(q_sauce_is_greasy, no, [casein_coagulation_heat, casein_coagulation_acid, inadequate_reduction, low_fat_content]).

question_implication(q_used_high_fat_dairy, yes, [excess_fat_content]).
question_implication(q_used_high_fat_dairy, no, [low_fat_content]).

% Question text mapping
question_text(q_tastes_grainy, 'Does the sauce taste grainy or gritty?').
question_text(q_added_acid, 'Did you add any acidic ingredient (lemon juice, vinegar, wine)?').
question_text(q_heated_above_simmer, 'Did the sauce get hotter than a gentle simmer?').
question_text(q_sauce_is_greasy, 'Does the sauce look greasy or have a separated fat layer (but not grainy)?').
question_text(q_used_high_fat_dairy, 'Did you use high-fat dairy like heavy cream or a lot of butter?').

% Question hints
question_hint(q_tastes_grainy, 'Asking because: grainy texture suggests dairy proteins have curdled, or the sauce is too thin and watery.').
question_hint(q_added_acid, 'Asking because: acid causes casein proteins to coagulate, creating a grainy texture even without high heat.').
question_hint(q_heated_above_simmer, 'Asking because: heating dairy above ~80C causes casein proteins to unfold and clump together, creating a grainy texture.').
question_hint(q_sauce_is_greasy, 'Asking because: a greasy fat layer without graininess means too much fat was added, causing separation rather than curdling.').
question_hint(q_used_high_fat_dairy, 'Asking because: if you used low-fat dairy (skim milk, light cream), the sauce may lack the fat needed for a stable emulsion and stay thin.').

% ===== Layer 4d: Explanation Steps =====

step(grainy_texture, curdled_dairy,
    'Dairy proteins have curdled',
    'Casein proteins in dairy coagulate when exposed to acid or heat, forming grainy curds.').

step(curdled_dairy, casein_coagulation,
    'The dairy has coagulated',
    'When casein proteins coagulate, they form solid curds that create a grainy mouthfeel.').

step(casein_coagulation, casein_coagulation_heat,
    'Heat caused the curdling',
    'Heating dairy sauces above ~80 degrees C causes casein proteins to unfold and clump together.').

step(casein_coagulation, casein_coagulation_acid,
    'Acid caused the curdling',
    'Adding acid (lemon juice, vinegar, wine) lowers the pH, causing casein to coagulate even without heat.').

step(watery_separation, inadequate_reduction,
    'The sauce was not reduced enough',
    'Without sufficient simmering, excess water remains and the sauce stays thin and watery.').

step(greasy_separation, excess_fat_content,
    'Too much fat was added',
    'Excess fat overwhelms the emulsifier and separates from the water phase, creating a greasy layer on top.').

step(thin_watery, low_fat_content,
    'Not enough fat in the dairy',
    'Low-fat dairy does not provide enough fat to form a stable sauce. The result is thin and watery.').

% ===== Observation Mapping =====

observed_answer(q_tastes_grainy, yes) :- observed(texture, grainy).
observed_answer(q_tastes_grainy, no) :- observed(texture, not_grainy).
observed_answer(q_added_acid, yes) :- observed(acid_ingredient, yes).
observed_answer(q_added_acid, no) :- observed(acid_ingredient, no).
observed_answer(q_heated_above_simmer, yes) :- observed(heated_above_simmer, yes).
observed_answer(q_heated_above_simmer, no) :- observed(heated_above_simmer, no).
observed_answer(q_sauce_is_greasy, yes) :- observed(texture, greasy).
observed_answer(q_sauce_is_greasy, no) :- observed(texture, not_greasy).
observed_answer(q_used_high_fat_dairy, yes) :- observed(fat_level, high).
observed_answer(q_used_high_fat_dairy, no) :- observed(fat_level, low).

% ===== Diagnosis → Problem mapping =====

diagnosis_problem(casein_coagulation_heat, curdled_dairy).
diagnosis_problem(casein_coagulation_acid, curdled_dairy).
diagnosis_problem(inadequate_reduction, under_reduction).
diagnosis_problem(excess_fat_content, excess_fat_dairy).
diagnosis_problem(low_fat_content, thin_dairy).
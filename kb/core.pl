:- module(core, [
    protein/1,
    sauce_type/2,
    possible_hypothesis/1,
    emulsifier/1,
    acidic/1,
    thickener/1,
    starch/1
]).

% Layer 1: Base types - proteins that can denature
protein(lecithin).
protein(albumin).
protein(casein).

% Sauce classification
sauce_type(hollandaise, emulsion).
sauce_type(bechamel, starch_thickened).
sauce_type(gravy, starch_thickened).
sauce_type(cream_sauce, dairy).
sauce_type(vinaigrette, emulsion).
sauce_type(mayonnaise, emulsion).

% Hypothesis space - any symptom(_, H) is a possible hypothesis
possible_hypothesis(H) :-
    symptom(_, H).

% Layer 2: Derived properties
emulsifier(X) :- contains(X, lecithin).
emulsifier(X) :- contains(X, mucilage).

acidic(X) :- contains(X, citric_acid).
acidic(X) :- contains(X, acetic_acid).
acidic(X) :- contains(X, lactic_acid).

starch(X) :- contains(X, amylose).
starch(X) :- contains(X, amylopectin).

thickener(X) :- starch(X).
thickener(X) :- contains(X, gelatin).
thickener(X) :- emulsifier(X), fat_content(X, high).
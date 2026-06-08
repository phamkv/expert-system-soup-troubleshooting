:- module(core, [
    protein/1,
    sauce_type/2,
    emulsifier/1,
    acidic/1,
    thickener/1,
    starch/1,
    coagulator/1,
    heat_stable_emulsifier/1
]).

:- use_module(kb(ingredients)).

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

coagulator(X) :- contains(X, P), protein(P), X \= P.

heat_stable_emulsifier(X) :-
    emulsifier(X),
    \+ (contains(X, P), protein(P), denatures_at(P, _)).
:- module(test_string_loader, []).
:- use_module(library(plunit)).
:- use_module(data(string_loader)).
:- load_files([kb(emulsions), kb(dairy), kb(starch), kb(reduction), kb(cooling), kb(fixes)], [imports([])]).

clean_all :-
    retractall(emulsions:question_text(_, _)),
    retractall(emulsions:question_hint(_, _)),
    retractall(emulsions:step(_, _, _, _)),
    retractall(dairy:question_text(_, _)),
    retractall(dairy:question_hint(_, _)),
    retractall(dairy:step(_, _, _, _)),
    retractall(starch:question_text(_, _)),
    retractall(starch:question_hint(_, _)),
    retractall(starch:step(_, _, _, _)),
    retractall(reduction:question_text(_, _)),
    retractall(reduction:question_hint(_, _)),
    retractall(reduction:step(_, _, _, _)),
    retractall(cooling:question_text(_, _)),
    retractall(cooling:question_hint(_, _)),
    retractall(cooling:step(_, _, _, _)),
    retractall(fixes:fix_detail(_, _, _)),
    retractall(fixes:procedural_fix(_, _, _)).

:- begin_tests(string_loader).

test(load_all_strings_asserts_expected_counts) :-
    clean_all,
    string_loader:load_all_strings,
    findall(_, emulsions:question_text(_, _), Eq), length(Eq, 4),
    findall(_, dairy:question_text(_, _), Dq), length(Dq, 6),
    findall(_, starch:question_text(_, _), Sq), length(Sq, 5),
    findall(_, reduction:question_text(_, _), Rq), length(Rq, 4),
    findall(_, cooling:question_text(_, _), Cq), length(Cq, 4),
    NQ is 4 + 6 + 5 + 4 + 4, assertion(NQ =:= 23),
    findall(_, emulsions:question_hint(_, _), Eh), length(Eh, 4),
    findall(_, dairy:question_hint(_, _), Dh), length(Dh, 6),
    findall(_, starch:question_hint(_, _), Sh), length(Sh, 5),
    findall(_, reduction:question_hint(_, _), Rh), length(Rh, 4),
    findall(_, cooling:question_hint(_, _), Ch), length(Ch, 4),
    NH is 4 + 6 + 5 + 4 + 4, assertion(NH =:= 23),
    findall(_, emulsions:step(_, _, _, _), Es), length(Es, 6),
    findall(_, dairy:step(_, _, _, _), Ds), length(Ds, 7),
    findall(_, starch:step(_, _, _, _), Ss), length(Ss, 6),
    findall(_, reduction:step(_, _, _, _), Rs), length(Rs, 4),
    findall(_, cooling:step(_, _, _, _), Cs), length(Cs, 5),
    NSteps is 6 + 7 + 6 + 4 + 5, assertion(NSteps =:= 28),
    findall(_, fixes:fix_detail(_, _, _), FixDetails), length(FixDetails, NF),
    assertion(NF =:= 46),
    findall(_, fixes:procedural_fix(_, _, _), PFixes), length(PFixes, NP),
    assertion(NP =:= 3).

test(validation_passes_on_clean_load) :-
    clean_all,
    string_loader:load_all_strings,
    string_loader:validate_strings.

test(validation_detects_missing_question_reference) :-
    clean_all,
    string_loader:load_all_strings,
    retractall(emulsions:question_text(q_surface_oily, _)),
    retractall(emulsions:question_hint(q_surface_oily, _)),
    catch(string_loader:validate_strings, Error,
          (   Error = missing_question_text(q_surface_oily)
          ->  true
          ;   assertion(fail)
          )).

test(validation_detects_orphan_step_root) :-
    clean_all,
    string_loader:load_all_strings,
    assertz(emulsions:step(unknown_node, broken_emulsion, 'Fake', 'Fake')),
    catch(string_loader:validate_strings, Error,
          (   Error = orphan_step_node(unknown_node)
          ->  true
          ;   assertion(fail)
          )).

test(validation_detects_orphan_step_leaf) :-
    clean_all,
    string_loader:load_all_strings,
    assertz(emulsions:step(oily_surface, unknown_node, 'Fake', 'Fake')),
    catch(string_loader:validate_strings, Error,
          (   Error = orphan_step_node(unknown_node)
          ->  true
          ;   assertion(fail)
          )).

test(validation_detects_duplicate_qid) :-
    clean_all,
    string_loader:load_all_strings,
    assertz(emulsions:question_text(q_surface_oily, 'Dup')),
    catch(string_loader:validate_strings, Error,
          (   Error = duplicate_qid(q_surface_oily)
          ->  true
          ;   assertion(fail)
          )).

test(validation_detects_duplicate_fix_detail) :-
    clean_all,
    string_loader:load_all_strings,
    assertz(fixes:fix_detail(mustard, protein_denaturation, 'Dup')),
    catch(string_loader:validate_strings, Error,
          (   Error = duplicate_fix_detail(mustard-protein_denaturation)
          ->  true
          ;   assertion(fail)
          )).

test(validation_detects_duplicate_procedural_fix) :-
    clean_all,
    string_loader:load_all_strings,
    assertz(fixes:procedural_fix(over_reduction_scorching, 'Dup', 'Dup')),
    catch(string_loader:validate_strings, Error,
          (   Error = duplicate_procedural_fix(over_reduction_scorching)
          ->  true
          ;   assertion(fail)
          )).

:- end_tests(string_loader).
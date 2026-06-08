## 1. TSV Data Files

- [x] 1.1 Create `data/questions.tsv` with columns: domain, qid, text, hint. Migrate all question strings from `kb/emulsions.pl`, `kb/dairy.pl`, `kb/starch.pl`, `kb/reduction.pl`, `kb/cooling.pl`.
- [x] 1.2 Create `data/steps.tsv` with columns: from, to, summary, detail. Migrate all `step/4` string pairs from the 5 domain modules.
- [x] 1.3 Create `data/fix_details.tsv` with columns: ingredient, diagnosis, detail. Migrate all `fix_detail/3` strings from `kb/fixes.pl`.
- [x] 1.4 Create `data/procedural_fixes.tsv` with columns: diagnosis, action, detail. Migrate all `procedural_fix/3` strings from `kb/fixes.pl`.
- [x] 1.5 Verify TSV files tab-delimited, no quoting needed. Add `data/README.md` documenting schema conventions.

## 2. String Loader Module

- [x] 2.1 Create `data/string_loader.pl` module exporting `load_all_strings/0` and `validate_strings/0`.
- [x] 2.2 Implement `load_questions/1` using `csv_read_file/3` with `separator(0'\t)` and `convert(false)`, asserting `question_text/2` and `question_hint/2` as dynamic facts.
- [x] 2.3 Implement `load_steps/1` asserting `step/4` as dynamic facts from TSV.
- [x] 2.4 Implement `load_fix_details/1` asserting `fix_detail/3` as dynamic facts from TSV.
- [x] 2.5 Implement `load_procedural_fixes/1` asserting `procedural_fix/3` as dynamic facts from TSV.
- [x] 2.6 Implement `validate_strings/0`: check every `question_implication/3` has matching `question_text/2`; check every `step/4` node appears in `symptom/2` or a domain hypothesis; check for duplicate QIDs, (Ingredient, Diagnosis) pairs, and Diagnosis atoms. Throw on any violation.

## 3. Strip Hardcoded Strings from Domain Modules

- [x] 3.1 Remove `question_text/2`, `question_hint/2`, and `step/4` facts from `kb/emulsions.pl`. Keep causal logic, implications, observations.
- [x] 3.2 Remove `question_text/2`, `question_hint/2`, and `step/4` facts from `kb/dairy.pl`.
- [x] 3.3 Remove `question_text/2`, `question_hint/2`, and `step/4` facts from `kb/starch.pl`.
- [x] 3.4 Remove `question_text/2`, `question_hint/2`, and `step/4` facts from `kb/reduction.pl`.
- [x] 3.5 Remove `question_text/2`, `question_hint/2`, and `step/4` facts from `kb/cooling.pl`.
- [x] 3.6 Remove `fix_detail/3` and `procedural_fix/3` facts from `kb/fixes.pl`. Keep `can_fix/2`, `needs_property/2`, `contraindicated/2`, and other logic rules.

## 4. Wire Startup Sequence

- [x] 4.1 Add `:- use_module(data(string_loader)).` to `load.pl`.
- [x] 4.2 Add `:- string_loader:load_all_strings.` after module imports and before domain modules load in `load.pl`.
- [x] 4.3 Verify `load.pl` still starts server successfully (`swipl load.pl -- --port=8000` smoke test).

## 5. Tests

- [x] 5.1 Create `test/test_string_loader.pl` — test that `load_all_strings/0` asserts expected counts of facts from TSV.
- [x] 5.2 Add test: validation detects missing `question_text/2` reference.
- [x] 5.3 Add test: validation detects orphan `step/4` node.
- [x] 5.4 Add test: validation detects duplicate QID.
- [x] 5.5 Add test: validation detects duplicate `(Ingredient, Diagnosis)` in fix details.
- [x] 5.6 Add test: validation detects duplicate `Diagnosis` in procedural fixes.
- [x] 5.7 Run full test suite (`swipl -g "consult(load),load_tests,run_tests" -t halt`) and verify all existing tests pass.
- [x] 5.8 Update `load_tests` in `load.pl` to include `test/test_string_loader`.

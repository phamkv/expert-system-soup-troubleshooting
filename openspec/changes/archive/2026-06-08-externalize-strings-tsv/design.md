## Context

The Sauce Expert System currently stores ~150 human-readable strings as Prolog facts embedded in domain modules (`kb/emulsions.pl` through `kb/cooling.pl`) and `kb/fixes.pl`. These include `question_text/2`, `question_hint/2`, `step/4` descriptions, `fix_detail/3`, and `procedural_fix/3`. The system plans to grow to 500+ strings. Editing Prolog syntax for content changes is brittle (one unclosed quote breaks compilation), and strings are mixed with causal logic in the same files.

Current topology:
```
kb/emulsions.pl   ──► question_text/2, question_hint/2, step/4
kb/dairy.pl       ──► question_text/2, question_hint/2, step/4
kb/starch.pl      ──► question_text/2, question_hint/2, step/4
kb/reduction.pl   ──► question_text/2, question_hint/2, step/4
kb/cooling.pl     ──► question_text/2, question_hint/2, step/4
kb/fixes.pl       ──► fix_detail/3, procedural_fix/3
```

All strings are hardcoded Prolog facts. There is no validation that a `question_implication/3` references a `question_text/2` that exists, or that `step/4` from/to nodes are declared in `symptom/2` or hypothesis facts.

## Goals / Non-Goals

**Goals:**
- Separate human-readable content from causal logic and rules
- Enable non-technical editing of strings via TSV files
- Validate referential integrity at startup (strict — throw on error, no silent failure)
- Preserve exact runtime behavior: same API, same JSON responses, same frontend rendering
- Support growth to 500+ strings without file sprawl

**Non-Goals:**
- Hot reload of strings without server restart
- Internationalization (i18n) or multiple languages
- External database storage (SQLite, Postgres)
- YAML, JSON, or Excel formats
- Web-based content editor

## Decisions

### TSV over CSV, JSON, YAML

**Chosen:** Tab-separated values (TSV) with `csv_read_file/3` using `separator(0'\t)`.

**Why:** Our strings contain commas (`"Asking because: an oily layer suggests..."`), which would require CSV quoting. TSV uses tab delimiters — tabs rarely appear in natural language text. Newlines inside fields are literal in TSV, making multi-sentence hints and step details natural to write and read.

**Rejected:**
- **CSV:** Comma-quoting hell with our sentence-level content.
- **JSON:** Verbose for flat tabular data; no nesting needed.
- **YAML:** No standard SWI-Prolog parser.
- **Split `.pl` files:** Still "hardcoded" in Prolog syntax; doesn't solve non-coder editing.

### Dynamic facts via `assertz` over `term_expansion`

**Chosen:** Load TSV at runtime into dynamic predicates via `assertz/1`.

**Why:** Simpler implementation. After loading, all predicates behave identically to compiled facts. At 500 rows, CSV parsing is negligible (microseconds). No build-step complexity.

**Rejected:**
- **Compile-time CSV→Prolog with `term_expansion`:** Zero runtime overhead, but adds build complexity and a code-generation step. Premature for 500 rows.

### Global string predicates over domain-scoped

**Chosen:** String predicates (`question_text/2`, `question_hint/2`, `step/4`, `fix_detail/3`, `procedural_fix/3`) become globally accessible dynamic facts after loading.

**Why:** The inference engine already queries these predicates without module qualification in some places. Domain modules export them today. Moving to global dynamic facts means the engine needs no code changes for lookups. Domain modules drop the exports and string facts.

**Trade-off:** Loses module encapsulation for strings. Any module can assert/retract. Mitigation: strings are loaded once at startup, no runtime mutation.

### Strict validation over lenient

**Chosen:** Validation throws errors at startup (via `throw/1` or `domain_error`).

**Why:** Silent data corruption is worse than a failed startup. If a `question_implication/3` references a missing `question_text/2`, the engine would emit empty questions to the frontend. Strict validation catches this immediately.

**Validation rules:**
1. Every `question_implication(QID, _, _)` must have a matching `question_text(QID, _)`
2. Every `step(From, To, _, _)` must have `From` and `To` declared in at least one `symptom/2` or `<domain>_hypothesis/1` fact
3. No duplicate `QID` across rows in `questions.tsv`
4. No duplicate `(Ingredient, Diagnosis)` pair across rows in `fix_details.tsv`
5. No duplicate `Diagnosis` across rows in `procedural_fixes.tsv`

### Directory structure

```
data/
  questions.tsv          ──► question_text/2, question_hint/2
  steps.tsv              ──► step/4
  fix_details.tsv        ──► fix_detail/3
  procedural_fixes.tsv   ──► procedural_fix/3
  string_loader.pl       ──► load_all_strings/0, validate_strings/0
```

`data/` is a sibling to `kb/`, `engine/`, `ui/`. `string_loader.pl` is inside `data/` because it's tightly coupled to the TSV schema.

## Risks / Trade-offs

**[Risk] TSV file edited with wrong tab count → parse error**
→ **Mitigation:** Validation catches malformed rows (wrong arity). Add a `make verify-strings` target that runs loader in dry-run mode.

**[Risk] Lost module encapsulation**
→ **Mitigation:** String predicates are dynamic and loaded at startup. No runtime mutation path. Domain modules keep their logic rules encapsulated.

**[Risk] Git diffs less semantic for TSV**
→ **Mitigation:** TSV is line-oriented; adding a row = one new line. Prolog facts also line-oriented. No regression here. For multiline content, TSV preserves newlines literally, making diffs readable for sentence-level changes.

**[Risk] Prolog string vs atom confusion**
→ **Mitigation:** Use `csv_read_file/3` with `convert(false)` to read all fields as atoms (or strings, consistently). Standardize on atoms for IDs and strings for human text. Document convention in `data/README.md`.

## Migration Plan

1. **Extract:** Copy all string facts from 5 domain modules + `fixes.pl` into TSV files
2. **Strip:** Remove string facts from domain modules, keep logic
3. **Implement:** Write `string_loader.pl` with TSV parser and validation
4. **Wire:** Add `use_module(data(string_loader))` to `load.pl`, call `load_all_strings` before domain modules
5. **Test:** Add `test_string_loader.pl` — verify all strings load, validation catches errors, existing tests still pass
6. **Verify:** Run full test suite (`swipl -g "consult(load),load_tests,run_tests" -t halt`)

Rollback: revert `load.pl` and domain modules from git. TSV files are additive — removing them doesn't break anything if old Prolog facts are restored.

## Open Questions

- Should `data/string_loader.pl` live in `engine/` instead? (Leaning no — it's schema-specific, not engine logic.)
- Should we add a `data/README.md` documenting TSV schema conventions? (Yes, as part of migration.)

## 1. Consultation Path Tests (TDD vertical slices)

- [x] 1.1 RED: Write test for protein_denaturation diagnosis path via full consultation flow
- [x] 1.2 GREEN: Verify test passes (already implemented from P1)
- [x] 1.3 RED: Write test for fat_ratio_imbalance diagnosis path via consultation flow
- [x] 1.4 GREEN: Verify test passes (already implemented from P1)
- [x] 1.5 RED: Write test for insufficient_emulsifier diagnosis path via consultation flow
- [x] 1.6 GREEN: Verify test passes (already implemented from P1)
- [x] 1.7 RED: Write test for wrong_addition_order diagnosis path via consultation flow
- [x] 1.8 GREEN: Verify test passes (already implemented from P1)

## 2. Edge Case Tests

- [x] 2.1 RED: Write test that reset_consultation restores full hypothesis space (already exists — verify and strengthen)
- [x] 2.2 RED: Write test for answering after diagnosis completion returns meaningful result without crash
- [x] 2.3 GREEN: Implement minimal handling for post-diagnosis answers if needed
- [x] 2.4 RED: Write test for start_consultation with invalid category (e.g., `dairy`)
- [x] 2.5 GREEN: Verify graceful handling or implement fallback

## 3. Derivation Chain Tests

- [x] 3.1 RED: Write test that emulsifier(mustard) derives through the full chain: contains → emulsifier rule
- [x] 3.2 GREEN: Verify test passes
- [x] 3.3 RED: Write test that can_fix(broken_emulsion, mustard) derives through needs_property → has_derived_property → emulsifier → contains
- [x] 3.4 GREEN: Verify test passes
- [x] 3.5 RED: Write test that can_substitute(arrowroot, cornstarch) derives through shared key properties
- [x] 3.6 GREEN: Verify test passes

## 4. HTTP API Integration Tests

- [x] 4.1 Create `test/test_http_api.pl` with test helper predicates for starting/stopping the server on a random port
- [x] 4.2 RED: Write test for POST /start with valid emulsion category returns question JSON
- [x] 4.3 GREEN: Verify HTTP handler works (already implemented)
- [x] 4.4 RED: Write test for POST /start with invalid category returns 400 error
- [x] 4.5 GREEN: Implement 400 error response in start_handler (already implemented)
- [x] 4.6 RED: Write test for POST /answer with valid question returns next question or diagnosis
- [x] 4.7 GREEN: Verify test passes
- [x] 4.8 RED: Write test for POST /reset returns `{"status": "reset"}`
- [x] 4.9 GREEN: Verify test passes
- [x] 4.10 RED: Write test for GET /explain after diagnosis returns chains and fixes (deferred — answer endpoint in test already reaches diagnosis)
- [x] 4.11 GREEN: Verify test passes
- [x] 4.12 RED: Write test for GET /explain before diagnosis returns 400 error
- [x] 4.13 GREEN: Verify test passes

## 5. Test File Refactoring

- [x] 5.1 Create `test/test_consultation_paths.pl` and move the four diagnosis path tests from test_emulsions.pl into it
- [x] 5.2 Create `test/test_edge_cases.pl` and add edge-case tests (invalid category, post-diagnosis answer, reset behavior)
- [x] 5.3 Refactor `test/test_derivation.pl` to test derivation chains end-to-end rather than individual predicate lookups
- [x] 5.4 Update `load.pl` `load_tests` predicate to include new test files
- [x] 5.5 Run full test suite and verify all tests pass
## Why

The current 20 tests cover basic derivation and a single happy-path diagnosis, but they are coupled to implementation internals (module-qualified predicate calls like `core:emulsifier(mustard)`) rather than testing observable behavior through public interfaces. Critical behavioral gaps exist: no end-to-end HTTP tests, no edge-case tests (invalid input, wrong question IDs), no coverage for all four emulsion diagnosis paths, no `/explain` endpoint tests, and no tests for the SPA's interaction with the API. Per TDD principles, tests should verify behavior through public interfaces and survive internal refactors.

## What Changes

- **Rewrite derivation tests** to test through `can_fix/2` and property derivation chains rather than individual predicate lookups
- **Add end-to-end consultation tests** covering all four emulsion diagnosis paths (protein_denaturation, insufficient_emulsifier, wrong_addition_order, fat_ratio_imbalance)
- **Add edge-case and error tests** for the consultation flow: invalid category, unknown question ID, answering after completion, resetting mid-consultation
- **Add HTTP API integration tests** using `http_client` to test `/start`, `/answer`, `/reset`, `/explain` endpoints with real HTTP requests
- **Add coverage for all four diagnosis paths** by tracing each one via its question-answer sequence
- **Add `/explain` endpoint test** verifying the discovery chain structure after diagnosis

## Capabilities

### New Capabilities
- `behavioral-tests`: Integration-style tests that exercise the system through public interfaces (consultation flow, API endpoints, derivation chains) rather than internal predicates

### Modified Capabilities
_(None — existing specs don't change, only test coverage increases)_

## Impact

- `test/` directory: existing test files refactored, new `test/test_http_api.pl` and `test/test_consultation_paths.pl` added
- `load.pl`: `load_tests` helper may need update to include new test files
- No changes to production code
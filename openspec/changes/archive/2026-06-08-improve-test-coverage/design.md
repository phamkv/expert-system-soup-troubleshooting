## Context

The project has 20 passing tests across 4 test files. These tests exercise the system but suffer from two problems:

1. **Implementation coupling**: Tests call internal predicates directly (e.g., `core:emulsifier(mustard)`, `fixes:can_fix/2`) via module-qualified names. If we refactor the knowledge base structure, rename modules, or change derivation paths, these tests break even if user-facing behavior is unchanged.

2. **Coverage gaps**: Only one of four emulsion diagnosis paths is tested end-to-end. No tests exercise the HTTP API layer, invalid inputs, the `/explain` endpoint, or edge cases like answering after diagnosis completion.

The public interfaces are: `consult:start_consultation/2`, `consult:process_answer/3`, `session:reset_consultation/0`, and the four HTTP endpoints (`/start`, `/answer`, `/reset`, `/explain`).

## Goals / Non-Goals

**Goals:**
- Test all four emulsion diagnosis paths via the consultation flow (`start_consultation` → `process_answer` sequence)
- Test edge cases: invalid category, unknown question ID, resetting mid-consultation
- Add HTTP API integration tests that exercise the server endpoints directly
- Refactor existing derivation tests to verify behavior through derivation chains rather than individual predicate lookups
- Follow TDD vertical-slice approach: one test at a time, minimal code to pass

**Non-Goals:**
- Testing the SPA frontend (JavaScript testing is out of scope for Prolog tests)
- Adding tests for unimplemented features (multi-user sessions, undo, other problem families)
- Performance or load testing
- Changing any production code behavior (only adding test coverage)

## Decisions

### D1: Test through consultation flow, not internal predicates
**Choice**: New tests use `start_consultation/2` and `process_answer/3` as the entry points, verifying the full chain from question selection through diagnosis.
**Alternatives**: Continue calling `diagnose:ruled_out/1`, `question:best_question/1` directly.
**Rationale**: These are the public API. Tests through them survive any internal refactor. They verify the actual user-facing behavior.

### D2: HTTP tests use `http_client` against a running server
**Choice**: Start the server in a test setup, hit endpoints with `http_get`/`http_post`, verify JSON responses. Teardown kills the server.
**Alternatives**: Mock the HTTP layer; test handlers directly without HTTP.
**Rationale**: End-to-end HTTP tests catch serialization issues, routing bugs, and handler wiring problems that direct predicate calls miss. SWI-Prolog's `http_client` makes this straightforward.

### D3: Separate test files by behavioral scope
**Choice**: Organize tests into files by what they test behaviorally:
- `test_consultation_paths.pl` — all four diagnosis paths via consultation flow
- `test_http_api.pl` — HTTP endpoint tests
- `test_derivation.pl` — kept but refactored to test derivation chains
- `test_edge_cases.pl` — invalid inputs, reset behavior, session state

**Alternatives**: One large test file; or keep current 4-file structure.
**Rationale**: Grouping by behavioral scope makes it easy to run related tests and see which behaviors break.

### D4: TDD vertical-slice approach — one test per cycle
**Choice**: Each task in the task list is a single RED-GREEN cycle: write one test, verify it fails, write minimal code to pass.
**Alternatives**: Write all tests first, then implement.
**Rationale**: Per the TDD skill guidance, horizontal slicing produces tests that test imagined behavior. Vertical slices ensure each test is grounded in real behavior.

## Risks / Trade-offs

- **[HTTP test port conflicts] → Mitigation**: Use a random high port for test server instances. Kill the server process in test teardown.
- **[Test execution time] → Mitigation**: HTTP tests start/stop the server per test suite, not per test. Under 5 seconds total.
- **[Module-qualified calls in existing tests] → Mitigation**: Refactor incrementally. Don't rewrite all existing tests at once; add new behavioral tests alongside existing ones, then replace the old ones once the new ones provide equivalent coverage.
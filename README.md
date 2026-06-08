# Sauce & Emulsion Troubleshooting — Rule-Based Expert System

A Prolog-based expert system that diagnoses sauce problems through entropy-guided interrogation and derives fixes from first principles.

## Requirements

- [SWI-Prolog](https://www.swi-prolog.org/) >= 8.x

## How to Run

```bash
# Start the server (default port 8000)
swipl load.pl
```

Then open **http://localhost:8000** in your browser.

The SPA lets you:
1. Select "Broken Emulsion" or "I'm not sure"
2. Answer yes/no questions about observable symptoms
3. View the diagnosis, causal chain, and suggested fixes

Press Ctrl+C to stop the server.

## API Endpoints

| Endpoint | Method | Body | Response |
|---|---|---|---|
| `/start` | POST | `{"category": "emulsion"}` or `{"category": "unsure"}` | First question |
| `/answer` | POST | `{"question_id": "q_xxx", "answer": "yes"}` or `"...no"` | Next question or diagnosis |
| `/reset` | POST | — | `{"status": "reset"}` |
| `/explain` | GET | — | `{"chains": [...], "fixes": [...]}` |

Example consultation via curl:

```bash
curl -s -X POST http://localhost:8000/start \
  -H "Content-Type: application/json" \
  -d '{"category":"emulsion"}' | python3 -m json.tool

curl -s -X POST http://localhost:8000/answer \
  -H "Content-Type: application/json" \
  -d '{"question_id":"q_surface_oily","answer":"yes"}' | python3 -m json.tool
```

## How to Test

```bash
# Run all tests
swipl -g "consult(load),load_tests,run_tests" -t halt

# Run individual test suites
swipl -g "consult(load),use_module('test/test_derivation'),run_tests(derivation)" -t halt
swipl -g "consult(load),use_module('test/test_question_select'),run_tests(question_select)" -t halt
swipl -g "consult(load),use_module('test/test_api'),run_tests(api)" -t halt
swipl -g "consult(load),use_module('test/test_emulsions'),run_tests(emulsions)" -t halt
```

## Interactive Testing (SWI-Prolog REPL)

```prolog
?- consult(load).
% ... modules loaded ...

?- start_consultation(emulsion, R).
R = json([question_id=q_surface_oily, text='Is there an oily layer on the surface?', ...])

?- process_answer(q_surface_oily, yes, R).
R = json([question_id=q_emulsion_split_while_heating, ...])

?- process_answer(q_emulsion_split_while_heating, yes, R).
R = json([complete=true, diagnosis=protein_denaturation, ...])
```

## Project Structure

```
project2/
├── kb/                    # Knowledge base modules
│   ├── core.pl            # Base types, derived property rules
│   ├── ingredients.pl     # Composition data, thresholds
│   ├── emulsions.pl       # Emulsion domain: rules, hypotheses, questions, explanations
│   └── fixes.pl           # Property-based fix derivation
├── engine/                # Inference engine
│   ├── question.pl        # Entropy-based question selection
│   ├── diagnose.pl        # Hypothesis ruling and completion detection
│   ├── explain.pl         # Diagnosis chain narrative assembly
│   └── consult.pl         # Consultation flow controller
├── server/                # HTTP server + API
│   ├── api.pl             # HTTP handler predicates
│   └── session.pl         # Single-user session state
├── ui/                    # Frontend
│   └── index.html         # Single SPA file (Alpine.js + Tailwind CDN)
├── test/                  # Test suite (SWI-Prolog plunit)
│   ├── test_derivation.pl
│   ├── test_question_select.pl
│   ├── test_api.pl
│   └── test_emulsions.pl
├── load.pl                # Entry point: module loader + server startup
└── PLAN.md                # Full design document
```
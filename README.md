# Sauce & Emulsion Troubleshooting — Rule-Based Expert System

This project was mainly implemented using AI. The goal was hands-on practice with OpenCode and OpenSpec. A Prolog-based expert system that diagnoses sauce problems through entropy-guided interrogation and derives fixes from first principles using property-based reasoning and contraindication rules.

<img src="ui/1.png">
<img src="ui/2.png">
<img src="ui/3.png">

## Requirements

- [SWI-Prolog](https://www.swi-prolog.org/) >= 8.x

## How to Run

```bash
# Start the server (default port 8000)
swipl load.pl
```

Then open **http://localhost:8000** in your browser.

The SPA lets you:
1. Select a sauce category (Emulsion, Dairy, Starch-thickened, Reduced, Cooled, or Unsure)
2. Answer yes/no questions about observable symptoms
3. View the diagnosis, filtered causal chain (3-5 steps), and diagnosis-specific fix suggestions

Press Ctrl+C to stop the server.

## API Endpoints

| Endpoint | Method | Body | Response |
|---|---|---|---|
| `/start` | POST | `{"category": "emulsion"}` or `{"category": "dairy"}` etc. | First question |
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
swipl -g "consult(load),consult('test/test_derivation.pl'),run_tests(derivation)" -t halt
swipl -g "consult(load),consult('test/test_explanation.pl'),run_tests(explanation)" -t halt
swipl -g "consult(load),consult('test/test_fix_inference.pl'),run_tests(fix_inference)" -t halt
swipl -g "consult(load),consult('test/test_api.pl'),run_tests(api)" -t halt
```

## Architecture: Property-Based Fix Inference

The system discovers fix ingredients from first principles, not from lookup tables:

```
can_fix(Diagnosis, Ingredient) :-
    needs_property(Diagnosis, Property),
    has_derived_property(Ingredient, Property),
    \+ contraindicated(Ingredient, Diagnosis).
```

- `needs_property/2` declares what property a diagnosis requires (e.g., `needs_property(protein_denaturation, heat_stable_emulsifier)`)
- `has_derived_property/2` derives ingredient properties from composition data
- `contraindicated/2` blocks inappropriate fixes (e.g., `contraindicated(egg_yolk, protein_denaturation)` — the same emulsifier that denatured shouldn't be re-added)

This means **any new ingredient added to `ingredients.pl`** that has the required derived property will automatically appear as a fix suggestion, without needing any explicit wiring.

## Diagnosis-Specific Fixes

Different root causes within the same category get **different** fix suggestions. For example:
- `protein_denaturation` → suggests mustard (heat-stable emulsifier) but NOT egg yolk (same emulsifier would denature again)
- `wrong_addition_order` → suggests both mustard and egg yolk (any emulsifier can re-emulsify if added slowly)

This is achieved by keying `needs_property/2` and `fix_detail/3` to specific diagnosis atoms rather than coarse problem types.

## Explanation Chain Filtering

The discovery view shows only the steps on the diagnosed causal path (3-5 steps), not all 25 steps across all domains. The `build_explanation/3` predicate walks from symptom to root cause via the `step/4` graph.

## Project Structure

```
project2/
├── kb/                    # Knowledge base modules
│   ├── core.pl            # Base types, derived properties, heat_stable_emulsifier
│   ├── ingredients.pl     # Composition data, thresholds, fat content
│   ├── emulsions.pl       # Emulsion domain: rules, hypotheses, questions, explanations
│   ├── dairy.pl           # Dairy domain
│   ├── starch.pl          # Starch-thickened domain
│   ├── reduction.pl        # Over/under-reduction domain
│   ├── cooling.pl          # Separation-after-cooling domain
│   └── fixes.pl           # Contraindication rules, needs_property, fix_detail
├── engine/                # Inference engine
│   ├── question.pl         # Entropy-based question selection
│   ├── diagnose.pl         # Hypothesis ruling and completion detection
│   ├── explain.pl          # Filtered explanation chain assembly + fix suggestions
│   └── consult.pl          # Consultation flow controller
├── server/                # HTTP server + API
│   ├── api.pl             # HTTP handler predicates
│   └── session.pl          # Single-user session state
├── ui/                    # Frontend
│   └── index.html         # Single SPA file (Alpine.js + Tailwind CDN)
├── test/                  # Test suite (SWI-Prolog plunit)
│   ├── test_derivation.pl     # Property derivation, contraindication tests
│   ├── test_fix_inference.pl  # Fix inference, diagnosis-specific suggestion tests
│   ├── test_explanation.pl     # Explanation chain filtering tests
│   ├── test_emulsions.pl       # Emulsion domain tests
│   ├── test_dairy.pl           # Dairy domain tests
│   ├── test_starch.pl          # Starch domain tests
│   ├── test_reduction.pl       # Reduction domain tests
│   ├── test_cooling.pl         # Cooling domain tests
│   ├── test_consultation_paths.pl # End-to-end consultation path tests
│   ├── test_edge_cases.pl      # Edge case tests
│   ├── test_question_select.pl  # Question selection tests
│   └── test_api.pl              # HTTP API tests
├── load.pl                # Entry point: module loader + server startup
└── PLAN.md                # Full design document
```
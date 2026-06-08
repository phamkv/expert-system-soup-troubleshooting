## Why

The project needs a working skeleton that demonstrates the core value proposition: a Prolog-based expert system that diagnoses sauce problems through entropy-guided interrogation and derives fixes from first principles. P1 establishes the entire vertical slice — server, knowledge base, inference engine, and UI — for the emulsions domain, so that later phases add breadth (more problem families) rather than depth (new architecture).

## What Changes

- **SWI-Prolog HTTP server** with `/start`, `/answer`, `/reset`, and `/explain` JSON API endpoints
- **`core.pl`** — base types, meta-rules, session state predicates (`observed/2`, `already_asked/1`, `reset_consultation/0`)
- **`ingredients.pl`** — composition data (`contains/2`, `protein/1`, `denatures_at/2`, `fat_content/2`, physical properties)
- **`emulsions.pl`** — emulsion-domain rules, `symptom/2` hypotheses, `question_implication/3` table, `step/4` explanations
- **`question.pl`** — entropy-based `best_question/1` selector using `question_implication/3`
- **`consult.pl`** — consultation flow controller orchestrating question selection and diagnosis
- **`diagnose.pl`** — hypothesis generation and ruling-out logic
- **`explain.pl`** — walks diagnosis chain, assembles narrative from `step/4`
- **`api.pl`** — HTTP handler modules for each endpoint
- **`session.pl`** — single-user session management (no session IDs for P1)
- **`index.html`** — SPA landing page, yes/no question wizard, and diagnosis display using Alpine.js + Tailwind
- **Basic test suite** — derivation tests, question selection tests, API endpoint tests

## Capabilities

### New Capabilities
- `prolog-server`: SWI-Prolog HTTP server with JSON API endpoints for consultation flow
- `knowledge-base`: Prolog knowledge base with base facts, derived properties, causal mechanisms, and fix rules for the emulsions domain
- `inference-engine`: Entropy-based question selection, hypothesis ruling, diagnosis, and explanation generation
- `spa-frontend`: Single-page application (Alpine.js + Tailwind) for category selection, question wizard, and diagnosis/discovery view

### Modified Capabilities
_(None — this is a greenfield project)_

## Impact

- **New codebase**: All files under `server/`, `engine/`, `kb/`, `ui/`, and `test/` are new
- **Dependencies**: SWI-Prolog (>= 8.x), Alpine.js (CDN), Tailwind CSS (CDN)
- **API surface**: Four HTTP endpoints (`/start`, `/answer`, `/reset`, `/explain`) with defined JSON contracts
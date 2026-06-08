## 1. Project Structure & Server Skeleton

- [x] 1.1 Create directory structure: `kb/`, `engine/`, `server/`, `ui/`, `test/`
- [x] 1.2 Implement `server/app.pl` — SWI-Prolog HTTP server entry point that starts listener on port 8000, registers static file handler for `ui/`, and loads all modules
- [x] 1.3 Implement `server/api.pl` — route definitions for `/start`, `/answer`, `/reset`, `/explain` that delegate to handler predicates
- [x] 1.4 Implement `server/session.pl` — single-user session management: `record_observation/2`, `mark_asked/1`, `reset_consultation/0` with `observed/2` and `already_asked/1` dynamic predicates

## 2. Knowledge Base — Core & Ingredients

- [x] 2.1 Implement `kb/core.pl` — base types (`protein/1`, `starch/1`), meta-rules (`emulsifier/1`, `acidic/1`, `thickener/1`), and sauce type facts (`sauce_type/2`)
- [x] 2.2 Implement `kb/ingredients.pl` — composition data (`contains/2`), temperature thresholds (`denatures_at/2`), physical properties (`fat_content/2`, `key_emulsifier/2`, `key_ingredient/2`, `key_thickener/2`)

## 3. Knowledge Base — Emulsions Domain

- [x] 3.1 Implement `kb/emulsions.pl` — causal mechanism rules (`causes/2`, `denatures/2`, `loses_emulsification/2`)
- [x] 3.2 Implement `kb/emulsions.pl` — hypothesis space (`symptom/2` with four emulsion root-cause hypotheses)
- [x] 3.3 Implement `kb/emulsions.pl` — question implication table (`question_implication/3` for all emulsion questions with yes/no branches)
- [x] 3.4 Implement `kb/emulsions.pl` — step annotations (`step/4` explanation facts for each causal transition)
- [x] 3.5 Implement `kb/fixes.pl` — property-based fix derivation (`can_fix/2`, `needs_property/2`, `has_derived_property/2`, `compatible_with/2`, `can_substitute/2`, `shares_all_key_properties/2`, `key_properties/2`)

## 4. Inference Engine

- [x] 4.1 Implement `engine/question.pl` — entropy-based `best_question/1` selector using `question_implication/3`, `live_hypothesis/1`, `possible_answer/2`, `question_score/3`, and `entropy/3`
- [x] 4.2 Implement `engine/diagnose.pl` — hypothesis ruling (`ruled_out/1`, `consistent_with_observations/1`, `observed_answer/2` mapping), live hypothesis tracking, and completion detection
- [x] 4.3 Implement `engine/explain.pl` — walks diagnosis chain using `step/4`, assembles narrative JSON with causal steps and fix suggestions via `can_fix/2`
- [x] 4.4 Implement `engine/consult.pl` — consultation flow controller: `/start` handler (category → initial question), `/answer` handler (record observation → next question or diagnosis), `/reset` handler, `/explain` handler

## 5. Frontend SPA

- [x] 5.1 Implement `ui/index.html` — Alpine.js + Tailwind CDN, app shell with three views (landing, question wizard, diagnosis)
- [x] 5.2 Implement landing page view — category tiles (Emulsion, "I'm not sure") with click handlers that call `POST /start`
- [x] 5.3 Implement question wizard view — question card with text, always-visible hint box, Yes/No buttons, progress indicator; posts to `POST /answer` on click
- [x] 5.4 Implement diagnosis/discovery view — displays diagnosis name, vertical causal chain from `step/4` data, and fix suggestions with explanations
- [x] 5.5 Implement "Start Over" reset button — calls `POST /reset`, clears local state, returns to landing page

## 6. API Integration

- [x] 6.1 Wire `/start` endpoint to `consult.pl` — accepts `{"category": "emulsion"|"unsure"}`, resets session, returns first question JSON with `question_id`, `text`, `type`, `hint`
- [x] 6.2 Wire `/answer` endpoint to `consult.pl` — accepts `{"question_id": "q_xxx", "answer": "yes"|"no"}`, records observation, returns next question or `{"complete": true, "diagnosis": ..., "explanation": ..., "suggestions": ...}`
- [x] 6.3 Wire `/reset` endpoint to `session.pl` — retracts all dynamic predicates, returns `{"status": "reset"}`
- [x] 6.4 Wire `/explain` endpoint to `explain.pl` — returns `{"chains": [...], "fixes": [...]}` or 400 error if no diagnosis

## 7. Testing

- [x] 7.1 Write `test/test_derivation.pl` — verify that `emulsifier(mustard)`, `acidic(lemon_juice)`, and `can_fix(broken_emulsion, mustard)` derive correctly from base facts
- [x] 7.2 Write `test/test_question_select.pl` — verify `best_question/1` picks the highest-entropy question given a set of live hypotheses
- [x] 7.3 Write `test/test_api.pl` — verify `/start`, `/answer`, `/reset`, `/explain` endpoints return correct JSON structures
- [x] 7.4 Write `test/test_emulsions.pl` — end-to-end emulsion consultation scenarios: start → answer sequence → correct diagnosis
## Context

This is a greenfield Prolog project. The PLAN.md defines a four-layer knowledge base architecture (base facts → derived properties → causal mechanisms → fix rules) with an entropy-based question selector and a single-page frontend served by SWI-Prolog's HTTP server. P1 focuses exclusively on the emulsions domain — one of six problem families — to prove the full vertical slice works before adding breadth.

Current state: no code exists. Only `PLAN.md` and a `sad` file with bug-fix notes from an earlier exploration session.

## Goals / Non-Goals

**Goals:**
- Deliver a working end-to-end vertical slice: category selection → question flow → diagnosis → fix suggestions
- Prove property-based derivation works (system discovers that mustard is an emulsifier, not via lookup)
- Prove entropy-based question selection converges to a diagnosis efficiently
- All reasoning happens in Prolog; frontend is pure rendering and HTTP transport
- Emulsions domain only, with full symptom → hypothesis → question → explanation chain

**Non-Goals:**
- Other problem families (dairy, starch, reduction, cooling) — those are P2
- Multi-user session scoping — single-user global state for P1
- Undo functionality — `/reset` clears everything, no single-step undo
- Polished UI design — functional SPA is sufficient
- `/explain` endpoint returning multi-chain narrative — P1 returns the diagnosis chain from the consultation just completed

## Decisions

### D1: SWI-Prolog HTTP server serves both static files and JSON API
**Choice**: Single SWI-Prolog process serves `index.html` and the API endpoints.
**Alternatives**: Separate HTTP server (Node/Python) proxying to Prolog.
**Rationale**: Eliminates CORS, simplifies deployment, and keeps the entire backend in one process. SWI-Prolog's `library(http/http_server)` is production-capable.

### D2: Alpine.js + Tailwind via CDN — no build step
**Choice**: Single `index.html` file with `<script>` and `<style>` CDN links.
**Alternatives**: React/Vue with npm build pipeline.
**Rationale**: Zero build tooling. The frontend is stateless — it renders what Prolog sends and posts back user answers. Alpine.js is sufficient for reactive bindings on this simple state model.

### D3: All questions are yes/no, about observable symptoms
**Choice**: Every question has exactly two answers: yes or no. Questions ask about what the user can see/taste/feel/remember.
**Alternatives**: Likert scales, free-text, multi-choice.
**Rationale**: Binary answers guarantee every response eliminates at least one hypothesis (by construction of `question_implication/3`). No "I don't know" option means the system always makes progress. Observable symptoms avoid requiring diagnostic expertise.

### D4: Question selection via entropy scoring on `question_implication/3`
**Choice**: `best_question/1` computes information gain for each unasked question against live hypotheses and selects the highest-scoring one.
**Alternatives**: Fixed question ordering; decision tree.
**Rationale**: Entropy scoring adapts question order to accumulated observations. It's provably optimal for minimizing expected questions. The `question_implication/3` table is hand-authored per domain — small, transparent, debuggable.

### D5: Single-user session state via dynamic predicates
**Choice**: `observed/2` and `already_asked/1` as global dynamic predicates. `/reset` retracts all.
**Alternatives**: Thread-scoped session IDs; external state store.
**Rationale**: Simplest correct implementation for P1. Session IDs are a P1-deferred item per PLAN.md. Global retraction on `/reset` is safe for single-user.

### D6: Knowledge base split by concern, not by domain layer
**Choice**: Domain modules (`emulsions.pl`) co-locate rules, `symptom/2`, `question_implication/3`, and `step/4`. Cross-cutting modules (`core.pl`, `ingredients.pl`, `fixes.pl`) hold shared infrastructure.
**Alternatives**: Separate files for rules, symptoms, questions, explanations.
**Rationale**: Co-location keeps all emulsion knowledge together, making it easy to add new domains (P2) by duplicating the pattern. `question.pl`, `diagnose.pl`, and `explain.pl` are engine modules that operate across all domains.

### D7: Explanation via `step/4` annotation layer
**Choice**: Separate `step/4` facts provide human-readable text for each causal transition. Logic rules remain pure Prolog. `explain.pl` walks the diagnosis chain and assembles a narrative by looking up matching `step/4` entries.
**Alternatives**: Generate English from rules directly; embed strings in rule heads.
**Rationale**: Separation of concerns — editing English text never risks breaking logic, and vice versa. The `step/4` approach is the simplest pattern that supports the discovery view.

## Risks / Trade-offs

- **[Prolog performance for entropy calculation] → Mitigation**: The hypothesis space is tiny (4 emulsion hypotheses). Entropy computation over 4 hypotheses and ~4 questions is negligible even without optimization.
- **[Single-user state means concurrent users interfere] → Mitigation**: P1 scope explicitly accepts this. P2+ adds session IDs. Document the limitation.
- **[Yes/no questions may reach a dead end if hypotheses are poorly designed] → Mitigation**: `question_implication/3` is hand-constructed so every yes/no answer eliminates at least one hypothesis. Test coverage validates this invariant.
- **[CDN dependency for Alpine.js and Tailwind] → Mitigation**: Acceptable for P1. Offline use or production deployment can vendor the assets later.
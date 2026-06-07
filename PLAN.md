# Project 2: Rule-Based Expert System — Sauce & Emulsion Troubleshooting

## 1. Vision

A Prolog-based expert system that helps users diagnose and fix sauce and emulsion problems through **system-driven interrogation** and **knowledge discovery**. Unlike a lookup table, the system *derives* diagnoses and ingredient recommendations from first principles — composition, properties, and causal mechanisms — so that the user learns *why* a fix works, not just *what* to do.

---

## 2. Domain: Emulsions & Sauces

Six problem families, each with deep causal chains:

| # | Problem Family | Causal Depth | Example Chain |
|---|---|---|---|
| 1 | **Broken emulsions** (hollandaise, mayo, vinaigrette) | Deep | oily separation → broken emulsion → protein denaturation → heat exceeded threshold |
| 2 | **Curdled/split dairy sauces** | Medium | grainy texture → curdled dairy → acid + heat → casein coagulation |
| 3 | **Starch-thickened failures** (gravy, béchamel) | Medium | lumpy sauce → uneven starch gelatinization → flour added to hot liquid without roux |
| 4 | **Over-reduced sauces** | Shallow | bitter taste → over-reduction → prolonged simmer → solvent evaporated → flavors concentrated |
| 5 | **Under-reduced sauces** | Shallow | watery mouthfeel → under-reduction → insufficient simmer time |
| 6 | **Separation after cooling** | Medium | oil layer → fat solidification → no stabilizer → emulsifier deactivated at low temp |

---

## 3. Architecture

```
┌─────────────────────────────────────────────────┐
│              SPA (Alpine.js + Tailwind)          │
│  index.html — single file, served by Prolog      │
│  Landing page → Question wizard → Discovery view  │
└────────────────────┬────────────────────────────┘
                     │ JSON (fetch API)
                     ▼
┌─────────────────────────────────────────────────┐
│           SWI-Prolog HTTP Server                 │
│  library(http/http_server)                       │
│  library(http/http_session)                      │
│  library(http/http_json)                          │
│                                                   │
│  ┌───────────┐  ┌──────────┐  ┌──────────────┐  │
│  │ API routes│  │ Session   │  │ Question      │  │
│  │ /start    │  │ manager  │  │ selector      │  │
│  │ /answer   │  │          │  │ (entropy)     │  │
│  │ /reset    │  │          │  │               │  │
│  │ /explain  │  │          │  │               │  │
│  └───────────┘  └──────────┘  └──────────────┘  │
│                                                   │
│  ┌────────────────────────────────────────────┐   │
│  │            Knowledge Base                   │   │
│  │  core.pl + emulsions.pl + dairy.pl +        │   │
│  │  starch.pl + reduction.pl + cooling.pl +   │   │
│  │  ingredients.pl                             │   │
│  └────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────┘
```

### Key design: SPA ↔ Prolog API

- **SWI-Prolog serves everything** — static files (index.html) and JSON API endpoints
- **HTTP sessions** — available for multi-user isolation (deferred to post-delivery); P1 uses single-user global state
- **Frontend is stateless logic** — just renders what Prolog sends, collects answers, posts back
- **Prolog is the sole authority** — all reasoning, question selection, diagnosis, and explanation generation happens in Prolog

### API Design

```
POST /start
  Body: { "category": "emulsion" | "dairy" | "starch" | "reduction" | "cooling" | "unsure" }
  Response: { "question_id": "q1", "text": "Is there an oily layer on the surface?",
              "type": "yes_no",
              "hint": "Asking because: an oily layer suggests the emulsion has separated, which could mean the emulsifier failed or the fat ratio is off." }

POST /answer
  Body: { "question_id": "q1", "answer": "yes" | "no" }
  Response: { "question_id": "q2", "text": "Did the sauce split while you were heating it?",
              "type": "yes_no",
              "hint": "Asking because: if it separated during heating, the emulsifier's proteins may have denatured from heat." }
          OR { "complete": true, "diagnosis": [...], "explanation": [...],
               "suggestions": [...] }

POST /reset
  Response: { "status": "reset" }
  Prolog retracts all session-asserted facts. Frontend returns to landing page.

GET /explain
  Response: { "chains": [...], "full_discovery": "..." }
```

All question types are `yes_no`. Every answer eliminates at least one hypothesis, so the system always makes progress. The `"unsure"` category on `/start` starts the question flow across all problem families instead of narrowing to one.

---

## 4. Knowledge Base Design: Minimal Facts, Maximal Inference

The KB has four layers. Top layers are hand-written facts. Bottom layers are **rules that derive knowledge the KB author never explicitly encoded**.

### Layer 1: Base Facts (observations + composition)

```prolog
% What ingredients contain (chemistry-level)
contains(egg_yolk, lecithin).
contains(egg_yolk, albumin).
contains(mustard, mucilage).
contains(lemon_juice, citric_acid).
contains(butter, milk_fat).
contains(cream, casein).
contains(cream, milk_fat).

% Temperature thresholds
denatures_at(albumin, 65).        % °C
denatures_at(casein, 80).
denatures_at(lecithin, 70).

% Physical properties of ingredients
fat_content(butter, high).
fat_content(cream, medium).
fat_content(milk, low).

% Sauce categories and their structure
sauce_type(hollandaise, emulsion).
sauce_type(béchamel, starch_thickened).
sauce_type(gravy, starch_thickened).
sauce_type(cream_sauce, dairy).
sauce_type(vinaigrette, emulsion).
sauce_type(mayonnaise, emulsion).
```

### Layer 2: Derived Properties (Prolog discovers these)

```prolog
% The system DISCOVERS that mustard is an emulsifier
emulsifier(X) :- contains(X, lecithin).
emulsifier(X) :- contains(X, mucilage).

% The system DISCOVERS what will coagulate
coagulator(X) :- contains(X, P), protein(P), P \= X.

% The system DISCOVERS what is acidic
acidic(X) :- contains(X, citric_acid).
acidic(X) :- contains(X, acetic_acid).
acidic(X) :- contains(X, lactic_acid).

% The system DISCOVERS what is a protein
protein(lecithin).
protein(albumin).
protein(casein).

% The system DISCOVERS what is a starch
starch(X) :- contains(X, amylose).
starch(X) :- contains(X, amylopectin).

% Thickening agents - derived from composition
thickener(X) :- starch(X).
thickener(X) :- contains(X, gelatin).
thickener(X) :- emulsifier(X), fat_content(X, high).
```

### Layer 3: Causal Mechanisms (the physics/chemistry)

```prolog
% WHY things go wrong — these are the discovery chains

% Protein denaturation from heat
denatures(Ingredient, Temp) :-
    contains(Ingredient, P),
    protein(P),
    denatures_at(P, Threshold),
    Temp > Threshold.

% Utility: temperature exceeds a threshold
temp_exceeds(Temp, Threshold) :- Temp > Threshold.

% Emulsifier loss from denaturation
loses_emulsification(Ingredient, Temp) :-
    emulsifier(Ingredient),
    denatures(Ingredient, Temp).

% Emulsion breaks when emulsifier fails
causes(loses_emulsification(Ingredient, Temp), broken_emulsion) :-
    sauce_type(Sauce, emulsion),
    key_emulsifier(Sauce, Ingredient).

% Primary stabilizer per sauce (what's supposed to hold it together)
% These are lookup facts — can_fix/2 handles "what else could work" via property derivation
key_emulsifier(hollandaise, egg_yolk).
key_emulsifier(mayonnaise, egg_yolk).
key_emulsifier(vinaigrette, mustard).

key_ingredient(cream_sauce, cream).
key_thickener(gravy, flour).
key_thickener(béchamel, flour).

% Starch gelatinization requires proper temp + liquid
gelatinizes(Ingredient, Temp) :-
    starch(Ingredient),
    Temp > 60, Temp < 90.  % gelatinization window

% Lumps form when starch hits hot liquid without fat coating
causes(dry_starch_in_hot_liquid, lumps).
causes(lumps, grainy_texture).

% Dairy curdling — acid + heat on casein
causes(acid_plus_heat_on_casein, casein_coagulation) :-
    observed(acid_ingredient, Ingredient),
    acidic(Ingredient),
    sauce_type(Sauce, dairy),
    key_ingredient(Sauce, Dairy),
    contains(Dairy, casein),
    observed(temperature, Temp),
    temp_exceeds(Temp, 80).
causes(casein_coagulation, curdled_dairy).
```

### Layer 4: Fix Rules (property-based ingredient discovery)

```prolog
% The system DISCOVERS what ingredients can fix a problem
% NOT by looking up a table, but by reasoning about properties

can_fix(Problem, Ingredient) :-
    needs_property(Problem, Property),
    has_derived_property(Ingredient, Property),
    compatible_with(Ingredient, Problem).

% What properties does a broken emulsion need?
needs_property(broken_emulsion, emulsifier).

% Does an ingredient have a derived property?
has_derived_property(X, emulsifier) :- emulsifier(X).
has_derived_property(X, starch) :- starch(X).
has_derived_property(X, acid) :- acidic(X).

% Compatibility constraints
compatible_with(mustard, broken_emulsion).
compatible_with(egg_yolk, broken_emulsion).
compatible_with(lemon_juice, broken_emulsion) :-
    \+ already_acidic_context.

% Transitive substitution
can_substitute(X, Y) :-
    shares_all_key_properties(X, Y),
    \+ incompatible(X, Y).
can_substitute(X, Z) :-
    can_substitute(X, Y),
    can_substitute(Y, Z),
    \+ incompatible(X, Z).

shares_all_key_properties(X, Y) :-
    key_properties(Y, Props),
    forall(member(P, Props), has_derived_property(X, P)).

key_properties(cornstarch, [starch]).
key_properties(arrowroot, [starch]).
key_properties(flour, [starch]).
```

**Design note — What IS derived vs. what IS lookup**: The system discovers *which ingredients can fix a problem* via property-based reasoning (`can_fix` traces through `needs_property` → `has_derived_property` → `emulsifier`). But *which properties a problem needs* is hand-coded (`needs_property(broken_emulsion, emulsifier)`). The system discovers *how* to fix, not *what's needed* — the needed-property mapping is domain knowledge authored by the KB designer.

### Layer 4b: Hypothesis Space (what the system is trying to diagnose)

Each problem family has 2–4 root-cause hypotheses providing enough granularity for question selection to discriminate within a family:

```prolog
% Emulsion hypotheses (which root cause broke it?)
symptom(oily_surface, protein_denaturation).         % heat destroyed the emulsifier
symptom(oily_surface, insufficient_emulsifier).      % not enough binding agent
symptom(oily_surface, wrong_addition_order).          % oil added too fast
symptom(oily_surface, fat_ratio_imbalance).           % too much oil vs water

% Dairy hypotheses
symptom(grainy_texture, casein_coagulation_heat).     % heat caused casein to coagulate
symptom(grainy_texture, casein_coagulation_acid).     % acid caused casein to coagulate
symptom(watery_separation, inadequate_reduction).     % not reduced enough

% Starch hypotheses
symptom(lumpy_sauce, dry_starch_in_hot_liquid).       % no fat coating on starch
symptom(lumpy_sauce, insufficient_stirring).          % mechanical failure
symptom(thin_sauce, undercooked_starch).              % not enough gelatinization

% Reduction hypotheses
symptom(bitter_taste, over_reduction).                % too much evaporation
symptom(watery_mouthfeel, under_reduction).            % too little evaporation

% Cooling hypotheses
symptom(oil_layer_cold, fat_solidification).          % no stabilizer at low temp
symptom(oil_layer_cold, emulsifier_deactivated).      % emulsifier fails when cold
```

### Layer 4c: Question Selection (entropy-based info gain)

**Design principle**: All questions ask about observable symptoms that any cook can answer using their senses (sight, taste, texture, smell, procedural memory). Never ask diagnostic-level questions or questions requiring measurement. All questions are yes/no — no "I don't know" option. Every answer eliminates at least one hypothesis, so the system always makes progress.

```prolog
% Question implication table: "if user answers X to Q, these hypotheses survive"
% Hand-written per problem family. Transparent, debuggable, self-documenting.

% --- Emulsion questions (ask about observables) ---
question_implication(q_surface_oily, yes, [protein_denaturation, fat_ratio_imbalance]).
question_implication(q_surface_oily, no, [insufficient_emulsifier, wrong_addition_order]).

question_implication(q_emulsion_split_while_heating, yes, [protein_denaturation]).
question_implication(q_emulsion_split_while_heating, no, [insufficient_emulsifier, wrong_addition_order, fat_ratio_imbalance]).

question_implication(q_added_oil_slowly, yes, [insufficient_emulsifier, fat_ratio_imbalance]).
question_implication(q_added_oil_slowly, no, [protein_denaturation, wrong_addition_order]).

question_implication(q_more_oil_than_liquid, yes, [fat_ratio_imbalance]).
question_implication(q_more_oil_than_liquid, no, [protein_denaturation, insufficient_emulsifier, wrong_addition_order]).

% --- Dairy questions ---
question_implication(q_tastes_grainy, yes, [casein_coagulation_heat, casein_coagulation_acid]).
question_implication(q_tastes_grainy, no, [inadequate_reduction]).

question_implication(q_added_acid, yes, [casein_coagulation_acid]).
question_implication(q_added_acid, no, [casein_coagulation_heat, inadequate_reduction]).

% --- Starch questions ---
question_implication(q_sauce_is_lumpy, yes, [dry_starch_in_hot_liquid, insufficient_stirring]).
question_implication(q_sauce_is_lumpy, no, [undercooked_starch]).

question_implication(q_made_roUX_first, yes, [insufficient_stirring]).
question_implication(q_made_roux_first, no, [dry_starch_in_hot_liquid]).

% --- Reduction questions ---
question_implication(q_tastes_bitter, yes, [over_reduction]).
question_implication(q_tastes_bitter, no, [under_reduction]).

question_implication(q_feels_watery, yes, [under_reduction]).
question_implication(q_feels_watery, no, [over_reduction]).

% --- Cooling questions ---
question_implication(q_oil_layer_when_cold, yes, [fat_solidification, emulsifier_deactivated]).
question_implication(q_oil_layer_when_cold, no, []).  % should not reach here

question_implication(q_was_stable_when_warm, yes, [emulsifier_deactivated]).
question_implication(q_was_stable_when_warm, no, [fat_solidification]).

% Which hypotheses are still possible given observations so far?
live_hypothesis(H) :-
    possible_hypothesis(H),
    \+ ruled_out(H).

possible_hypothesis(H) :-
    symptom(_, H).

% ruled_out/1 is defined per problem family, checking observed facts
% against question_implication to see which hypotheses are contradicted

% Pick the question that maximizes information gain (entropy)
best_question(Question) :-
    findall(H, live_hypothesis(H), LiveHypotheses),
    length(LiveHypotheses, Total),
    Total > 1,
    candidate_question(Question, LiveHypotheses),
    question_score(Question, LiveHypotheses, Total, Score),
    \+ (candidate_question(OtherQ, LiveHypotheses),
        OtherQ \= Question,
        \+ already_asked(OtherQ),
        question_score(OtherQ, LiveHypotheses, Total, OtherScore),
        OtherScore > Score)).

% A candidate question hasn't been asked yet and can discriminate among live hypotheses
candidate_question(Q, LiveHypotheses) :-
    question_implication(Q, _, ImpliedHypotheses),
    \+ already_asked(Q),
    intersection(LiveHypotheses, ImpliedHypotheses, SurvivorSet),
    SurvivorSet \= [].

% Entropy-based scoring: higher score = more even split = more information gained
question_score(Q, LiveHypotheses, Total, Score) :-
    findall(Count,
        (   possible_answer(Q, Answer),
            question_implication(Q, Answer, Implied),
            intersection(LiveHypotheses, Implied, Survivors),
            length(Survivors, Count)
        ),
        BranchCounts),
    entropy(BranchCounts, Total, Score).

possible_answer(Q, yes).
possible_answer(Q, no) :-
    question_implication(Q, no, _).

% Entropy calculation: measures how evenly the question splits hypotheses
entropy(BranchCounts, Total, Score) :-
    findall(Pi * log(Pi),
        (   member(Count, BranchCounts),
            Count > 0,
            Pi is Count / Total
        ),
        Terms),
    sum_list(Terms, Sum),
    Score is -Sum.
```

### Layer 4d: Explanation (parallel annotation layer)

Logic rules and human-readable explanations are **separated**. Each causal transition gets a `step/4` fact for the discovery view, while the logic rules remain pure Prolog:

```prolog
% step(+FromState, +ToState, +Summary, +Detail)
step(oily_surface, broken_emulsion,
    'The emulsion has separated',
    'An oily layer on the surface means fat and water are no longer bound together by an emulsifier.').

step(broken_emulsion, loses_emulsification,
    'The emulsifier stopped working',
    'Since this is an emulsion, something must have disabled the binding agent.').

step(loses_emulsification, protein_denaturation,
    'Proteins were damaged by heat',
    'Egg yolk contains lecithin and albumin — proteins that denature above their threshold temperature and can no longer stabilize the emulsion.').

step(wrong_addition_order, broken_emulsion,
    'Oil was added too quickly',
    'When oil is poured in all at once, the emulsifier cannot coat the droplets fast enough, and the emulsion separates.').

step(fat_ratio_imbalance, broken_emulsion,
    'Too much oil for the amount of emulsifier',
    'Each emulsifier molecule can only coat so much oil. Exceed the ratio and the emulsion breaks.').

step(grainy_texture, casein_coagulation,
    'Dairy proteins have curdled',
    'Casein proteins in dairy coagulate when exposed to acid or heat, forming grainy curds.').

step(casein_coagulation, casein_coagulation_heat,
    'Heat caused the curdling',
    'Heating dairy sauces above ~80°C causes casein proteins to unfold and clump together.').

step(casein_coagulation, casein_coagulation_acid,
    'Acid caused the curdling',
    'Adding acid (lemon juice, vinegar, wine) lowers the pH, causing casein to coagulate even without heat.').
```

`explain.pl` walks the proven diagnosis chain, looks up each `step/4`, and assembles the narrative for the frontend Discovery View. The **question hint system** uses the same table — each question's hint explains which hypothesis branch the question discriminates between.

### Session State & Runtime Predicates (core.pl)

These dynamic predicates track the consultation state. P1 is single-user — no session IDs needed.

```prolog
% Dynamic predicates — asserted during consultation, retracted on /reset
:- dynamic observed/2.        % observed(Attribute, Value)  — user's answers
:- dynamic already_asked/1.   % already_asked(QuestionID)    — track asked questions

% Observation recording: when a user answers a question, assert the fact
record_observation(Attribute, Value) :-
    assertz(observed(Attribute, Value)).

% Reset: retract all session state
reset_consultation :-
    retractall(observed(_, _)),
    retractall(already_asked(_)).

% Mark question as asked
mark_asked(QuestionID) :-
    assertz(already_asked(QuestionID)).

% A hypothesis is ruled out if no question_implication branch
% that includes it matches the accumulated observations
ruled_out(Hypothesis) :-
    possible_hypothesis(Hypothesis),
    \+ consistent_with_observations(Hypothesis).

consistent_with_observations(Hypothesis) :-
    question_implication(Q, Answer, ImpliedHypotheses),
    member(Hypothesis, ImpliedHypotheses),
    observed_answer(Q, Answer).

% observed_answer maps questions to which answer the user gave
observed_answer(q_surface_oily, yes) :- observed(surface, oily).
observed_answer(q_surface_oily, no)  :- observed(surface, not_oily).
% ... similar mappings per question, defined in each domain module
```

---

## 5. Frontend Design

### Landing Page
- User selects sauce category from tiles: Emulsion, Dairy, Starch-thickened, Reduced, Cooled
- Each tile has a brief description and icon
- "I'm not sure" option → Prolog asks broader symptom questions

### Question Flow (Alpine.js wizard)
- One question at a time, rendered as a card
- Question type: `yes_no` only — every answer eliminates at least one hypothesis
- All questions ask about **observable symptoms** (sight, taste, texture, smell, procedural memory), never diagnostic-level information or measurements
- No "I don't know" option — the system always makes progress
- Progress indicator showing estimated step count
- **Hint box always visible** below each question — shows Prolog's reasoning for why this question is being asked (not a toggle, always shown). Example: *"Asking because: if the sauce split while heating, the emulsifier's proteins may have denatured, breaking the emulsion."*
- **Reset button** prominently available on every screen. Clicking it:
  1. Calls `POST /reset` API endpoint
  2. Prolog retracts all session-asserted facts
  3. Frontend clears session state and returns to the landing page
  4. User can start a fresh consultation without stale facts

### Discovery View (the payoff)
After diagnosis, the frontend renders the full discovery chain:

```
┌─────────────────────────────────────────────────┐
│  DIAGNOSIS: Broken Emulsion                     │
│                                                   │
│  How we got here:                                │
│                                                   │
│  You reported: oily layer on surface              │
│       ↓                                           │
│  Emulsion has separated into phases               │
│       ↓                                           │
│  The emulsifier (lecithin in egg yolk)            │
│  has lost effectiveness                           │
│       ↓                                           │
│  Lecithin is a protein → denatures above 70°C     │
│       ↓                                           │
│  You heated the sauce above 70°C                  │
│                                                   │
│  ─── FIXES ───                                    │
│                                                   │
│  1. Mustard ✦ EMULSIFIER                         │
│     Why: Contains mucilage, a natural emulsifier │
│     that can rebind oil and water phases.         │
│     How: Whisk 1 tsp Dijon mustard into the       │
│     broken sauce over low heat.                    │
│                                                   │
│  2. Egg yolk ✦ EMULSIFIER                        │
│     Why: Contains lecithin — the same emulsifier  │
│     that was destroyed. Start fresh yolk and      │
│     slowly whisk broken sauce into it.            │
│                                                   │
│  ─── SUBSTITUTIONS ───                            │
│                                                   │
│  No mustard? → Egg yolk works similarly.           │
│  Both contain emulsifying agents.                  │
│                                                   │
│  ─── WHAT TO AVOID ───                            │
│  • Don't add more oil (worsens phase separation)  │
│  • Don't heat above 65°C during re-emulsification │
│                                                   │
└─────────────────────────────────────────────────┘
```

---

## 6. File Structure

```
project2/
├── PLAN.md                    # This plan
├── README.md                  # Setup + usage docs
├── kb/                         # Knowledge base modules
│   ├── core.pl                 # Base types, meta-rules
│   ├── ingredients.pl          # Composition data (contains/2, properties)
│   ├── emulsions.pl            # Emulsion rules + symptoms + questions + explanations
│   ├── dairy.pl                # Dairy sauce rules + symptoms + questions + explanations
│   ├── starch.pl               # Starch-thickened rules + symptoms + questions + explanations
│   ├── reduction.pl            # Over/under-reduction rules + questions + explanations
│   ├── cooling.pl              # Separation-after-cooling rules + questions + explanations
│   └── fixes.pl                # Property-based fix derivation
├── engine/                     # Inference engine
│   ├── consult.pl              # Consultation flow controller
│   ├── diagnose.pl             # Hypothesis generation + disambiguation
│   ├── explain.pl              # Walks diagnosis chain, assembles narrative from step/4
│   └── question.pl             # Entropy-based question selection from question_implication/3
├── server/                     # HTTP server + API
│   ├── app.pl                  # Server entry point, route definitions
│   ├── api.pl                  # /start, /answer, /reset, /explain handlers
│   └── session.pl              # Single-user session + observed/2 fact management
├── ui/                         # Frontend
│   └── index.html              # Single SPA file (Alpine.js + Tailwind CDN)
├── test/                       # Automated tests (SWI-Prolog plunit)
│   ├── test_emulsions.pl       # Emulsion scenario tests
│   ├── test_dairy.pl           # Dairy scenario tests
│   ├── test_starch.pl          # Starch scenario tests
│   ├── test_derivation.pl      # Property derivation tests
│   ├── test_substitution.pl    # Transitive substitution tests
│   ├── test_question_select.pl # Info-gain question selection tests
│   └── test_api.pl             # API endpoint tests
└── eval/                        # Evaluation scenarios
    └── scenarios.pl            # End-to-end consultation scenarios
```

Note: each domain KB module (`emulsions.pl`, `dairy.pl`, etc.) now contains its rules, `symptom/2` hypotheses, `question_implication/3` table, and `step/4` explanations together. This keeps the domain knowledge co-located rather than scattered across multiple files.

---

## 7. Testing Strategy

### Unit tests (SWI-Prolog plunit framework)
- **Derivation tests**: Assert that `emulsifier(mustard)` derives to true from `contains(mustard, mucilage)` + `emulsifier(X) :- contains(X, mucilage)`
- **Causal chain tests**: Assert that `causes(heat_above_70, broken_emulsion)` chains correctly through intermediate steps
- **Substitution tests**: Assert that `can_substitute(arrowroot, cornstarch)` derives transitively
- **Question selection tests**: Assert that `best_question/1` picks the question with highest entropy given a set of live hypotheses
- **Explanation tests**: Assert that `step/4` produces correct narrative for a given diagnosis chain

### Integration tests
- **Full consultation scenarios**: Define initial symptoms, expected question sequence, and expected diagnosis + fixes
- **API tests**: Hit `/start`, `/ask`, `/answer` endpoints programmatically, validate JSON responses

### Evaluation criteria (from project/)
- **Correctness**: System derives the right diagnosis for given symptoms
- **Discovery quality**: Causal chain is complete and accurate
- **Question efficiency**: System reaches diagnosis in minimal questions
- **Ingredient suggestion completeness**: All valid ingredients are suggested, no invalid ones

---

## 8. Phased Delivery

### P1: Skeleton + Core (first deliverable)
- [ ] SWI-Prolog HTTP server with `/start`, `/answer`, `/reset` endpoints
- [ ] `core.pl` with base types and meta-rules (derivation, property inheritance)
- [ ] `ingredients.pl` with composition data (`contains/2`, `protein/1`, `denatures_at/2`, etc.)
- [ ] `emulsions.pl` with rules, `symptom/2` hypotheses, `question_implication/3`, `step/4` explanations
- [ ] `question.pl` with entropy-based `best_question/1` using `question_implication/3` table
- [ ] Session management: single-user, `observed/2` dynamic facts, `retractall` on `/reset`
- [ ] Minimal SPA: landing page → yes/no question wizard → diagnosis display
- [ ] Basic test suite (derivation, question selection)

### P2: Full Domain Coverage
- [ ] `dairy.pl`, `starch.pl`, `reduction.pl`, `cooling.pl` — each with rules, symptoms, questions, explanations
- [ ] `fixes.pl` with property-based ingredient suggestions
- [ ] Landing page with all 6 categories + "I'm not sure" option

### P3: Discovery Display
- [ ] `explain.pl` — walks diagnosis chain, assembles narrative from `step/4`
- [ ] Frontend discovery view (chain visualization + ingredient suggestions + substitutions)
- [ ] "Why are you asking this?" hint on each question (derived from `step/4` table)

### P4: Polish + Evaluation
- [ ] End-to-end scenario tests (all 6 problem families)
- [ ] Evaluation report with correctness metrics
- [ ] Academic write-up (report.md)

### Future (post-delivery)
- [ ] Multi-user session scoping (thread session IDs through all dynamic predicates)
- [ ] Single-step undo (retract last `observed/2`, re-derive from remaining observations)
- [ ] Only-assert user observations; derive everything else on-the-fly

---

## 9. Design Decisions

| Decision | Choice | Rationale |
|---|---|---|
| `key_emulsifier/2` | Simple lookup facts | Only answers "what was supposed to hold this together?" — `can_fix/2` already handles "what else works?" via property derivation |
| `symptom/2` | 2–4 hypotheses per family | Enough granularity for meaningful question selection without KB explosion |
| `question_implication/3` | Hand-written table | Transparent, debuggable, self-documenting for a small domain |
| `best_question/1` | Entropy-based scoring | Correct for multi-option questions, natural fit for yes/no binary splits |
| Question types | `yes_no` only | Every answer eliminates hypotheses; no "I don't know" loop risk |
| Question content | Observable symptoms only | Users answer what they can see/taste/feel/remember |
| `explain.pl` | Dual-form: logic rules + `step/4` annotation | Debug logic without narrative clutter; edit English without touching rules |
| Only-assert observations | Dynamic `observed/2` only | Makes undo trivial (retract + recalculate); derived facts never asserted |
| Session scoping | Single-user for P1 | Add session IDs later; `observed/2` without session prefix for now |
| Undo | `/reset` only for P1 | Single-step undo added after core system works |
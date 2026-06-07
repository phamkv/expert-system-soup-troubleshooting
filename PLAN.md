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
│  │ /ask      │  │          │  │ (info gain)   │  │
│  │ /answer   │  │          │  │               │  │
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
- **HTTP sessions** isolate concurrent users — each consultation accumulates its own facts
- **Frontend is stateless logic** — just renders what Prolog sends, collects answers, posts back
- **Prolog is the sole authority** — all reasoning, question selection, diagnosis, and explanation generation happens in Prolog

### API Design

```
POST /start
  Body: { "category": "emulsion" | "dairy" | "starch" | ... }
  Response: { "question_id": "q1", "text": "What do you see on the surface?", 
              "type": "single_choice", "options": [...],
              "hint": "Asking because: surface symptoms narrow down whether the emulsion has separated." }

POST /answer
  Body: { "question_id": "q1", "answer": "oily_layer" }
  Response: { "question_id": "q2", "text": "Is the sauce currently hot?",
              "type": "yes_no",
              "hint": "Asking because: if heated above 70°C, proteins may have denatured, breaking the emulsion." }
          OR { "complete": true, "diagnosis": [...], "explanation": [...],
               "suggestions": [...] }

POST /reset
  Response: { "status": "reset" }
  Prolog retracts all session-asserted facts. Frontend returns to landing page.

GET /explain
  Response: { "chains": [...], "full_discovery": "..." }
```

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
protein lecithin).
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

% Emulsifier loss from denaturation
loses_emulsification(Ingredient, Temp) :-
    emulsifier(Ingredient),
    denatures(Temp, Ingredient).

% Emulsion breaks when emulsifier fails
causes(loses_emulsification(Ingredient, Temp), broken_emulsion) :-
    sauce_type(Sauce, emulsion),
    key_emulsifier(Sauce, Ingredient).

% Starch gelatinization requires proper temp + liquid
gelatinizes(Ingredient, Temp) :-
    starch(Ingredient),
    Temp > 60, Temp < 90.  % gelatinization window

% Lumps form when starch hits hot liquid without fat coating
causes(dry_starch_in_hot_liquid, lumps).
causes(lumps, grainy_texture).

% Dairy curdling — acid + heat on casein
causes(acid_plus_heat_on_casein, casein_coagulation) :-
    acidic(Ingredient),
    contains(Dairy, casein),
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
compatible_with(mustard, broken_emulsion).    % won't clash
compatible_with(egg_yolk, broken_emulsion).    % classic fix
\+ compatible_with(lemon_juice, broken_emulsion) :-  % too much acid
    already_acidic_context.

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

### Layer 4b: Question Selection (backward-chaining for info gain)

```prolog
% Which question eliminates the most hypotheses?
best_question(Question, Hypotheses) :-
    findall(H, possible_hypothesis(H), Hypotheses),
    member(Question, all_questions),
    partition_size(Question, yes, YesCount),
    partition_size(Question, no, NoCount),
    max_min(YesCount, NoCount, Question, _).

possible_hypothesis(H) :-
    symptom(H, _).
```

---

## 5. Frontend Design

### Landing Page
- User selects sauce category from tiles: Emulsion, Dairy, Starch-thickened, Reduced, Cooled
- Each tile has a brief description and icon
- "I'm not sure" option → Prolog asks broader symptom questions

### Question Flow (Alpine.js wizard)
- One question at a time, rendered as a card
- Question types: `single_choice`, `yes_no`, `temperature_slider`, `multi_select`
- Progress indicator showing estimated step count
- **Hint box always visible** below each question — shows Prolog's reasoning for why this question is being asked (not a toggle, always shown). Example: *"Asking because: if the sauce was heated above 70°C, that would explain protein denaturation, which could have broken the emulsion."*
- **Reset button** prominently available on every screen. Clicking it:
  1. Calls `POST /reset` API endpoint
  2. Prolog retracts all session-asserted facts via `retractall/1`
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
├── requirements.txt            # SWI-Prolog version, no Python needed
├── kb/                         # Knowledge base modules
│   ├── core.pl                 # Base types, meta-rules, question selection
│   ├── ingredients.pl          # Composition data (contains/2, properties)
│   ├── emulsions.pl            # Emulsion-specific rules + symptoms
│   ├── dairy.pl                 # Dairy sauce rules + symptoms
│   ├── starch.pl                # Starch-thickened rules + symptoms
│   ├── reduction.pl            # Over/under-reduction rules
│   ├── cooling.pl               # Separation-after-cooling rules
│   └── fixes.pl                 # Property-based fix derivation
├── engine/                     # Inference engine
│   ├── consult.pl              # Consultation flow controller
│   ├── diagnose.pl             # Hypothesis generation + disambiguation
│   ├── explain.pl              # Trace generation for discovery display
│   └── question.pl             # Question selection (info-gain scoring)
├── server/                     # HTTP server + API
│   ├── app.pl                  # Server entry point, route definitions
│   ├── api.pl                  # /start, /ask, /answer, /explain handlers
│   └── session.pl              # Per-user session + fact management
├── ui/                         # Frontend
│   ├── index.html              # Single SPA file (Alpine.js + Tailwind CDN)
│   └── app.js                  # Alpine.js app logic (if extracted)
├── test/                       # Automated tests
│   ├── test_emulsions.pl       # Emulsion scenario tests
│   ├── test_dairy.pl           # Dairy scenario tests
│   ├── test_starch.pl          # Starch scenario tests
│   ├── test_derivation.pl      # Property derivation tests
│   ├── test_substitution.pl    # Transitive substitution tests
│   └── test_api.pl             # API endpoint tests
└── eval/                        # Evaluation scenarios
    └── scenarios.pl            # End-to-end consultation scenarios
```

---

## 7. Testing Strategy

### Unit tests (Prolog unit test framework)
- **Derivation tests**: Assert that `emulsifier(mustard)` derives to true from `contains(mustard, mucilage)` + `emulsifier(X) :- contains(X, mucilage)`
- **Causal chain tests**: Assert that `causes(heat_above_70, broken_emulsion)` chains correctly through intermediate steps
- **Substitution tests**: Assert that `can_substitute(arrowroot, cornstarch)` derives transitively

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
- [ ] SWI-Prolog HTTP server with `/start`, `/ask`, `/answer` endpoints
- [ ] `core.pl` with base meta-rules (derivation, property inheritance)
- [ ] `ingredients.pl` with composition data
- [ ] `emulsions.pl` with full emulsion rules (1 problem family, deep)
- [ ] Minimal SPA: landing page → question wizard → diagnosis display
- [ ] Basic test suite

### P2: Full Domain Coverage
- [ ] `dairy.pl`, `starch.pl`, `reduction.pl`, `cooling.pl`
- [ ] `fixes.pl` with property-based ingredient suggestions
- [ ] Landing page with all 6 categories

### P3: Discovery Display
- [ ] `explain.pl` — full causal chain trace generation
- [ ] Frontend discovery view (chain visualization + ingredient suggestions)
- [ ] Substitution display with property explanations

### P4: Question Optimization
- [ ] `question.pl` — info-gain scoring for question selection
- [ ] "Why are you asking this?" explanation on each question
- [ ] Disambiguation between competing hypotheses

### P5: Polish + Evaluation
- [ ] End-to-end scenario tests (all 6 problem families)
- [ ] Evaluation report with correctness metrics
- [ ] Academic write-up (report.md)
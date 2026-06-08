## ADDED Requirements

### Requirement: Landing page with category selection
The SPA SHALL display a landing page with categorized tiles for selecting a sauce problem family. P2 SHALL include all six category tiles: Emulsion, Dairy, Starch-thickened, Reduced, and Cooled, plus an "I'm not sure" option. Each tile SHALL show the category name, a brief description, and an icon or emoji.

#### Scenario: User selects emulsion category
- **WHEN** the user clicks the "Emulsion" tile
- **THEN** the frontend sends `POST /start` with `{"category": "emulsion"}` and transitions to the question wizard

#### Scenario: User selects unsure
- **WHEN** the user clicks the "I'm not sure" option
- **THEN** the frontend sends `POST /start` with `{"category": "unsure"}` and transitions to the question wizard

#### Scenario: User selects dairy category
- **WHEN** the user clicks the "Dairy" tile
- **THEN** the frontend sends `POST /start` with `{"category": "dairy"}` and transitions to the question wizard

#### Scenario: User selects starch-thickened category
- **WHEN** the user clicks the "Starch-thickened" tile
- **THEN** the frontend sends `POST /start` with `{"category": "starch"}` and transitions to the question wizard

#### Scenario: User selects reduced category
- **WHEN** the user clicks the "Reduced" tile
- **THEN** the frontend sends `POST /start` with `{"category": "reduction"}` and transitions to the question wizard

#### Scenario: User selects cooled category
- **WHEN** the user clicks the "Cooled" tile
- **THEN** the frontend sends `POST /start` with `{"category": "cooling"}` and transitions to the question wizard

### Requirement: Question wizard with yes/no answers
The SPA SHALL display one question at a time as a card with question text, a hint box (always visible), and Yes/No buttons. Each answer SHALL be sent to `POST /answer`.

#### Scenario: User answers yes to a question
- **WHEN** the question card is displayed and the user clicks "Yes"
- **THEN** the frontend sends `POST /answer` with `{"question_id": "q_xxx", "answer": "yes"}` and displays the next question or diagnosis

#### Scenario: User answers no to a question
- **WHEN** the question card is displayed and the user clicks "No"
- **THEN** the frontend sends `POST /answer` with `{"question_id": "q_xxx", "answer": "no"}` and displays the next question or diagnosis

### Requirement: Hint box always visible
Each question card SHALL display a hint box below the question text explaining why the question is being asked. The hint SHALL come from the API response's `hint` field and SHALL always be visible (not hidden behind a toggle).

#### Scenario: Hint is displayed with each question
- **WHEN** a question card is rendered
- **THEN** the hint text from the API response is displayed below the question text without requiring user interaction to reveal it

### Requirement: Diagnosis and discovery display
When the API returns `complete: true`, the SPA SHALL display the diagnosis name, the causal chain (filtered to only the steps on the diagnosed path, 3-5 steps instead of 25), and suggested fixes that are specific to the diagnosed root cause. For diagnosis results that include `procedural_fix` entries, the SPA SHALL display a "What to do" section. Fix suggestions SHALL differ between different root causes in the same category.

#### Scenario: Diagnosis displayed with filtered causal chain
- **WHEN** the API returns a completed emulsion diagnosis
- **THEN** the frontend displays 3-5 causal steps (not 25) showing only the path from symptom to root cause

#### Scenario: Fix suggestions differ by root cause within emulsion category
- **WHEN** the diagnosis is `protein_denaturation` versus `wrong_addition_order` (both emulsion)
- **THEN** the fix suggestions are different (protein_denaturation shows heat-stable emulsifiers only; wrong_addition_order shows all emulsifiers)

#### Scenario: Diagnosis with ingredient fixes displayed
- **WHEN** the API returns a completed diagnosis with `can_fix` suggestions
- **THEN** the frontend displays the diagnosis name, filtered causal chain, and a list of ingredient suggestions with diagnosis-specific reasons

#### Scenario: Diagnosis with procedural fixes displayed
- **WHEN** the API returns a completed diagnosis with `procedural_fix` suggestions
- **THEN** the frontend displays the diagnosis name, filtered causal chain, and a "What to do" section with actionable advice

### Requirement: Reset button
The SPA SHALL provide a prominently visible "Start Over" button on every screen. Clicking it SHALL call `POST /reset` and return to the landing page.

#### Scenario: Reset from question wizard
- **WHEN** the user clicks "Start Over" during the question wizard
- **THEN** the frontend calls `POST /reset`, clears local state, and returns to the landing page

#### Scenario: Reset from diagnosis view
- **WHEN** the user clicks "Start Over" from the diagnosis display
- **THEN** the frontend calls `POST /reset`, clears local state, and returns to the landing page

### Requirement: Single HTML file implementation
The SPA SHALL be implemented as a single `index.html` file using Alpine.js and Tailwind CSS loaded via CDN. No build step SHALL be required.

#### Scenario: Serving the SPA
- **WHEN** the Prolog server serves `ui/index.html`
- **THEN** the file loads Alpine.js and Tailwind from CDN and renders the application without any build step
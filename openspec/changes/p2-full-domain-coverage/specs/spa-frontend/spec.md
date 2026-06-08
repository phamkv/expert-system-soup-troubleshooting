## MODIFIED Requirements

### Requirement: Landing page with category selection
The SPA SHALL display a landing page with categorized tiles for selecting a sauce problem family. P2 SHALL include all six category tiles: Emulsion, Dairy, Starch-thickened, Reduced, and Cooled, plus an "I'm not sure" option. Each tile SHALL show the category name, a brief description, and an icon or emoji.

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

#### Scenario: User selects unsure
- **WHEN** the user clicks the "I'm not sure" option
- **THEN** the frontend sends `POST /start` with `{"category": "unsure"}` and transitions to the question wizard

### Requirement: Diagnosis and discovery display
When the API returns `complete: true`, the SPA SHALL display the diagnosis name, the causal chain (step-by-step narrative), and suggested fixes. For diagnosis results that include `procedural_fix` entries (rather than `can_fix` ingredient suggestions), the SPA SHALL display a "What to do" section instead of an "Ingredients that can help" section.

#### Scenario: Diagnosis with ingredient fixes displayed
- **WHEN** the API returns a completed diagnosis with `can_fix` suggestions
- **THEN** the frontend displays the diagnosis name, causal chain, and a list of ingredient suggestions with reasons

#### Scenario: Diagnosis with procedural fixes displayed
- **WHEN** the API returns a completed diagnosis with `procedural_fix` suggestions (e.g., over-reduction)
- **THEN** the frontend displays the diagnosis name, causal chain, and a "What to do" section with actionable advice
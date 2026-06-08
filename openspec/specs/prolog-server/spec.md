## ADDED Requirements

### Requirement: SWI-Prolog HTTP server starts and listens on a configurable port
The server SHALL start an HTTP listener on a port (default 8000) and serve static files and JSON API endpoints.

#### Scenario: Server starts successfully
- **WHEN** the user runs the Prolog entry point
- **THEN** an HTTP server listens on port 8000 and responds to requests

### Requirement: POST /start endpoint
The server SHALL accept a `POST /start` request with a JSON body containing a `category` field (values: `"emulsion"`, `"unsure"`). The server SHALL reset any existing consultation state, initialize the hypothesis space for the given category, and return the first question.

#### Scenario: Start emulsion consultation
- **WHEN** a `POST /start` request is sent with body `{"category": "emulsion"}`
- **THEN** the server resets session state, initializes emulsion hypotheses, and returns a JSON response containing `question_id`, `text`, `type` ("yes_no"), and `hint`

#### Scenario: Start unsure consultation
- **WHEN** a `POST /start` request is sent with body `{"category": "unsure"}`
- **THEN** the server resets session state, initializes all problem-family hypotheses, and returns the first question

#### Scenario: Invalid category
- **WHEN** a `POST /start` request is sent with an unrecognized category
- **THEN** the server returns a 400 error with a descriptive message

### Requirement: POST /answer endpoint
The server SHALL accept a `POST /answer` request with a JSON body containing `question_id` and `answer` (values: `"yes"` or `"no"`). The server SHALL record the observation, mark the question as asked, and either return the next question or a completed diagnosis.

#### Scenario: Answer that does not complete diagnosis
- **WHEN** a `POST /answer` request is sent with a valid `question_id` and `answer`
- **THEN** the server records the observation, updates live hypotheses, selects the best next question, and returns a JSON response with `question_id`, `text`, `type`, and `hint`

#### Scenario: Answer that completes diagnosis
- **WHEN** a `POST /answer` request is sent and only one hypothesis remains
- **THEN** the server returns a JSON response with `complete: true`, `diagnosis`, `explanation` (chain of `step/4` entries), and `suggestions` (fixes)

#### Scenario: Answer for unknown question
- **WHEN** a `POST /answer` request is sent with a `question_id` not in the question set
- **THEN** the server returns a 400 error

### Requirement: POST /reset endpoint
The server SHALL accept a `POST /reset` request that retracts all session-asserted facts and returns confirmation.

#### Scenario: Reset consultation
- **WHEN** a `POST /reset` request is sent
- **THEN** all `observed/2` and `already_asked/1` facts are retracted and the server returns `{"status": "reset"}`

### Requirement: GET /explain endpoint
The server SHALL accept a `GET /explain` request that returns the full discovery chain for the current diagnosis, including causal steps and ingredient suggestions.

#### Scenario: Explain after diagnosis
- **WHEN** a `GET /explain` request is sent after a consultation has completed
- **THEN** the server returns a JSON response with `chains` (list of step narratives) and `fixes` (derived ingredient suggestions)

#### Scenario: Explain before diagnosis
- **WHEN** a `GET /explain` request is sent before a diagnosis is reached
- **THEN** the server returns a 400 error indicating no diagnosis is available

### Requirement: Static file serving
The server SHALL serve `ui/index.html` at the root path `/` with the appropriate content type.

#### Scenario: Request root path
- **WHEN** a `GET /` request is sent
- **THEN** the server returns the contents of `ui/index.html` with content type `text/html`
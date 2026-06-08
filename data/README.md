# String Data Files

TSV files loaded at startup by `string_loader.pl`. Tab-delimited, no quoting. Editable in any spreadsheet that exports TSV.

## File Schemas

### `questions.tsv`

| Column | Type | Description |
|--------|------|-------------|
| domain | atom | Source domain module (emulsions, dairy, starch, reduction, cooling) |
| qid | atom | Unique question identifier (e.g., `q_surface_oily`) |
| text | string | Question text displayed to user |
| hint | string | Explanation shown with question, starting with "Asking because:" |

Domain column is informational only — not used during loading. QID must be unique across all domains. Every QID must have a matching `question_implication/3` in a domain module.

### `steps.tsv`

| Column | Type | Description |
|--------|------|-------------|
| domain | atom | Source domain module (emulsions, dairy, starch, reduction, cooling) |
| from | atom | Source node (symptom or intermediate state) |
| to | atom | Target node (diagnosis or intermediate state) |
| summary | string | Short label for the step |
| detail | string | Full explanation of the causal transition |

Every `from` and `to` node must appear in at least one `symptom/2` or `<domain>_hypothesis/1` fact.

### `fix_details.tsv`

| Column | Type | Description |
|--------|------|-------------|
| ingredient | atom | Ingredient that can fix the diagnosis |
| diagnosis | atom | Diagnosis atom (e.g., `protein_denaturation`) |
| detail | string | Explanation of why this fix works for this diagnosis |

No duplicate `(ingredient, diagnosis)` pairs.

### `procedural_fixes.tsv`

| Column | Type | Description |
|--------|------|-------------|
| diagnosis | atom | Diagnosis atom (no ingredient fix exists for this) |
| action | string | Brief action advice |
| detail | string | Full instructions |

No duplicate `diagnosis` atoms.

## Conventions

- All ID fields (domain, qid, from, to, ingredient, diagnosis) are Prolog atoms — no quotes needed
- Text fields (text, hint, summary, detail, action) are Prolog strings or atoms — commas and periods are fine
- Never use literal tabs inside text fields
- Columns are fixed-order; do not reorder
- Header row is required and must match exactly
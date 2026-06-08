# Plan: Rebrand Content for Soup + Sauce, Beginner-Friendly Labels

## Scope

Update user-facing text across the application to:
1. Include "soup" alongside "sauce" in all content
2. Replace chemistry-forward category labels with observable-problem labels
3. Update title, descriptions, questions, explanations, and fix suggestions

**No code changes.** Only HTML + TSV data files. Inference engine (Prolog) untouched.

## Files to Change

### 1. `ui/index.html` — Landing Page

**Title change:**
```
Sauce & Emulsion Troubleshooting  →  Sauce, Soup & Emulsion Troubleshooting
```

**Category labels and descriptions:**

| Current | New |
|---------|-----|
| Broken Emulsion | **Separated / Has an oily layer** |
| Curdled Dairy Sauce | **Grainy, gritty, or split** |
| Lumpy Starch Sauce | **Too thin, lumpy, or dull appearance** |
| Over/Under-Reduced Sauce | **Too bitter or too watery** |
| Separated After Cooling | **Split or oily after cooling** |

**Descriptive copy change:** Replace "sauce" → "soup or sauce" in all card descriptions.

### 2. `data/questions.tsv` — Question Wording

23 questions total. Update text + hint columns.

**Pattern:** Every occurrence of "sauce" or "the sauce" → "soup or sauce" or "the soup or sauce" (natural phrasing).

**Examples:**
- `"Is the sauce lumpy?"` → `"Is the soup or sauce lumpy?"`
- `"Did the sauce split while heating?"` → `"Did the soup or sauce split while heating?"`
- `"The sauce needs more time..."` (hints) → `"The soup or sauce needs more time..."`

**Exceptional items:** Some fix detail references. TSV has "grainy" not lumpy. Keep questions simple but broad.

### 3. `data/steps.tsv` — Explanation Chain Text

29 rows. Update summary + detail text.

Replace "sauce" → "soup or sauce" or "the dish" where flows naturally.

**Examples:**
- `"The sauce has separated after cooling"` → `"The soup or sauce has separated after cooling"`
- `"The sauce stays thin and watery"` → `"The soup or sauce stays thin and watery"`
- `"Whisk into the sauce over low heat"` → `"Whisk into the soup or sauce over low heat"`

### 4. `data/fix_details.tsv` — Fix Suggestions

47 rows. Same pattern. Replace "the sauce" / "sauce" → "the soup or sauce" / "soup or sauce".

### 5. `data/procedural_fixes.tsv`

Only 4 rows + header. Same "soup or sauce" pattern in detail column if applicable. Currently no "sauce" occurrences but double-check.

## Risk / Edge Cases

- **"sauce" in fix verb instructions** — "add to the sauce" → "add to the soup or sauce". Fine.
- **String length** — Adding "soup or " may make some long hints wrap in UI. Minor, but note for QA.
- **"the" vs plain noun** — "sauce has" → "soup or sauce has" (keep grammar flow, insert "the" or adjust as needed per sentence).

## Not Doing

- No new domains or hypotheses
- No logic changes to Prolog knowledge base
- No API changes
- No new tests needed (existing tests validate mechanics, not wording)

## Estimate

~150 text replacements across 4 TSV files + 1 HTML file. Roughly 15-20 minutes if scripted, 45 minutes if manual per line.

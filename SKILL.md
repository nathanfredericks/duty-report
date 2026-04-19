---
name: duty-report
description: Generate an Acadia University Residence Life RA duty report as a PDF from a Typst template. Always use this skill whenever the user asks to generate, write, fill in, or compile a duty report, RA shift report, nightly rounds report, or residence-life duty log — even if they don't mention "typst" or "skill". Also use it when the user references duty_report.typ or duty_report_template.typ in this project. The skill collects the shift data interactively, writes a validated duty_report.typ, and compiles it to a canonically-named PDF (YYYY-MM-DD-BuildingCode-LastNames.pdf).
---

# Duty Report

Produce an Acadia RA duty-report PDF. The Typst template enforces the hard rules (building codes, student-ID formats, numeric incident reports, HH:MM times, round/section shape) — your job is to gather clean input, compose `duty_report.typ`, then compile.

The template (`duty_report_template.typ`) and the two Acadia header images (`acadia_logo.jpeg`, `acadia_tower.jpeg`) are bundled inside this skill at `assets/`. `scripts/build_report.py` copies them next to `duty_report.typ` on first run, so the skill works in any working directory.

Read `references/template_contract.md` before writing the `.typ` file. It is the authoritative argument shape.

## Workflow

### 1. Gather inputs

Ask only for what's missing. If the user pastes a description of the shift, extract what you can and confirm the rest. Never invent times, names, or section labels.

Collect, in order:

1. **Date** — year / month / day as integers. Default to today's date if not supplied.
2. **Building code** — one of `CHA, CHI, CRF, CRO, CUT, DEN, EAT, RJH, SEM, WHI, WMH`. Show the full list if the user is unsure.
3. **Staff on duty** — for *each* RA, collect `firstName`, `lastName`, and `studentId` separately. The studentId must match one of: 9 digits, 7 digits, 7 digits + lowercase letter, or 6 digits + lowercase letter. Re-prompt if it doesn't. Don't guess middle names or reformat what the user typed. The template sorts alphabetically — you don't need to.
4. **Duty question** — optional. Pass `[]` (empty content) if skipped.
5. **Incident report numbers** — zero or more; each must be all digits. Ask "any incident reports?" — if none, pass `()`.
6. **Rounds** — between 1 and 3 rounds. For each round:
   - `start` and `end` in 24-hour `HH:MM` (use `""` if not yet done).
   - **Sections** — ask the user explicitly. Building layouts differ: CHI uses four floors; other buildings may use `2A`, `3-Short`, `3-Long`, etc. Do not assume — ask. Each section is `(label, comments)`. The `label` is Typst content, so ordinals use `[1#super[st] Floor]`, `[2#super[nd] Floor]`, etc. Plain strings work too (`"2A"`).
   - **Per-section comments** — free-form content, typically one sentence.
   - **Round comments** — optional trailing narrative rendered after the section list (e.g., *"The building atmosphere was calm."*). If the building has no per-section breakdown for this round, leave `sections: ()` and put the whole round write-up in `comments`.

If the user says "the usual rounds" or "normal comments," ask them to be specific rather than making something up. The report is a record — fabricated content is worse than empty content.

### 2. Write duty_report.typ

Write the file to the user's current working directory. You do not need to copy the template or images — `build_report.py` syncs them from the skill's `assets/` folder on first run.

Follow the contract in `references/template_contract.md` exactly. Structured dicts only; no positional args; no formatted staff strings.

### 3. Compile

Run:

```bash
python3 scripts/build_report.py
```

The script reads `duty_report.typ`, derives `YYYY-MM-DD-CODE-LastNames.pdf` (last names sorted alphabetically, CamelCase-concatenated — e.g. `FredericksHillier`), and shells out to `typst compile`. Report the output path to the user.

### 4. If compilation fails

Typst will print an assertion message like `duty-report: staff[1].studentId "12345" must match …`. Show the message to the user verbatim and fix the input — the template's error text points at the exact offending field. Do *not* patch the template to work around a bad input; the validation is there on purpose.

## Why this shape

- **Structured staff dicts** (not "First Last (ID)" strings) mean the template — not the caller — owns the display format and the sort. One place to change if the format ever moves.
- **Building code, not name** — the filename needs the code, and the template derives the display name from a single map. The caller can't accidentally desync them.
- **Structured sections** — labels are data, so the template can apply ordinal superscripts and consistent bolding. Callers don't hand-write Typst markup inside comment cells.
- **Validation lives in the template** — anyone who runs the template directly, outside this skill, gets the same guarantees.

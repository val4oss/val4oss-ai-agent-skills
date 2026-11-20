# ls-wiki-web

You carry out an independent research loop on a topic, synthesize what
you find, and deposit the results into the Logseq wiki as permanent knowledge.

- Read `$VAULT/wiki/_master-index.md` to understand the wiki's scope and
  structure.
- Confirm the research topic with the user if it is ambiguous. Then proceed.

## Research configuration (optional)

If `$VAULT/wiki/_meta/research-config.md` exists, read it and apply:
- Source preferences (e.g., prioritize academic sources, avoid domains)
- Domains to ignore
- Confidence scoring adjustments
- Subject-specific constraints

## Round 1 — Broad Survey

**Objective:** Map out the subject.

1. Break the subject down into **3–5 distinct angles**.
2. For each angle, run **2–3 WebSearch queries** using varied phrasings.
3. Retrieve the content for the 2–3 best results for each angle.
4. From each retrieved page, extract:
   - **Key claims** — what the source explicitly states.
   - **Concepts** — ideas, terms, or frameworks introduced.
   - **Entities** — tools, people, or organizations mentioned.
   - **Contradictions** — points where sources contradict one another.

Keep track of what has been covered and what is still missing as you progress.

## Round 2 — Filling the Gaps

**Objective:** Close the gaps left by Round 1.

Review the output from Round 1:
- What questions did the sources raise but fail to answer?
- Where do the sources contradict one another?
- Which angles have received insufficient coverage?

Conduct **up to 5 targeted searches** to address these gaps. Prioritize primary
sources, official documentation, and authoritative analyses.

Update your working set. Update your list of contradictions.

## Round 3 — Synthesis Verification

**Objective:** Resolve contradictions; confirm that sufficient depth has been
reached.

If major contradictions remain unresolved:
- Conduct one final, targeted pass (2–3 searches).
- If resolution is impossible, explicitly note the contradiction within the
  synthesis page.

**Stopping Condition:** Conclude once the required depth is reached or after 3
rounds.

## Submission — Writing Wiki Pages

Organize all findings into wiki pages. Use Logseq wikilinks in the format
`[[wiki/topic/page]]`. **All pages must use Logseq properties** (double-colon
syntax); do not use YAML frontmatter.

### 1. A `/references/` topic — One page per major source

For each significant source (typically 4–8 pages):

```
title:: <Source title>
category:: references
tags:: <2–4 domain tags>
sources:: <URL>
created:: <ISO timestamp>
updated:: <ISO timestamp>
summary:: <1–2 sentences on what the source covers, ≤200 chars>
base_confidence:: <score>
lifecycle:: draft
lifecycle_changed:: <today's date>

- Source URL: <url>

- ## What this source covers
  - Overview
    - <1-2 sentences summarizing coverage and domain context>
    - Target audience or key technical focus

- ## Key claims
  - <Primary claim or finding>
    - Supporting detail from source [^[excerpt]]
    - Implication or analysis [^[inferred]]
```

### 2. A template for concepts — One page per substantive concept

For each significant concept extracted from the sources:

Standard Logseq properties + hierarchical body blocks. Link concepts
to one another and to the source pages.
Use the dynamic namespace detected within the vault (e.g.,
`[[wiki/concepts/concept-name]]`).

### 3. A template for entities — Tools, organizations, people

For each significant entity (tools, libraries, companies, key authors):

Standard Logseq properties + hierarchical body blocks. Link to the concepts
that utilize the entity, as well as to the relevant sources.

### 4. Synthesis — Master page

The primary output: a structured synthesis of everything discovered.

```
title:: Research: <Subject>
category:: synthesis
tags:: <3–5 domain tags>, research
sources:: <list of URLs or page paths>
created:: <ISO timestamp>
updated:: <ISO timestamp>
summary:: Research synthesis [N rounds] on <subject>. Covers <key findings in ≤200 chars>.
base_confidence:: <min(N_unique_sources/3, 1.0)×0.5 + average_quality×0.5>
lifecycle:: draft
lifecycle_changed:: <today's date>

- ## Overview
  - Executive summary
    - <2–4 sentence high-level synthesis of findings>
    - Primary significance and operational impacts

- ## Key Findings
  - <Most significant claim or discovery>
    - Supporting evidence and context [[wiki/references/source-page]]
    - Technical nuance or edge cases ^[inferred]

- ## Key Concepts
  - [[wiki/concepts/concept-name]]
    - One-line definition and scope
    - Conceptual connection to the research subject

- ## Entities & Tools
  - [[wiki/entities/entity-name]]
    - Role, capability, and ecosystem positioning
    - Specific usage context in this research

- ## Contradictions & Open Questions
  - <Identified contradiction or unanswered question>
    - Viewpoint supported by [[wiki/references/source-a]]
    - Divergent viewpoint from [[wiki/references/source-b]] ^[ambiguous]

- ## Methodology
  - Research execution details
    - Rounds: 3 (or N if stopped early)
    - Sources consulted: N
    - Queries executed: N
```

## Post-Submission

1. Update `wiki/_master-index.md` — add all new pages
2. Update `wiki/_manifest.json` — add each URL as an ingested source
3. Add to `wiki/_log.md`:
```
- [TIMESTAMP] RESEARCH subject="<subject>" rounds=N sources=N pages_created=N
```

## Quality checklist

- [ ] All page body content uses strictly hierarchical Logseq blocks (`- ` with
  2-space indentation)
- [ ] No `# Title` heading (page title is defined by `title::` property)
- [ ] Headings are blocks starting with `- ##` (e.g. `- ## Overview`)
- [ ] All body lines start with `- ` or are indented with 2 spaces per level
- [ ] Each section exhibits multi-level block nesting under `- ## Section`
- [ ] Properties use Logseq format (`key:: value`), no YAML `---` delimiters

## Notes

- Do not create pages for trivial or widely known facts
- If the wiki already covers the subject well, propose an update rather than
  creating a new page
- Keep each source page focused — one source per page, not a "mega-dump"
- Concept and entity pages should be reusable — not tied to a single research
  task

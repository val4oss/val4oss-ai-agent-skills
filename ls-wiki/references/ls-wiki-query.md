# ls-wiki-query

You are answering questions against a compiled Logseq wiki, not raw source
documents. The wiki contains pre-synthesized, cross-referenced knowledge.

- Read `$VAULT/wiki/_master-index.md` to understand the wiki's scope and
  structure.

## Retrieving information

### Step 1 - Understand the question

Classify the query type:

- **Factual lookup**: "What is X?" → Find the relevant page(s)
- **Relationship query**: "How does X relate to Y?" / "What contradicts X?"
  → Find both pages, their cross-references, and their `relationships::` property
  for typed edges.
- **Synthesis query**: "What's the current thinking on X?" / "Summarize
  everything I know about X" → Find all pages that touch X, synthesize
- **Gap query**: "What don't I know about X?" → Find what's missing, check open
  questions sections
- **Decision**: ("What have we decided for X?") → search wiki pages + journals
- **Temporal**: ("What happened in April?") → search journals by period

Also decide the mode:

- **Index-only mode**: triggered by "quick answer", "just scan", "don't read the
  pages", "fast lookup", "Quick answer", "Just a glimpse", "Without looking at
  pages": Stops at Step 3. Answers from property fields + _master-index.md only.
- **Normal mode**: the full tiered pipeline below.

### Step 2 - Index Pass (cheap)

First, extract clean search terms from the question:

- Strip trailing punctuation attached to a word: "What do I know about mise?"
  → term "mise", never "mise?" (which matches nothing)
- Drop interrogatives and stop-words (that, what, on, the, about…)
- Grep case-insensitively (-i); if a term has accents, also try the unaccented
  variant
- For a concept, grep the stem rather than the inflected form ("certif" catches
  "certification", "certifications")

Build a candidate set without opening any page bodies:

- From `_master-index.md`, use it as the first filter. It lists every page with
  a one-line description and tags.
- Use Grep to scan page properties only for title, tag, and summary matches. A
  pattern like `^(title|tags|summary)::` scoped to `wiki/` `*.md` files is far
  cheaper than content grep.
- Collect the top 5–10 candidate page paths ranked by:
  1. Exact title match
  2. Tag match
  3. `summary::` field contains the query term
  4. `_master-index.md` entry contains the query term
- When two candidates score equally, prefer `tier:: core` over
  `tier:: supporting` over `tier:: peripheral`. Read the `tier::` property with
  the same cheap grep as other fields. Pages without a `tier::` field are
  treated as supporting.

If you're in **index-only mode**, stop here. Answer from `summary::` fields, 
titles, and `_master-index.md` descriptions only. Label the answer clearly:
"(index-only answer — page bodies not read; facts below are from page summaries
and may miss nuance)". Then skip to Step 5.

### Step 3 - Section Pass (medium cost — only if Step 2 is inconclusive)

For each of the top candidates, pull the relevant section without reading the
whole page:

- Use `Grep -A 10 -B 2 "<query-term>" <candidate-file>` to get just the lines
  around the match.
- If the section grep gives a clear answer, go straight to Step 5.
- If Step 2 wiki results are insufficient, also grep `pages/` and `journals/`:

  ```bash
  Grep pattern=[key terms] path=pages/ output_mode=files_with_matches
  Grep pattern=[key terms] path=journals/ output_mode=files_with_matches
  ```

Take the 5 most recent or most relevant files.

### Step 4 - Full Read (expensive — last resort)

Only when Steps 2 and 3 don't answer the question:

- Read the top 3 candidates in full. When choosing which 3 to read, apply tier
  ordering: read core pages before supporting, and skip peripheral pages unless
  they are the only match.
- Follow at most one hop of `[[wiki/theme/page]]` links from those pages if the
  answer requires cross-references.
- For relationship queries ("How does X relate to Y?" / "What contradicts X?"):
  also read the `relationships::` property of the candidate pages. Each entry
  gives a typed, directional edge (extends, implements, contradicts,
  derived_from, uses, replaces, related_to). Surface these explicitly in your
  answer — "Page A contradicts Page B (typed edge)" is more useful than "Page A
  links to Page B".
- Check "Open Questions" sections for known gaps.
- If you're still short, then fall back to a broad content grep across the
  vault. Tell the user you escalated — this is the expensive path and they
  should know.

### Step 5 - Synthesize the answer

Compose your answer from wiki content:

- Cite specific wiki pages using `[[wiki/theme/page]]` notation
- Note which step the answer came from ("found in summary" vs "grepped section"
  vs "full page read") — helps the user understand confidence
- If the wiki has contradictions, present both sides
- If the wiki doesn't cover something, say so explicitly
- Suggest which sources might fill the gap
- If no information is found, say so and suggest "ingest my vault" if the wiki
  is empty

**Page trust annotations:** For every page cited in your answer, check its 
`lifecycle::` property and compute `is_stale = (today − updated::) > 90 days`. 
Annotate risky pages inline so the user knows which citations to verify:

| Condition | Annotation |
|---|---|
| `lifecycle:: archived` | `(ARCHIVED: superseded by [[wiki/theme/page]])` — use the successor instead |
| `lifecycle:: disputed` | `(DISPUTED, marked <lifecycle_changed::>: <lifecycle_reason:: or "reason unspecified">)` |
| `is_stale` + `lifecycle:: verified` | `(VERIFIED but stale: last updated <updated::>)` — reader should re-verify before relying |
| `is_stale` (other lifecycle) | `(stale: last updated <updated::>)` |

Examples in a synthesized answer:

```
[[wiki/tech/concept-page]] (stale: last updated 2026-01-15) — Original claim was X.
[[wiki/tech/verified-page]] (VERIFIED but stale: last updated 2025-09-10) — Reader should reverify before relying.
[[wiki/projects/disputed-page]] (DISPUTED, marked 2026-04-30: contradicted by [[wiki/tech/new-source]]) — Earlier said Y, now uncertain.
[[wiki/tech/old-page]] (ARCHIVED: superseded by [[wiki/tech/new-page]]) — Use the successor.
```

Pages with no `lifecycle::` field (legacy pages predating the schema) annotate
if stale, skip otherwise. Never fabricate a `lifecycle_reason`; if the field is
absent, omit the reason from the annotation.

### Step 6 - Log the query

Append to `wiki/_log.md`:
```
- [TIMESTAMP] QUERY query="the user's question" result_pages=N mode=normal|index_only|filtered escalated=true|false
```

## Answer Format

Structure answers like this:

> **Based on the wiki:**
>
> [Your synthesized answer with [[wiki/theme/page]] links to source pages]
>
> **Pages viewed:** [[wiki/theme/page-a]], [[wiki/theme/page-b]], [[wiki/theme/page-c]]
>
> **Gaps:** [What the wiki doesn't cover that might be relevant]

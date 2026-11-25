---
name: ls-wiki
description: Creates and manages a wiki knowledge base using Logseq architecture. Invoked when the user needs to add and organize knowledge or research information from the knowledge base. Set up the wiki with `ls-wiki-setup`. Ingest sources with `ls-wiki-ingest`.
metadata:
  author: val4oss
  version: '1.1.0'
---

# logseq-wiki

A skill-based framework for building and maintaining a Logseq knowledge base
with LLMs. Instead of asking an LLM the same questions over and over, you
compile knowledge once into interconnected pages and keep them current, where
Logseq is the viewer and the LLM is the maintainer.

This file is the single source of truth for the page format, manifest, log and
output rules. The files in `references/` link here instead of repeating it.

## Vault

`Vault` is the root directory of the Logseq knowledge base. If not in memory,
ask the user to provide the vault path, and store it in your memory.

It is **FORBIDDEN** to modify or create files outside the `wiki/` directory.

* pages/ — themes and projects (READ-ONLY)
* journals/ — Daily user notes in format YYYY_MM_DD.md (READ-ONLY)
* assets/ — images and PDFs referenced from markdown files (READ-ONLY)
* logseq/config.edn — Logseq configuration (READ-ONLY)
* wiki/ — wiki managed by AI agents (READ-WRITE)
  * wiki/wiki___index.md — themes only (one line per theme)
  * wiki/_manifest.json — Ingested sources tracking (machine state)
  * wiki/wiki___log.md — Short changelog of write operations
  * wiki/wiki___taxonomy.md — Controlled tags
  * wiki/_meta/exclusions.yml — Sources never ingested
  * wiki/wiki___[theme]___index.md — Index of the pages of the theme
  * wiki/wiki___[theme]___[page].md — Wiki page

All wiki pages are **flat files** directly in `wiki/` (no subfolders for pages).
The Logseq namespace is encoded in the file name with `___` in place of `/`
(Logseq's default `:file/name-format :triple-lowbar`): the file
`wiki___theme___page.md` is the Logseq page `wiki/theme/page`.

## Output rules (all actions)

Be terse by default. The user should not have to read a wall of text.

* No narration of internal steps, no file dumps, no page contents.
* Ingest/capture/web: print one line per source
  (`<source> → N created, M updated`), then one total line.
  List created file paths only when the user asks (`verbose`).
* Query: print only the answer format defined in `ls-wiki-query.md`.
* Print warnings and skipped files, never routine successes.
* If the user says "verbose" or "detail", print the full list of touched files.

## Page format

* Files are Markdown pages (`.md`), named `wiki___[theme]___[slug].md` and
  linked by their page name: `[[wiki/theme/slug]]`.
* The slug is kebab-case, ASCII, max 50 characters, and never contains `___`.
* `title::` MUST equal the page name (`wiki/theme/slug`), so the title, the file
  name and the links all resolve to the same Logseq page. The human description
  goes in `summary::`.
* Pages start with properties (no `---` separator), one line each:

  ```md
  title:: wiki/theme/page-slug
  tags:: tag1, tag2
  sources:: [[pages/source]], [[journals/2026_04_01]]
  summary:: One sentence (≤200 characters)
  updated:: 2026-05-22

  - ## Section
    - Core claim
      - Detail from the source
        - Deduction ^[inferred]
        - Conflicting information ^[ambiguous]
  ```

  Required: `title`, `tags`, `sources`, `summary`, `updated`.
  Optional, only when meaningful:
  * `confidence:: high|medium|low` — only if not obvious from the sources
  * `lifecycle:: reviewed|verified|disputed|archived` — omit for drafts. For
    archived pages add `superseded_by:: [[wiki/theme/new-page]]`; for disputed
    pages add `lifecycle_reason:: ...`
  * `relationships:: [[wiki/x/y]] (extends)` — typed edges, only when the source
    makes the type clear. Types: `extends`, `implements`, `contradicts`,
    `derived_from`, `uses`, `replaces`, `related_to`.
  * `tier:: core|supporting|peripheral` — set by a lint pass from link counts
    (core ≥ 5 links, peripheral ≤ 1), never at creation.

* Body rules (Logseq outliner):
  * No `# Page Title` header.
  * Every line after the properties starts with `- `, nested with exactly
    2 spaces per level. Headings are blocks: `- ## Section`.
  * Nest only when it adds structure; a simple fact does not need 3 levels.
  * No `## Links` section: put `[[wiki/theme/page]]` links inline where relevant.
* **`#` rule (critical).** Logseq creates a tag page for any `#text`, including
  inside a word (`bsc#1268430`, `PR#10`), which pollutes the graph. Every
  token that contains a `#` followed by text MUST be wrapped in backticks, which
  prevents the tag. Write exactly one backtick at each end, as in:

  ```md
  - Fixed in `bsc#1268430`, see `PR#10` and `#1234`
  ```

  * Wrap the whole token, from its first character to its last (including any
    prefix and digits).
  * Already safe, do not wrap again: text in a markdown link label or URL
    (`[bsc#1268430](https://...)`), text already in backticks or a fenced code
    block, and heading blocks `- ## Section` (`#` followed by a space).
  * Copy the token exactly as in the source: never delete, shorten or respace it
    (`bsc #1268430` is wrong).
  * Deliberate tags go only in `tags::`, written without `#`.
  * Never write an empty `[[]]` link.
  * Before saving a page, scan it: `grep -nE '#[^# ]' <file>`. Every hit must be
    in one of the safe places above, otherwise wrap it in backticks. Ignore the
    title line. Never fix a hit by removing the token.
* Provenance markers: no mark = stated in the source; `^[inferred]` = deduction
  or synthesis by an LLM; `^[ambiguous]` = contradictory or vague sources.
* Assets are referenced with `![](assets/image.png)`.
* Size: keep a page under about 300 lines; split it by sub-topic above that.

## Wiki Architecture

### `_manifest.json`

```json
{
  "version": 1,
  "last_ingest": "YYYY-MM-DDTHH:MM:SS",
  "stats": { "total_sources_ingested": 0, "total_pages_created": 0 },
  "sources": {
    "pages/file.md": {
      "ingested_at": "YYYY-MM-DDTHH:MM:SS",
      "content_hash": "sha256:<64-char-hex>",
      "pages_created": ["wiki/wiki___theme___page.md"],
      "pages_updated": []
    }
  }
}
```

* Hash: `shasum -a 256 -- "<file>" | awk '{print $1}'`
* Stats are recalculated from real data on each update: `len(sources)` and the
  number of `wiki___*___*.md` page files in `wiki/`, excluding the theme
  `*___index.md` files.

### `wiki___log.md`

One line per **write** operation (setup, ingest, capture, web, taxonomy).
Reads such as queries are never logged.

```md
- ## Log
  - [YYYY-MM-DDTHH:MM:SS] INGEST source="pages/file.md" created=N updated=M
  - [YYYY-MM-DDTHH:MM:SS] SETUP themes=N
```

Verbs: `SETUP`, `INGEST`, `CAPTURE`, `RESEARCH`, `TAG_AUDIT`. Never read the whole
log; read only its last 20 lines. When it exceeds 100 lines, move the older
entries to `wiki/wiki___log-archive.md`.

## Skill actions

| Action | Reference | Use for |
|--------|-----------|---------|
| `ls-wiki-setup` | [setup](./references/ls-wiki-setup.md) | "set up my wiki": create the `wiki/` structure |
| `ls-wiki-ingest` | [ingest](./references/ls-wiki-ingest.md) | "ingest my vault", "add this to the wiki", "process these docs"; append (default) or full mode |
| `ls-wiki-query` | [query](./references/ls-wiki-query.md) | questions about the wiki; "quick answer" = index-only mode |
| `ls-wiki-web` | [web](./references/ls-wiki-web.md) | "research X": web research stored as wiki pages |
| `ls-wiki-taxonomy` | [taxonomy](./references/ls-wiki-taxonomy.md) | "fix my tags"; consult before assigning tags |
| `ls-wiki-capture` | [capture](./references/ls-wiki-capture.md) | "save this": store the current conversation as a note |

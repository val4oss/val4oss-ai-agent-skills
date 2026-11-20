---
name: ls-wiki
description: Creates and manages a wiki knowledge base using Logseq architecture. Invoked when the user needs to add and organize knowledge or research information from the knowledge base. Set up the wiki with `ls-wiki-setup`. Ingest sources with `ls-wiki-ingest`.
metadata:
  author: val4oss
  version: '1.0.0'
---

# logseq-wiki

A skill-based framework for building and maintaining a Logseq knowledge base
with LLMs. Instead of asking an LLM the same questions over and over, you
compile knowledge once into interconnected pages and keep them current, where
Logseq is the viewer and the LLM is the maintainer.

## Vault

`Vault` is the root directory of the Logseq knowledge base. It contains all the
files and directories that make up the wiki. The vault is the main entry point
for the Logseq application and is where all the content is stored.
If not in memory, ask the user to provide the vault path, and store it in your
memory.

### Vault Tree Structure

It is **FORBIDDEN** to modify or create files outside the `wiki/` directory. The
vault structure is as follows:

* pages/ — themes and projects (READ-ONLY)
* journals/ — Daily user notes in format YYYY_MM_DD.md (READ-ONLY)
* assets/ — images and PDFs referenced from markdown files (READ-ONLY)
* wiki/ — wiki managed by AI agents (READ-WRITE)
  * wiki/_master-index.md — global index
  * wiki/_manifest.json — Ingested sources tracking
  * wiki/_log.md — Operations history
  * wiki/[theme]/_index.md — Index for the theme
  * wiki/[theme]/[page].md — Wiki page

### Configuration

Configuration file in Extensible Data Notation: `$VAULT/logseq/config.edn`
(READ-ONLY).
  * Lines starting with `;; ` are comments
  * `:key :value` are key-value pairs

* `:preferred-workflow`: Workflow style, either `:now` for NOW/LATER or `:todo`
  for TODO/DOING

## Syntax

* Files are pages and are written in Markdown format with a `.md` extension
  * Filename format: the `/` becomes `___`, defining a visual folder/file
    structure; there are no additional subfolders from known VAULT directories
  * Journal filename format: `journals/YYYY_MM_DD.md`
* Pages always start with properties (no `---` separator)

  ```md
  title:: Page name
  category:: theme-name
  tags:: tag1, tag2, tag3
  sources:: [[Page Source]], [[journals/2026_04_01]]
  summary:: Summary of the page in one sentence (≤200 characters)
  provenance:: extracted: 0.72, inferred: 0.25, ambiguous: 0.03
  base_confidence:: 0.65
  lifecycle:: draft
  lifecycle_changed:: 2026-05-22
  tier:: supporting
  created:: 2026-05-22
  updated:: 2026-05-22
  relationships:: [[wiki/concepts/related-concept]] (extends), [[wiki/entities/related-entity]] (uses)
  
  - ## [Section]
    - Core statement or topic claim
      - Context or factual detail directly from source
        - Further refinement, annotation, or decision ^[inferred]
        - Contradictory or ambiguous information ^[ambiguous]
  
  - ## Links
    - [[wiki/[theme]/_index]]
    - [[wiki/[theme]/[linked-page]]]
  ```

* Pages are written with blocks (Logseq outliner structure)
  * Do NOT include a `# Page Title` header (title is defined by `title::` and
    the file path)
  * Headings are blocks themselves and MUST start with `- `:
    e.g. `- ## Section`
  * Every line after properties MUST start with `- ` (or be indented under a
    block with strictly 2 spaces per level)
  * Never produce flat bullet lists; nest subordinate information:
    * Section (`- ## Section`): Section block heading
    * Level 1 (`  - `): Core statement, entity, or claim
    * Level 2 (`    - `): Context, facts, data points, or quotes
    * Level 3 (`      - `): Annotations, provenance (`^[inferred]`), or
      cross-links
* Links are created with `[[Page Name]]` or `[[Page Name#Block ID]]`
* Assets are referenced with `![](assets/image.png)` or
  `![](assets/document.pdf)`

### Block Hierarchy & Indentation Rules

Logseq is an outliner where blocks nest hierarchically. All lines after page
properties must start with `- ` or 2-space indentation.
Never use `# Page Title` headings, bare headings, or unindented paragraphs.

#### ❌ Incorrect (Bare Headings, `# Title`, or Flat Lines):

```md
# Architecture Document

## Architecture
The system uses a distributed event bus for inter-service communication.
- Uses Kafka for streaming
- High throughput
- Contradicts old design ^[ambiguous]
```

#### ✅ Correct (Logseq Hierarchical Blocks):

```md
- ## Architecture
  - Distributed event bus for inter-service communication
    - Streaming backbone implemented with Kafka
      - Configured for high throughput and at-least-once delivery
      - Replaces previous RabbitMQ broker [[wiki/decisions/event-broker]]
    - Performance characteristics
      - Observed latency under 5ms ^[inferred]
```

### Tiering and Importance (`tier::`)

Controls the update priority during an ingest or research operation:
* `core`: Central pages with high connectivity (>= 5 links), always updated,
  priority in research.
* `supporting`: Standard pages, updated if sources provide new information.
* `peripheral`: Low connectivity pages (<= 1 link), ignored and skipped if low
  on tokens.

### Confidence and Lifecycle (`base_confidence::` and `lifecycle::`)

* `base_confidence::`: Automatically computed at write time:
  `base_confidence = source_count_score * 0.5 + source_quality_score * 0.5`
  * `source_count_score = min(N / 3, 1.0)`
  * `source_quality_score = avg(quality of each source)`
 
  Quality of sources:

  * `paper` (arXiv, conf): 1.0
  * `official` (vendor docs, .gov): 0.9
  * `documentation` (high-quality third-party docs): 0.85
  * `book`: 0.8
  * `repository` (READMEs, codebases): 0.75
  * `blog`: 0.55
  * `session_transcript`: 0.5
  * `forum` (StackOverflow, HN, Reddit): 0.4
  * `unknown`: 0.4
  * `llm_generated` (LLM self-reflection): 0.3

* `lifecycle::`:
  * `draft`: Page is in draft state, not yet validated.
  * `reviewed`: Validated by a human.
  * `verified`: Highly validated (not degraded over time).
  * `disputed`: Contradiction or doubt flagged by a human or linter.
  * `archived`: Outdated or deprecated; can include:
    `superseded_by:: [[wiki/concepts/new-page]]`

### Typed Relationships (`relationships::`)

Adds directed semantic relationships between pages, with a type of relationship
in parentheses. `relationships:: [[wiki/concepts/transformer-architecture]] (extends), [[wiki/concepts/lstm]] (contradicts)`

Allowed relationship types:
* `extends`: Builds on or generalizes the related page.
* `implements`: Realizes the related page.
* `contradicts`: Directly conflicts with or refutes the related page.
* `derived_from`: Based on or adapted from the related page.
* `uses`: Technical dependency.
* `replaces`: Replaces or makes the related page obsolete.
* `related_to`: General relationship without a specific type.

### Provenance (`provenance::`)

* No marks: Fact extracted directly from the source, no inference.
* `^[inferred]`: Deduction, extrapolation, or synthesis by an LLM.
* `^[ambiguous]`: Contradictory or ambiguous sources.

Page property summary ratios: `provenance:: extracted: 0.70, inferred: 0.20, ambiguous: 0.10`


## Wiki Architecture

### Structure of `_manifest.json`

```json
{
  "version": 1,
  "last_ingest": "YYYY-MM-DDTHH:MM:SS",
  "stats": {
    "total_sources_ingested": 0,
    "total_pages_created": 0
  },
  "sources": {
    "pages/file.md": {
      "ingested_at": "YYYY-MM-DDTHH:MM:SS",
      "content_hash": "sha256:<64-char-hex>",
      "pages_created": ["wiki/theme/page"],
      "pages_updated": []
    }
  }
}
```

* Hash: `shasum -a 256 <file> | awk '{print $1}'`
* Global state: mandatory recalculation:
  * `total_sources_ingested`: `len(sources)`.
  * `total_pages_created`: number of `.md` files created in `wiki/` excluding `_master-index.md`, `_log.md`, `_meta/*`.
* Values are always calculated from real data on each manifest update, never
  updated incrementally.

### Structure of `_log.md`

Lines with `- YYYY-MM-DDTHH:MM:SS - [skill-name] - [action]`

* Example:

```md
- ## Log
  - [YYYY-MM-DDTHH:MM:SS] SETUP — wiki initialization
  - [YYYY-MM-DDTHH:MM:SS] INGEST — N sources, M pages created
  - [YYYY-MM-DDTHH:MM:SS] UPDATE — N sources modified, M pages updated
  - [YYYY-MM-DDTHH:MM:SS] REBUILD — archive to wiki/_archive/YYYY_MM_DD/
```

## Skill actions

| Action | References | Description |
|--------|------------|-------------|
| `ls-wiki-setup` | [ls-wiki-setup.md](./references/ls-wiki-setup.md) | Initializes the Logseq wiki. Creates the `wiki/` structure with `_master-index.md`, `_manifest.json`, `_log.md`, and theme subdirectories detected from `pages/`. |
| `ls-wiki-ingest` | [ls-wiki-ingest.md](./references/ls-wiki-ingest.md) | Distills the entire Logseq vault into the wiki. Use when the user says "ingest my vault", "ingest everything", "distill my notes", "create the wiki from my notes", "ingest complete", "add this to the wiki", "process these docs", "ingest this folder". Also triggers when the user drops a file and wants it incorporated into their existing knowledge base. Also handles raw mode: "process my drafts", "promote my raw pages", or any reference to the wiki/_raw/ staging directory. Default mode: append (skip unchanged sources). Full mode: reprocess everything. |
| `ls-wiki-query` | [ls-wiki-query.md](./references/ls-wiki-query.md) | Answers questions by searching the compiled Logseq wiki. Use this skill when the user asks a question about their knowledge base, wants to find information across their wiki, asks "what is X", "finds", "what do I know about", "find everything related to Y", or wants synthesized answers with citations from their wiki pages. Also use when the user wants to explore connections between topics in their wiki. Works from any project. Includes an index-only fast mode triggered by "quick answer", "just scan", "don't read the pages", "reply quickly", "just a preview", "without reading the pages" — returns answers from page summaries and frontmatter without reading page bodies. |
| `ls-wiki-web` | [ls-wiki-web.md](./references/ls-wiki-web.md) | Autonomous, multi-round web research on a given topic, followed by a synthesis of the findings and their storage in a Logseq wiki as structured pages. This process is triggered when the user says "/wiki-research [topic]," "research X," "find everything about Y," or "deep dive into Z"—or whenever they request comprehensive web-based information on a subject to be saved directly into their wiki. |
| `ls-wiki-taxonomy` | [ls-wiki-taxonomy.md](./references/ls-wiki-taxonomy.md) | Enforce consistent tagging across the Logseq wiki. Use when the user says "fix my tags", "normalize tags", "clean up tags", "tag audit", "tag taxonomy", or whenever creating/updating wiki pages. Always consult this skill before assigning tags to any wiki page. |
| `ls-wiki-capture` | [ls-wiki-capture.md](./references/ls-wiki-capture.md) | Save the current conversation as a permanent, structured wiki note. Trigger when the user says "save this", "/wiki-capture", "capture this", "archive this conversation", "preserve this", "add this to my wiki", or wants to turn the current discussion into durable knowledge. The skill classifies the content, rewrites it as declarative knowledge (not a transcript), and deposits it into the appropriate wiki theme. |


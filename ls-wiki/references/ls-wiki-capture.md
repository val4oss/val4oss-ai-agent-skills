# ls-wiki-capture

You preserve knowledge from the current conversation as a permanent,
structured Logseq wiki note. Extract the substance—the knowledge
itself—not a summary of conversational back-and-forth.

## Cardinal rules

* All paths read from `$VAULT` should be quoted in shell commands.
* Never modify files outside `$VAULT/wiki/`.

## Prerequisites

1. Read `$VAULT/wiki/wiki___index.md` to identify existing pages, avoid
   duplicates, and choose the correct theme.
2. Read `$VAULT/wiki/wiki___taxonomy.md` to assign canonical tags.

## Step 1: Identify Knowledge Worth Preserving

Scan the conversation history. Ask: What durable knowledge developed here that
holds value in three months without any context of this chat?

**Preserve:**
- Architectural, design, or strategic decisions and their rationale
- Frameworks, mental models, workflows, and taxonomies developed
- Technical procedures, command patterns, or configuration findings
- Synthesized understanding or deep explanations of complex topics
- Core facts from external sources discussed during the session

**Discard:**
- Conversational chit-chat, scheduling, greetings, and pleasantries
- Exploratory questions or dead ends with no conclusive outcome
- Information already documented in the wiki

If no substantive knowledge emerged, inform the user and stop.

## Step 2: Classify Content Type and Target Theme

Assign one of five types to determine the target theme, structure, and tone:

| Type | Description | Target Theme |
|---|---|---|
| `synthesis` | Multi-step analysis or specific answer | `synthesis` |
| `concept` | Definition, mental model, or framework | `concepts` |
| `source` | Summary of an external document or article | `references` |
| `decision` | Architectural or technical design choice | `synthesis` |
| `session` | Multi-topic recap across multiple areas | `journal` |

If content explicitly pertains to a dedicated project, use the theme
`projects/<project-name>` instead (file `wiki___projects___<project-name>___<slug>.md`).

## Step 3: Rewrite as Declarative Knowledge

Write the knowledge directly in declarative present tense. Never write a
conversation transcript:

- ❌ "The user asked about X and the assistant explained that..."
- ✅ "X operates by distributing requests across available nodes..."
- ❌ "We decided to adopt Y because..."
- ✅ "Y is chosen over Z due to lower memory overhead. ^[inferred]"

Apply standard provenance markers:
- **Extracted** — explicitly stated or proven in the conversation (no marker)
- **Inferred** — extrapolated or synthesized by the model → `^[inferred]`
- **Ambiguous** — disputed, uncertain, or conflicting points →
  `^[ambiguous]`

## Step 4: Slug and Title Generation

Derive a clean, descriptive title from the core topic. For the filename:
- Lowercase with hyphens (`kebab-case`)
- Maximum 50 characters
- Avoid dates in the slug (the page is dated by `updated::`)

## Step 5: Write the Logseq Page

Write the file using Logseq property syntax (never YAML delimiters) and strict
hierarchical outliner blocks (2-space indent per level):

```md
title:: wiki/<theme>/<slug>
tags:: <2-5 canonical tags from taxonomy>
sources:: conversation:<YYYY-MM-DD>
summary:: <1-2 sentences, ≤200 characters, summarizing the page>
updated:: <YYYY-MM-DD>

- ## Overview
  - Core concept or decision
    - Context and primary architectural intent
    - Specific problem addressed

- ## Details
  - Primary technical mechanism
    - Implementation specifics or configuration parameters
    - Edge cases and operational caveats ^[inferred]

- ## Related Knowledge
  - [[wiki/<theme>/<related-page>]]
    - Context of relation or dependency
```

Include 2–5 outgoing wikilinks (`[[wiki/<theme>/<page>]]`) to existing wiki
pages.

## Step 6: Update System Files

1. **`wiki/wiki___[theme]___index.md`** — Append link to new page.
2. **`wiki/_manifest.json`** — Register source entry under `sources`:
   ```json
   "conversation:<YYYY-MM-DD>": {
     "ingested_at": "<ISO-TIMESTAMP>",
     "source_type": "conversation",
     "pages_created": ["wiki/wiki___<theme>___<slug>.md"],
     "pages_updated": []
   }
   ```
3. **`wiki/wiki___log.md`** — Append log line:
   ```
   - [TIMESTAMP] CAPTURE type=<type> slug=<slug> page=<path>
   ```

## Edge Cases

| Situation | Resolution |
|---|---|
| Brief content (< 3 key points) | Ask to expand; proceed only if confirmed |
| Similar page exists in wiki | Propose updating existing page instead |
| Ambiguous content type | Prompt user to pick best matching theme |
| Multiple distinct topics | Propose splitting into multiple wiki pages |

## Quality Checklist

- [ ] All properties follow Logseq syntax (`key:: value`, no YAML `---`)
- [ ] No `# Title` heading (page name is defined by `title::`)
- [ ] Headings are blocks starting with `- ##` (e.g. `- ## Overview`)
- [ ] All body lines start with `- ` or are indented with 2 spaces per level
- [ ] Content is written in declarative present tense (not a transcript)
- [ ] `#` rule of `SKILL.md` respected (identifiers wrapped, none removed)
- [ ] At least 2 outgoing wikilinks (`[[wiki/<theme>/<page>]]`) are included
- [ ] System files (theme index (`wiki___[theme]___index.md`), `_manifest.json`, `wiki___log.md`) updated
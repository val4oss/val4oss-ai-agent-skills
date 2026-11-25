# ls-wiki-setup

Initializes the Logseq wiki. Invoked when the user says "Initiate my wiki",
"set up my wiki", "create my wiki", "start the wiki". Creates the `wiki/` structure
with `wiki/wiki___index.md`, `_manifest.json`, `wiki___log.md`, and one flat index file per
theme detected from `pages/` (`wiki___[theme]___index.md`).

## Cardinal rules

* All paths read from `$VAULT` should be quoted in shell commands.

## Step 0 - Preliminary analysis (dry run)

Before any writing takes place, conduct a thorough analysis and request
confirmation.

1. List files in `$VAULT/pages/`
2. Detect candidate themes/projects: identify `##` sections to extract primary
  themes.
3. Detect collisions: verify if a candidate theme already exists as a file in
  `$VAULT/pages/` or `$VAULT/wiki/`.
4. If `$VAULT/wiki/_meta/exclusions.yml` already exists (re-run), apply it to
  the candidate themes.
5. Show a short dry-run report and ask for one confirmation to proceed.

  ```
  Themes     : [list]
  Collisions : [list or "None"]
  To create  : 5 system files + N theme indexes
  ```

## Step 1 - Verify current state

Read `_manifest.json` if it exists, and check if the wiki has already been set up.
Ask the user for confirmation to proceed if the wiki has already been set up. If 
`$VAULT/wiki/` exists but is empty, continue.

## Step 2 - Create wiki structure

Create these files:

### `wiki/wiki___index.md`

```md
title:: wiki/index
tags:: index, wiki
summary:: Primary index of the Logseq wiki — Entry point for navigation.
updated:: [DATE]

- ## Themes
```

Then add one line under `- ## Themes` for each detected theme, and a Meta
section:

```md
  - [[wiki/[theme]/index]] — [Short summary]

- ## Meta
  - [[wiki/log]] — Operation history
```

### `wiki/wiki___log.md`

```md
title:: wiki/log
tags:: log, wiki
summary:: History of wiki write operations.
updated:: [DATE]

- ## Log
  - [DATE]T[TIME] SETUP themes=[N]
```

### `wiki/_manifest.json`

```json
{
  "version": 1,
  "last_ingest": null,
  "stats": {
    "total_sources_ingested": 0,
    "total_pages_created": 0
  },
  "sources": {}
}
```

### `wiki/wiki___taxonomy.md`

```md
title:: wiki/taxonomy
tags:: taxonomy, wiki, meta
summary:: Controlled tags and taxonomy for the wiki.
updated:: [DATE]

- ## Rules
  - Max 5 tags per page.
  - Tags are lowercase, no space, hyphen only: `my-tag` not `MyTag`.
  - Prefer global tags over specific tags: `my-tag` instead of
    `my-tag-subtag`.

- ## Canonical tags
  - | Tag | Usage |
    |-----|-------|
    | index | Page is an index page, with links to other pages. |
    | wiki | Page is part of the wiki. |
    | log | Page is a log or history of operations. |
    | meta | Page is a meta page, with information about the wiki. |
```

### `wiki/_meta/exclusions.yml`

```yaml
# Exclusions for wiki setup
# Files or patterns to never ingest in the wiki

files:
  # - pages/sensitive-file.md

patterns:
  # - "pages/private-*.md"
  # - "journals/2025_*.md"

tags:
  # - "private"

themes:
  # - "password"
```

### `wiki/wiki___[theme]___index.md`

```md
title:: wiki/[theme]/index
tags:: index, [theme]
summary:: Index of pages for the [theme] theme.
updated:: [DATE]

- ## Pages
  - _(To fill in during the ingest process)_

- Back to [[wiki/index]]
```

## Step 3 - User confirmation

Print at most 3 lines: number of themes created, the path to
`wiki/wiki___index.md`, and the next step ("Run `ingest my vault`").

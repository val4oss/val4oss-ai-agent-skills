# ls-wiki-setup

Initializes the Logseq wiki. Invoked when the user says "Initiate my wiki",
"set up my wiki", "create my wiki", "start the wiki". Creates the `wiki/` structure
with `_master-index.md`, `_manifest.json`, `_log.md`, and theme subdirectories
detected from `pages/`.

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
4. Read `$VAULT/wiki/_meta/exclusions.yml` if it exists, and apply exclusions to
  the candidate themes.
5. Show the dry-run report to the user, and ask for confirmation to proceed.
  Do not continue without explicit confirmation.

  ```
  Detected themes     : [list]
  Collisions          : [list or "None"]
  Active exclusions   : [list or "None"]
  Files to create     : wiki/_master-index.md, wiki/_log.md, wiki/_manifest.json,
                        wiki/_meta/taxonomy.md, wiki/_meta/exclusions.yml,
                        wiki/[theme]/_index.md (×N)
  ```

## Step 1 - Verify current state

Read `_manifest.json` if it exists, and check if the wiki has already been set up.
Ask the user for confirmation to proceed if the wiki has already been set up. If 
`$VAULT/wiki/` exists but is empty, continue.

## Step 2 - Create wiki structure

Create these files:

### `wiki/_master-index.md`

```md
title:: Wiki — Primary Index
category:: meta
tags:: index, wiki
summary:: Primary index of the Logseq wiki — Entry point for navigation.
created:: [DATE]
updated:: [DATE]

# Wiki — Primary Index

## Themes
```

For each detected theme:

```md
- [[wiki/[theme]/_index]] — [Short summary]

## Meta

- [[wiki/_log]] — Operation history
```

### `wiki/_log.md`

```md
title:: Wiki — Operations Log
category:: meta
tags:: log, wiki
summary:: History of all wiki operations (ingest, update, rebuild).
created:: [DATE]
updated:: [DATE]

# Wiki — Log

## Log

- [DATE]T[TIME] SETUP — wiki initialization, [N] detected themes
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

### `wiki/_meta/taxonomy.md`

```md
title:: Taxonomy, controlled tags
category:: meta
tags:: taxonomy, wiki, meta
summary:: Controlled tags and taxonomy for the wiki.
created:: [DATE]
updated:: [DATE]

# Tags taxonomy

## Rules

- Max 5 tags per page.
- Tags are lowercase, no space, hyphen only: `my-tag` not `MyTag` or `my tag`.
- Prefer global tags over specific tags: `my-tag` instead of `my-tag-subtag`.

## Canonical tags

| Tag | Usage |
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

### `wiki/[theme]/_index.md`

```md
title:: [Theme] — Index
category:: [theme]
tags:: index, [theme]
summary:: Index of pages for the [theme] theme.
created:: [DATE]
updated:: [DATE]

# [Theme] — Index

## Pages

_(To fill in during the ingest process)_

## Links

- [[wiki/_master-index]]
```

## Step 3 - User confirmation

Print:
- Detected themes and created elements
- Path to `wiki/_master-index.md`
- Next step: "Run `ingest my vault` to distill your notes into the wiki".

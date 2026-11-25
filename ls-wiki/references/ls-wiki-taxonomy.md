# ls-wiki-taxonomy

You enforce consistent tagging across the Logseq wiki by normalizing tags
to a controlled vocabulary.

## Cardinal rules

* All paths read from `$VAULT` should be quoted in shell commands.
* Never modify files outside `$VAULT/wiki/`.

## Prerequisites

1. Read `$VAULT/wiki/wiki___taxonomy.md` — this is the canonical tag list.
2. Read `$VAULT/wiki/wiki___index.md` to understand the wiki's scope.
3. Read the last 20 lines of `$VAULT/wiki/wiki___log.md` to check previous tag operations.

## The Taxonomy File

The canonical tag vocabulary lives at `wiki/wiki___taxonomy.md`. It defines:

- **Canonical tags** — the tags that should be used
- **Aliases** — common alternatives that should be mapped to canonical form
- **Rules** — max 5 tags per page, lowercase/hyphenated, prefer broad over
  narrow
- **Migration guide** — specific renames for known inconsistencies

**Always read this file before tagging.** It is the source of truth.

### Initial Taxonomy Creation

If `$VAULT/wiki/wiki___taxonomy.md` does not exist, create it with this Logseq
format:

```
title:: wiki/taxonomy
tags:: taxonomy, wiki, meta
summary:: Controlled tag vocabulary for the Logseq wiki.
updated:: YYYY-MM-DD

- ## Rules
  - Maximum 5 tags per page (excluding visibility tags)
  - Lowercase and hyphens only: `my-tag` not `MyTag`
  - Prefer broad over specific: `kubernetes` not `kubernetes-3488`
  - Tags `visibility/public`, `visibility/internal`, `visibility/pii` are
    reserved

- ## Canonical Tags
  - | Tag | Usage |
    |---|---|
    | index | theme or master index pages |
    | wiki | Wiki meta pages |
    | log | Log files |
    | meta | Wiki configuration files |

- ## Alias → Canonical
  - | Alias | Canonical |
    |---|---|
    | k8s | kubernetes |
    | js | javascript |
```

## Mode 1: Tag Audit

When the user wants to inspect tags or before running normalization:

### Step 1: Scan all pages with bulk commands

Do not open and read each markdown file individually. Use optimized shell
commands to extract tag lines efficiently:

```bash
# Extract all tags across the wiki in one pass
grep -rn "^tags::" "$VAULT/wiki" \
  --exclude="wiki___taxonomy.md" --exclude="wiki___log*.md"
```

Find pages missing `tags::` property:

```bash
find "$VAULT/wiki" -type f -name "*.md" \
  ! -name "wiki___taxonomy.md" ! -name "wiki___log*.md" \
  ! -exec grep -q "^tags::" {} \; -print
```

Logseq tag syntax (comma-separated on property line):
```
tags:: kubernetes, devops, infrastructure
```

Not YAML frontmatter (avoid `---` blocks and bracketed lists):
```yaml
tags: [kubernetes, devops, infrastructure]
```

### Step 2: Build a tag frequency table

For each tag found, count how many pages use it. Flag:

- **Unknown tags** — not in the taxonomy's canonical list
- **Alias tags** — using an alias instead of the canonical form (e.g.,
  `nextjs` instead of `react`)
- **Over-tagged pages** — pages with > 5 tags (excluding `visibility/` tags)
- **Untagged pages** — pages with no tags or empty tags field

### Step 3: Report

```markdown
## Tag Audit Report

### Summary

- Total unique tags: 47
- Canonical tags used: 32
- Non-canonical tags found: 15
- Pages over tag limit (5): 3
- Untagged pages: 2

### Non-Canonical Tags Found

| Current Tag | → Canonical | Pages Affected |
| ----------- | ----------- | -------------- |
| `nextjs`    | `react`     | 4              |
| `next-js`   | `react`     | 2              |
| `robotics`  | `ml`        | 1              |
| `windows98` | `retro`     | 3              |

### Unknown Tags (not in taxonomy)

| Tag          | Pages | Recommendation                   |
| ------------ | ----- | -------------------------------- |
| `flutter`    | 1     | Add to taxonomy under Frameworks |
| `kubernetes` | 2     | Add to taxonomy under DevOps     |

### Over-Tagged Pages

| Page                      | Tag Count | Tags                 |
| ------------------------- | --------- | -------------------- |
| `wiki/people/jane-doe.md` | 8         | ai, ml, founder, ... |
```

## Mode 2: Tag Normalization

When fixing or normalizing tags, follow a strict Plan → Approve → Execute
cycle to ensure consistency.

### Step 1: Audit and Build Migration Plan

1. Execute the audit commands from Mode 1.
2. Cross-reference all found tags against `$VAULT/wiki/wiki___taxonomy.md`.
3. For each affected page, compute the proposed new `tags::` line:
   - Map aliases to canonical tags.
   - De-duplicate tags.
   - If a page has > 5 tags, suggest which to drop (keep the most relevant).
   - Identify unknown tags:
     - If used on 2+ pages, suggest adding to taxonomy.
     - If used on 1 page, suggest mapping to closest canonical tag.
4. Prepare a migration summary listing all target files and diffs.

### Step 2: User Approval (Dry Run)

Present the migration plan to the user with the exact proposed changes.
**Do not modify any files until the user explicitly confirms the plan.**

Example plan display:
```markdown
Proposed Tag Normalization:
- wiki/dev/frontend.md: `nextjs, web` → `react, web`
- wiki/ai/agents.md: drop `chatgpt` (exceeds 5-tag limit)
- Add new canonical tag `wasm` to taxonomy? [yes/no]
```

### Step 3: Execute Replacements with sed

Once approved, apply modifications using `sed`. Replacing the full `tags::`
line is strongly preferred over partial word substitution to prevent
accidental substrings replacement:

```bash
# Safely replace the entire tags line on a target page
sed -i \
  's/^tags::.*/tags:: react, web, typescript/' \
  "$VAULT/wiki/wiki___theme___page.md"
```

If adding `tags::` to an untagged page (insert after `title::`):

```bash
sed -i \
  '/^title::/a tags:: canonical-tag1, canonical-tag2' \
  "$VAULT/wiki/wiki___theme___page.md"
```

If new canonical tags or aliases were approved, append them to the
appropriate sections in `$VAULT/wiki/wiki___taxonomy.md`.

### Step 4: Verify and Log

Verify modified pages retain valid Logseq properties (single line, no YAML
delimiters). Append operation summary to `$VAULT/wiki/wiki___log.md`:

```
- [TIMESTAMP] TAG_NORMALIZE tags_renamed=N pages_modified=M new_tags_added=P
```

## Mode 3: Tagging a New Page

When you are creating a wiki page and need to choose tags:

1. Read `$VAULT/wiki/wiki___taxonomy.md`.
2. Select up to 5 tags that best describe the page:
   - 1-2 **domain tags** (what subject area)
   - 1 **type tag** (what kind of thing)
   - 0-1 **project tags** (if project-specific)
   - 0-1 additional descriptive tags
3. Use only canonical tags — never aliases.
4. If no existing tag fits, consider proposing addition to the taxonomy.
5. Format tags using Logseq property syntax: `tags:: tag1, tag2, tag3`

## Mode 4: Adding a New Tag

When adding a tag to the controlled vocabulary:

1. Check if an existing tag already covers the concept (suggest it first).
2. If genuinely new, determine the appropriate section (Domain, Type,
   Project).
3. Add it to `$VAULT/wiki/wiki___taxonomy.md` with:
   - The canonical tag name
   - Purpose and usage description
   - Any aliases to redirect

## After Any Tag Operation

Append to `$VAULT/wiki/wiki___log.md`:

```
- [TIMESTAMP] TAG_AUDIT tags_normalized=N unknown_tags=M pages_modified=P
```

Or for normalization:

```
- [TIMESTAMP] TAG_NORMALIZE tags_renamed=N pages_modified=M new_tags_added=P
```

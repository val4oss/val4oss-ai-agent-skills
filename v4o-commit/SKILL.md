---
name: v4o-commit
description: Create or update commits according to the actual changes, following conventions.
metadata:
  author: val4oss
  version: '1.1.0'
---

# v4o-commit

Create commits according to conventions. Check the actual changes not already
committed or in git status.

## Cardinal rules

- Always author the commit as the user. Never sign a commit with the AI agent's
  name.
  - If all changes were made by the AI, co-author with the AI agent:
    `Co-authored-by: agent-name:version` in the commit footer.

      ```
      Co-authored-by: Claude:Sonnet-5.5
      ```

  - If the user interacted with the changes provided by the AI, add the assisted-by
    footer to the commit:
  
      ```
      Assisted-by: Claude:Sonnet-5.5
      ```
  
  - If the AI agent hasn't been used, don't add any footer.
- If the previous commit can be used, amend it.
- Don't print anything else; no noise.
- Never guess; always ask if information is missing.

## Conventions

- Commits are always structured as follows:

  ```
  <type>[optional scope]: <description>

  [optional body]

  [optional footer(s)]
  ```

- Commit title `<type>[optional scope]: <description>`:
  - Must not exceed 50 characters.
  - `description`: letters only, no symbols.
  - `type`: see the [Types](#types) section for the list.
- `optional body`:
  - Lines never exceed 72 characters.
  - Never answer `why?`, but give the `what`: a short explanation of what it
    changes, never the reason or the issue.

### Types

- `fix`: A commit that patches a bug in the codebase.
- `feat`: A commit that introduces a new feature to the codebase.
- **BREAKING CHANGE**: A commit that has a footer `BREAKING CHANGE:`, or appends
  a `!` after the type/scope, introduces a breaking API change. A BREAKING CHANGE
  can be part of commits of any type.
- `docs`: Documentation-only changes
- `style`: Changes that do not affect the meaning of the code (white-space, 
  formatting, etc.)
- `refactor`: A code change that neither fixes a bug nor adds a feature
- `perf`: A code change that improves performance
- `test`: Adding missing tests or correcting existing tests
- `build`: Changes that affect the build system or external dependencies
- `ci`: Changes to CI configuration files and scripts
- `chore`: Other changes that don't modify src or test files
- `revert`: Reverts a previous commit

## Examples

### Commit message with description and breaking change footer

```
feat: allow provided config to extend others

BREAKING CHANGE: `extends` key in config file is now used for extending
other config files
```

### Commit message with ! to draw attention to breaking change

```
feat!: send mail to customer when product shipped
```

### Commit message with scope and ! to draw attention to breaking change

```
feat(api)!: send mail when a product is shipped
```

### Commit message with both ! and BREAKING CHANGE footer

```
feat!: drop support for Node 6

BREAKING CHANGE: use JavaScript features not available in Node 6.
```

### Commit message with no body

```
docs: correct spelling of CHANGELOG
```

### Commit message with scope

```
feat(lang): add Polish language
```

### Commit message with multi-paragraph body and multiple footers

```
fix: prevent racing of requests

Introduce a request id and a reference to latest request. Dismiss
incoming responses other than from latest request.

Remove timeouts which were used to mitigate the racing issue but are
obsolete now.

Reviewed-by: Z
Refs: #123
```

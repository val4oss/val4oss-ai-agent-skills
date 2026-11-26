# val4oss-ai-agent-skills

Personal AI agent skills

## Release

Call `./release.sh` to release all or one skill sources.

## Index

* [logseq-wiki](./ls-wiki)
  * Creates and manages a wiki knowledge base using Logseq architecture.
  * Setting up the wiki based on the VAULT:

    ```bash
    /ls-wiki set up the wiki from the vault in path/to/vault
    /ls-wiki ingest sources
    /ls-wiki refactor tags
    /ls-wiki web search all infos on the systemd-oomd project
    /ls-wiki query what do we know about systemd-oomd
    ```
* [packaging](./packaging)
  * Manage RPM packaging source tree, resolves build failures, and creates,
    manages, backports, or resolves conflicted patches.
* [rust-guide](./rust-guide)
  * Rules for writing rust code
  * Cloned from [leonardomso/rust-skills](https://github.com/leonardomso/rust-skills)
* [shell-scripting](./shell-scripting)
  * Expert in Shell scripting with deep knowledge of shell programming and
    Linux system.
* [v4o-commit](./v4o-commit)
  * Create or update commits according to the actual changes, following
    conventions.

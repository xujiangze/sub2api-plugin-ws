# Repository Contribution Guide

## Primary branch

- `xjz-master` is the canonical primary branch for this repository.
- Start new work from `xjz-master` and merge all features, fixes, documentation, and maintenance changes into `xjz-master`.
- Do not use `feat/admin-usage-gws` as the long-term integration target.
- Create release tags from the finalized commit on `xjz-master`.

## Local-only files

Do not commit local metadata, investigation artifacts, session files, or generated packages:

- `.DS_Store`
- `.h2probe/`
- `.zcode/`
- `dist/`

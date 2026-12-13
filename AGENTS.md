# Instructions for coding agents

This repository is a Zensical static site: Markdown in `docs/`, config in
`zensical.toml`, Python tooling via `uv`, served from S3 + CloudFront. The
infrastructure request and publisher are declared in `.jaws/project.hcl` for JAWS Core. Read
[CONTRIBUTING.md](CONTRIBUTING.md) for the full workflow. The rules below are the ones you MUST follow.

## Never push to `main`

All changes go through a pull request from a branch. The branch ruleset rejects direct
pushes. Do not attempt to bypass it.

## Commits are one line

Every commit message is a single Conventional Commits header:

```
type(scope)?: subject
```

- Types: `feat`, `fix`, `docs`, `chore`, `refactor`, `ci`, `build`, `perf`, `style`,
  `test`, `revert`. Breaking changes use `!` after the type or scope.
- Max 100 characters.
- **No body.** The only allowed content after the header is a blank line followed by
  `Co-authored-by: Name <email>` trailers. Anything else fails commitlint in CI.
- Put explanations in the PR description, never in the commit.

Example of the only acceptable multi-line form:

```
docs(theory): add modes page

Co-authored-by: Claude <noreply@anthropic.com>
```

## Open PRs with a typed template

Use `gh pr create` with the template matching the change type:

```sh
gh pr create --template feat.md      # new content or capability
gh pr create --template fix.md       # bug fix (has bug / cause / repro sections)
gh pr create --template docs.md      # documentation and site content
gh pr create --template chore.md     # maintenance, dependencies
gh pr create --template refactor.md  # restructuring with no visible change
gh pr create --template ci.md        # workflows and automation
```

- Fill in **every** section of the template. Do not leave placeholders or delete
  sections.
- The PR title must be a valid conventional commit header of the same type as the
  template. It becomes the squash commit message.
- Before opening the PR, run `uv run zensical build --strict` and report the result in
  "How it was verified".

## Content conventions

- One idea per page. Link to related pages instead of repeating them.
- New pages must be added to `nav` in `zensical.toml`.
- Images go in `docs/assets/images/`.
- Chord and scale diagrams are `chord` and `fretboard` fenced blocks, never ASCII art or
  images. See "Diagrams" in [CONTRIBUTING.md](CONTRIBUTING.md).
- Do not edit `CHANGELOG.md`, `version.txt`, or the version in `pyproject.toml`.
  Release Please owns them.

## Infrastructure rules

- **There is no Terraform in this repository.** `.jaws/project.hcl` requests the managed
  public static site and names its publishing deployment. The owner platform protects
  the live bucket, distribution, hostname, certificate and publishing history.
- **Do not apply or publish locally.** The protected `prod` publishing workflow uses
  an exact Hub commit. For the existing `v0.5.2` build, its `check-only` dispatch
  verifies the live managed binding without changing content.
- The pull-request Core contract check uses the non-production owner fixture.
- List owner-only credential, environment and DNS steps in the pull request.

## Local commands

```sh
uv sync
uv run zensical serve
uv run zensical build --strict
npx commitlint --from main        # lint your branch's commits before pushing
```

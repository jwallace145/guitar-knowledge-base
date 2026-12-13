# Guitar Knowledge Base publishing

The `guitar-knowledge-base` deployment publishes the tagged Zensical
`site/`. The managed `web` resource stays in `prod`. The platform owner
controls the destination and existing ownership record.

Keep [project.hcl](project.hcl) as the only Core declaration. The workflow
reads its committed bytes at the caller revision and uploads one flat
`project.hcl` in the separate `project` artifact. Older tags need only
supply the build. Keep configuration and links out of the build directory.
Run `bash .jaws/test-project.sh` from a clean checkout to test packaging,
the former root layout and rejection of conflicting declarations.

The PR fixture is for offline validation only. Production uses the
protected owner configuration. Run from the repository root with Core v0.24.0.

```sh
jaws core validate --platform .jaws/fixtures/guitar-site-contract.hcl --project .jaws/project.hcl
```

The [release workflow](../.github/workflows/release-please.yml) retains
the protected publisher. Read-only verification uses `check-only` and
`v0.5.2`. Other releases need their own reviewed plan. Check additions,
replacements and removals against the last verified ownership record.

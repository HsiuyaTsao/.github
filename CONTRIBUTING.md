# Contributing

These rules apply to every `HsiuyaTsao` repo unless that repo says otherwise.

## Before you start

- Bug or small fix: open a PR directly.
- New feature or breaking change: open an issue first, so we agree on the shape before you build it.

## Pull request flow

1. Branch from `main`.
2. Keep the change scoped: one topic per PR.
3. Make sure CI is green and the README still tells the truth.
4. PRs are squash-merged, so the PR title becomes the commit message on `main`.
5. Write the PR title as a [Conventional Commit](https://www.conventionalcommits.org/en/v1.0.0/), for example `feat: add dark mode` or `fix: keep the session after reload`.

## Style

- Match the surrounding code and structure.
- Write a README by the rules in [README.md](README.md) and check it with `python3 scripts/ste-lint.py README.md`.

## Questions

Open an issue.

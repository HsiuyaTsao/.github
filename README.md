# .github

README template, default community health files and shared workflows for `HsiuyaTsao` projects. The rules come from [zyx1121/.github](https://github.com/zyx1121/.github), cut down to what these projects use.

## Shared workflows

| Workflow | Does |
|----------|------|
| [test-python.yml](.github/workflows/test-python.yml) | Install requirements and run a test command |
| [build-image.yml](.github/workflows/build-image.yml) | Build a Docker image and push nothing. Needs only `contents: read` |
| [publish-image.yml](.github/workflows/publish-image.yml) | Build a Docker image and push it to ghcr.io. The caller grants `packages: write` |

A repo calls one with a `uses:` line:

```yaml
jobs:
  test:
    uses: HsiuyaTsao/.github/.github/workflows/test-python.yml@main
    with:
      requirements: requirements-dev.txt
```

Try a change on a branch first: point one caller at `@<branch>`, then merge. A job that only one repo needs stays in that repo.

### Self-hosted runners

All 3 workflows take a `runner-labels` input, a JSON array for `runs-on` (default `["ubuntu-latest"]`). My private repos pass `'["self-hosted","carrel"]'` and run on a runner VM in Carrel, which does not use the GitHub-hosted minutes.

A self-hosted runner executes whatever code the workflow runs, and its user can use Docker. So use it only for private repos where I am the only one who pushes. Before a repo goes public, remove its runner and set its jobs back to `ubuntu-latest`.

## README

Every project uses [templates/README.md](templates/README.md). [templates/blocks.md](templates/blocks.md) has the Quick start for each project type: `service`, `web` and `research`.

The page has two readers:

| Part | Reader | Sections |
|------|--------|----------|
| Header | both | name, one line, badges |
| Human half | people who browse GitHub | demo, pitch, Features, Quick start, Usage, Configuration, How it works |
| Agent half | coding agents and LLM tools | For AI agents (a fixed list of labeled facts), Development, License |

- Each section answers one question. Delete a section that has nothing to say.
- The line under the name says what the project is and what you get, in 15 words or fewer.
- Quick start is copy-paste and ends with what you should see.
- Show the real thing: a screenshot or real terminal output. Never show a mockup.
- No table of contents, Contributing boilerplate or acknowledgments. [CONTRIBUTING.md](CONTRIBUTING.md) covers every project.
- In "For AI agents", keep every label and its order. Write `none` instead of deleting a label. `verify` is a command whose output proves the project works. `secrets` says what is secret and where it lives, never the value.
- The rules for changing the code go in the repo's `AGENTS.md`.
- Badges: 4 or fewer, `style=flat-square`. Dynamic shields badges do not work on private repos, so a private repo has no badges.

### Sentences

The English follows [ASD-STE100](https://www.asd-ste100.org/) (Simplified Technical English).

- One instruction per sentence. Instructions: 20 words or fewer. Descriptions: 25 words or fewer.
- Active voice and simple tenses.
- One name for one thing. Do not rotate synonyms.
- Numbers instead of adjectives: `7 MB`, not `tiny`.
- No semicolons, em dashes or middle dots. Write two sentences, or use a comma, a colon or parentheses.
- Paragraphs: one topic, 6 sentences or fewer.

Check a README before you commit it:

```sh
python3 scripts/ste-lint.py README.md
```

`scripts/ste-lint.py` is a copy of the script in [asd-ste100-skill](https://github.com/danyuchn/asd-ste100-skill) (MIT), taken from zyx1121/.github. This copy has 3 fixes:

- A sentence that wraps onto the next line counts as one sentence.
- A longer code fence can hold a shorter one.
- Columns count the inline code that the rules skip.

## Repo settings

Apply these when you create a repo:

```sh
gh api -X PATCH repos/HsiuyaTsao/{repo} -F allow_squash_merge=true -F allow_merge_commit=false \
  -F allow_rebase_merge=false -F delete_branch_on_merge=true -F has_wiki=false -F has_projects=false
```

- Merge: squash only, and GitHub deletes the branch after the merge.
- Wiki and Projects: off.
- Description: the one line from the README, in English.
- Website: a live site only. Leave it empty when there is none.

## Health files

Defaults for every `HsiuyaTsao` repo that has no file of its own:

| File | Covers |
|------|--------|
| [CONTRIBUTING.md](CONTRIBUTING.md) | How changes get proposed and merged |
| [SECURITY.md](SECURITY.md) | How to report a vulnerability |
| [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) | Ground rules |
| [.github/ISSUE_TEMPLATE/](.github/ISSUE_TEMPLATE/), [PULL_REQUEST_TEMPLATE.md](PULL_REQUEST_TEMPLATE.md) | Issue forms and the PR template |

The repo is public and holds no secret, hostname or tenant name.

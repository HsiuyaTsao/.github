# .github

Shared GitHub Actions workflows and default community health files for `HsiuyaTsao` repositories.

This repository is public because GitHub only applies default issue and PR templates from a public `.github` repository. It holds no secrets, hostnames or credentials: deploy targets and tenants are inputs from each calling repository.

## Reusable workflows

| Workflow | Does |
|----------|------|
| `test-python.yml` | Install requirements and run a test command |
| `build-image.yml` | Build a Docker image; push to ghcr.io when `push: true` |

Call one from a repository:

```yaml
jobs:
  test:
    uses: HsiuyaTsao/.github/.github/workflows/test-python.yml@main
    with:
      requirements: requirements.txt requirements-dev.txt
```

Try a change on a branch first: point one caller at `@<branch>`, then merge.

## Not shared

Each repository keeps its own jobs for anything project specific, such as the sharded backend tests and the Node jobs in `winlab-elearning`.

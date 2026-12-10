# Blocks by project type

[README.md](README.md) is the same for every project. What changes by type is the badge set, Quick start, Usage and the Interfaces line in "For AI agents". Pick one block and paste it over those parts.

## service

Self-hosted systems that run as containers.

Badges: CI, `[![Image](https://img.shields.io/badge/ghcr.io-HsiuyaTsao%2F{repo}-111111?style=flat-square&logo=docker&logoColor=white)](https://github.com/HsiuyaTsao/{repo}/pkgs/container/{repo})`, License.

````markdown
## Quick start

```sh
curl -fsSLO https://raw.githubusercontent.com/HsiuyaTsao/{repo}/main/compose.yaml
curl -fsSL -o .env https://raw.githubusercontent.com/HsiuyaTsao/{repo}/main/.env.example
docker compose up -d
```

{What started, from `ghcr.io/HsiuyaTsao/{repo}`, on which port.}

> [!IMPORTANT]
> {The one thing to do before exposing it, e.g. ports bind to 127.0.0.1, put TLS in front.}
````

The deploy surface every service ships, so this block stays true:

- One image, `ghcr.io/HsiuyaTsao/{repo}`, for every role. One entry point selects the role.
- `compose.yaml` at the root with the service, its database if any, and one-shot jobs such as migrations gated with `service_completed_successfully`. Ports bind to 127.0.0.1.
- `.env.example` with every key.
- CI: typecheck, lint, test, then build the image and smoke-test a real `docker compose up`.
- Release: each push to main publishes `:sha-<commit>` and `:main`. A `v*` tag publishes the SemVer tags and `:latest`, for amd64 and arm64.

A host that runs containers itself or a desktop installer is the exception: Quick start says what to install instead.

## web

Websites and web apps.

Badges: CI, `[![Live](https://img.shields.io/badge/live-{domain}-000000?style=flat-square)](https://{domain})`, License.

````markdown
{Screenshot of the real page, light and dark if it has both.}

## Quick start

Open [{domain}](https://{domain}).

To run it locally:

```sh
bun install && cp .env.example .env && bun dev
```
````

## research

Papers, theses and experiments.

Badges: none, or a paper link (`[![Paper](https://img.shields.io/badge/paper-PDF-b31b1b?style=flat-square)]({url})`).

````markdown
{The one figure or result that matters, with a one-line caption.}

## Reproduce

```sh
{setup}
{the command that regenerates the result}
```

{Hardware it needs and how long it takes.}

## Cite

```bibtex
{bibtex}
```
````

In "For AI agents", Type is `research`, Interfaces is usually `none`, and Verify is the reproduce command.

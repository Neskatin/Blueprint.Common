# Blueprint.Common

[![PR Validation](https://github.com/Neskatin/Blueprint.Common/actions/workflows/pr.yml/badge.svg)](https://github.com/Neskatin/Blueprint.Common/actions/workflows/pr.yml)
[![Nightly](https://github.com/Neskatin/Blueprint.Common/actions/workflows/nightly.yml/badge.svg)](https://github.com/Neskatin/Blueprint.Common/actions/workflows/nightly.yml)
[![Deployment](https://github.com/Neskatin/Blueprint.Common/actions/workflows/deployment.yml/badge.svg)](https://github.com/Neskatin/Blueprint.Common/actions/workflows/deployment.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Blueprint/Boilerplate for general projects.

<!-- blueprint:start -->
## Using this template

This repository is a GitHub template for projects without a dedicated template,
independent of language and framework. For .NET projects, use
[Blueprint.Dotnet](https://github.com/Neskatin/Blueprint.Dotnet) instead.

### What's included

| Area                 | What you get                                                                                        |
|----------------------|-----------------------------------------------------------------------------------------------------|
| Dotfiles             | `.editorconfig`, `.gitattributes`, `.gitignore`, and `.dockerignore`                                |
| Commands             | `Makefile` with standard targets to fill in for your stack                                          |
| CI/CD                | PR and nightly validation with `make check`, version tags on `main`                                 |
| Versioning           | GitVersion (ContinuousDelivery) with `+semver:` commit message bumps                                |
| Dependency updates   | Renovate configuration for all package managers it detects                                          |
| AI agents            | `AGENTS.md`, referenced by `CLAUDE.md` and `GEMINI.md`                                              |
| Collaboration        | Issue templates, PR template, contributing guide, changelog                                         |

### Create a new project

1. Click **Use this template** on [GitHub](https://github.com/Neskatin/Blueprint.Common) and create your repository.
2. Clone the new repository, create a branch, and run the setup script from its root:

   ```bash
   git switch -c setup
   ./setup.sh
   ```

   The script asks for a few values and suggests defaults from the git remote
   and the folder name. To run it without prompts:

   ```bash
   ./setup.sh --name my-project --description "My project" --yes
   ```

   Run `./setup.sh --help` for all options. Execute the script, do not `source` it.

3. Review the changes, commit and push, then open a pull request:

   ```bash
   git status && git diff
   git add -A && git commit -m "Initialize my-project from Blueprint.Common" && git push -u origin HEAD
   ```

### What `setup.sh` does

- Replaces the template name, repository URL, and description in all files
- Updates the copyright year in `LICENSE`
- Enables the GitHub workflows by renaming `.github/workflows/*.yml.disabled` to `*.yml`
  (GitHub ignores the disabled files, so nothing runs before setup)
- Removes this section from the README
- Deletes itself (keep it with `--keep-script`)

Requirements: `bash`, `perl`, and `git`.

### After setup

- Fill in the `Makefile` targets. Until then they only print a notice and succeed,
  so a green `make check` does not verify anything yet.
- Add the toolchain setup (e.g. `actions/setup-node`) to `pr.yml` and `nightly.yml`.
- Install the [Mend Renovate GitHub App](https://github.com/apps/renovate) for your repository.
- Protect `main` and require the **PR Validation** checks.
- Extend `AGENTS.md` with the conventions of your project.
<!-- blueprint:end -->

## Getting started

```bash
make restore   # install dependencies
make build     # build the project
make test      # run all tests
```

Before you open a pull request, run all checks at once:

```bash
make check     # restore, lint, build, test
```

Run `make help` to list all targets.

## CI/CD

| Workflow                                                | Trigger                              | What it does                             |
|---------------------------------------------------------|--------------------------------------|------------------------------------------|
| [PR Validation](.github/workflows/pr.yml.disabled)      | Pull requests to `main`, manual      | Runs `make check`                        |
| [Nightly](.github/workflows/nightly.yml.disabled)       | Daily at 02:00 UTC on `main`, manual | Runs `make check`                        |
| [Deployment](.github/workflows/deployment.yml.disabled) | Push to `main` (except docs), manual | Version, tag `v<version>` and `latest`   |

Deployment uses the reusable workflows from
[Neskatin/Workflows](https://github.com/Neskatin/Workflows). Tagging runs in the GitHub
Environment `Blueprint.Common`. Add protection rules there if releases need an approval.

## Versioning

Versions are calculated by [GitVersion](https://gitversion.net) from git history and
`v`-prefixed tags. By default, each release increments the patch version. To bump a
different part, add one of these to a commit message (the
[pull request template](.github/pull_request_template.md) has a block for it):

```text
+semver: major
+semver: minor
+semver: patch
```

Run `make version` to see the version for the current commit (needs the
[.NET SDK](https://dotnet.microsoft.com/download), because GitVersion is a .NET tool).

## Dependency updates

[Renovate](https://docs.renovatebot.com) opens pull requests for outdated dependencies
once a month. Minor and patch updates are grouped, major updates get their own pull
request. Security updates ignore the schedule. Nothing is merged automatically.

## AI coding agents

`AGENTS.md` contains the rules for security and pull requests.
`CLAUDE.md` and `GEMINI.md` reference it, so all agents follow the same rules.
Update `AGENTS.md` when your project's conventions change.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Record notable changes in
[CHANGELOG.md](CHANGELOG.md).

## License

This project is licensed under the [MIT License](LICENSE).

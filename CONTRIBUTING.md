# Contributing to MossClientUI

Thank you for contributing to MossClientUI. Code comments, README files,
repository metadata, commit messages, pull request titles and descriptions, tag
annotations, and release notes are written in English.

## Code of Conduct

Everyone taking part in this project is expected to follow the
[Code of Conduct](CODE_OF_CONDUCT.md).

## Trademarks

Contributions are welcome, but the Mosavi name, logo, and icons are not
licensed for reuse. See [TRADEMARKS.md](TRADEMARKS.md) before publishing a
fork.

## Commit Messages

Use the Conventional Commits format:

```text
<type>(<optional-scope>): <imperative summary>
```

Allowed types:

- `feat`: a new user-visible capability
- `fix`: a bug fix
- `refactor`: a code change without a behavior change
- `test`: test additions or corrections
- `docs`: documentation-only changes
- `build`: package or build-system changes
- `ci`: continuous-integration changes
- `chore`: repository maintenance
- `perf`: a performance improvement

Requirements:

- Write the subject and body in English.
- Keep the subject at 72 characters or fewer.
- Use an imperative summary and do not end it with a period.
- Use `!` before `:` for a breaking change and explain the impact in the body.
- Keep each commit focused on one logical change.

## Pull Requests

Pull request titles follow the same Conventional Commits format because the
title becomes the commit subject when the pull request is squash-merged.

Every pull request must:

- use an English title and description;
- complete every section in the pull request template;
- explain what changed and why;
- list the validation that was performed;
- identify breaking changes explicitly, or state `None.`;
- update documentation and tests when behavior changes;
- disclose new dependencies or third-party source material.

## Validation

Before requesting review, run:

```bash
xcodebuild build \
  -scheme MossClientUI \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO

xcodebuild test \
  -scheme MossClientUI \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGNING_ALLOWED=NO
```

Visual appearance, permissions, playback, and Mac sharing must also be checked
in a host application; describe those checks in the pull request.

If a check was not run, explain why in the pull request's `Testing` section.

## Merge Policy

- Changes to `main` must be made through a pull request.
- Required checks and review discussions must be resolved before merging.
- Pull requests are squash-merged to keep a linear repository history.
- Force pushes and direct commits to `main` are not allowed.

## Releases

- Use semantic version tags without a `v` prefix, for example `0.2.0`.
- Create annotated tags only from a commit on `main` after validation passes.
- Write tag annotations and release notes in English.
- Published tags must not be moved or deleted.

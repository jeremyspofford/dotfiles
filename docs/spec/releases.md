# CI and releases

- **R-1** GitHub Actions runs CI. release-please prepares releases.
- **R-2** SemVer, starting at 0.0.1.
- **R-3** 1.0.0 happens only when the owner declares production-ready. release-please must
  never be able to propose 1.0.0 on its own.

## Builder choice: how R-3 is enforced

Two independent controls apply:

1. release-please is configured so that a breaking change below 1.0.0 bumps the minor version.
2. A guard runs in CI, where it checks the configuration and the PR text. It runs again on
   `main` before release-please may propose anything, where it dry-runs release-please and
   fails unless the version it would propose is below 1.0.0.

When the owner declares production-ready, a PR that removes the guard carries that declaration.

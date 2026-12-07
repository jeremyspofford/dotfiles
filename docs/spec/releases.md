# CI and releases

- **R-1** GitHub Actions runs CI. release-please prepares releases.
- **R-2** SemVer, starting at 0.0.1.
- **R-3** 1.0.0 happens only when the owner declares production-ready. release-please must
  never be able to propose 1.0.0 on its own.

R-3 is met by two independent controls:

1. release-please is configured so that a breaking change below 1.0.0 bumps the minor version.
2. A guard runs in CI and before release-please on `main`. It fails on any configured version,
   or `Release-As` commit footer, of 1.0.0 or higher.

To go to 1.0.0, the owner asks for a PR that removes the guard.

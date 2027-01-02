# Repository workflow

- Develop features and fixes without assigning a new version.
- Use an isolated topic branch and draft PR before in-game testing. Never push
  directly to the default branch for feature or fix work. Require passing CI,
  independent review and explicit owner acceptance in game of the exact head
  before readiness or approval. New commits reset review and acceptance.
  Only the owner authorizes merge. Workflow-only PRs require owner review
  instead of gameplay testing.
- Follow `DEVELOPMENT.md` for local checks, in-game testing, and release gates.
- Keep the TOC version at the last established version during development and
  in-game testing. Identify test builds by Git commit and record uncommitted
  changes, if any.
- Keep source, tests, documentation, and required addon assets in Git. Exclude
  build archives, deployment backups, and local dependencies.
- Add focused regression tests for behavior changes and record verification
  results honestly. Distinguish local tests from in-game confirmation.
- Deployment for in-game testing is separate from creating a release. Deploy
  when requested, with a backup of the target addon directory; do not infer
  deployment authorization from a request to implement a feature.
- Only assign a new version, create release archives or tags, or publish after
  the user accepts in-game results and requests release preparation or publishing
  as applicable. Do not automatically publish when preparing a release.
- Keep changes surgical, preserve existing patterns, and do not log secrets.
- Pushing a `v*` tag publishes through `.github/workflows/ci-release.yml`.
  Push only the requested tag after explicit publication authorization.
- Publishing always pushes `master` too: push `master`, then the tag, then
  push `master` again with the publication record. Released versions must
  live on `master` on GitHub.
- Keep current work in `DEVELOPMENT.md` and completed release records in
  `docs/development-history.md`.
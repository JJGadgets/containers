# ADR-0002: Track the npm latest dist-tag for deepseek-harness even though all published versions are prereleases

## Status

Accepted

## Date

2026-12-22

## Context

Repository convention is that each app's `ci/latest.sh` resolves the newest version per channel at build time (for example mindwtr-mcp queries the npm registry's `latest` dist-tag). DeepSeek Harness (DSH) is published to npm as `@deepseek-ai/dsh`, but it has never published a non-prerelease version: every published version is an `-rc` or `-alpha` build, and the `latest` dist-tag points at an rc.

The question is whether the `deepseek-harness` "stable" channel should follow that dist-tag (accepting that "stable" tracks an rc) or hardcode a known-good version and require manual bumps.

## Decision Drivers

- Follow the repo's established per-channel version-resolution convention.
- Keep the image current with DSH releases without manual maintenance.
- Accept and document the residual risk of running prerelease software.
- Immutability is already provided by digest-pinned built images and per-version tags.

## Considered Options

- A: `ci/latest.sh` queries the npm `latest` dist-tag per build (repo convention).
- B: Hardcode a specific version; Renovate/manual bumps to update.
- C: Track a dedicated `rc`/`beta` channel and leave `stable` empty (misleading: there is no non-prerelease upstream to track).

## Decision

We will resolve the version in `ci/latest.sh` from the npm registry's `latest` dist-tag for `@deepseek-ai/dsh` at build time, and accept that the stable channel currently tracks an `-rc` version. This is documented as an accepted limitation until upstream publishes a genuine stable release.

## Rationale

Hardcoding a version would add a manual bump step on DSH's roughly weekly release cadence with no immutability benefit: images built by this repo are already immutable via digest pins and per-version tags, so the version string in `ci/latest.sh` does not confer reproducibility that the digest pins do not already provide. Option C would misrepresent the channel structure since upstream has no stable line to point at.

## Consequences

Positive:
- Zero manual version maintenance; builds always pick up the newest published DSH.
- Consistent with every other app's `ci/latest.sh` pattern.

Negative:
- The "stable" tag can contain `-rc` software; prerelease bugs may reach the cluster.
- Version jumps can be larger and less predictable than a pinned channel would allow.

Neutral or operational:
- If DSH publishes a true stable release, the dist-tag naturally starts pointing at it and no change is needed here.
- Risk is mitigated deployment-side: rollout remains digest-pinned in Biohazard, so a bad rc can be rolled back by pinning the previous digest.

## Alternatives Considered

### Option A: npm latest dist-tag (chosen)

Zero maintenance, conventional. Accepted with the documented risk that "stable" tracks an rc today.

### Option B: Hardcoded version pin

More predictable version progression, but requires manual/Renovate bumps against a weekly-cadence upstream and adds no immutability the digest-pinned output images do not already provide. Rejected as maintenance overhead without a corresponding benefit.

### Option C: Dedicated rc channel with empty stable

Channel structure would mirror gotosocial-rc style, but there is no upstream stable line to occupy the stable channel, so it adds structure without value. Rejected.

## Follow-Ups

- Implementation lives in `apps/deepseek-harness/ci/latest.sh` (later phase).
- Related ADRs: ADR-0001.

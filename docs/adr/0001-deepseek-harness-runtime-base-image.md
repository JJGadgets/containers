# ADR-0001: Use a digest-pinned node:trixie-slim base for deepseek-harness instead of distroless

## Status

Accepted

## Date

2026-12-22

## Context

The repository builds opinionated container images, and its preferred style is distroless base images (for example `gcr.io/distroless/nodejs24-debian13:nonroot` in `apps/mindwtr-mcp`). The new `deepseek-harness` image will run DeepSeek Harness (DSH) in server mode (`dsh --profile web`, headless) for a homelab Kubernetes cluster.

DSH's web profile is not a plain Node.js server: it runs the agent via a PTC node runtime and provides a terminal backed by `dsh-terminal-bash`. Both require a POSIX shell, bash, and coreutils at runtime. The distroless nodejs24 image deliberately ships no shell or core utilities, so a distroless runtime cannot execute DSH's terminal feature or the agent tooling that shells out.

## Decision Drivers

- Functional requirement: DSH's terminal and agent tools need bash/POSIX shell and coreutils.
- Consistency with repository conventions (distroless where possible, digest pins, multi-stage builds).
- Supply-chain security: minimal image contents, pinned digests, non-root user.

## Considered Options

- A: Distroless `nodejs24` runtime (repo-preferred style, as in mindwtr-mcp).
- B: Digest-pinned `node:24.x-trixie-slim`, multi-stage build, non-root user.
- C: Status quo / no dedicated image (rejected as out of scope: DSH needs its own app directory like every other app in this repo).

## Decision

We will build `deepseek-harness` multi-stage on a digest-pinned `node:24.x-trixie-slim` base (Node 24.x line), running as a non-root user, rather than on distroless nodejs24.

## Rationale

Distroless cannot satisfy the functional requirement: DSH's web profile needs bash/coreutils for its terminal and agent execution paths, and distroless nodejs24 has none. `node:trixie-slim` provides them with a far smaller footprint than a full Debian image, and the repository's other security conventions (digest pins, multi-stage, non-root, CI-generated SBOM/provenance) still apply.

Node 24.x was chosen over 26.x because 24 is the LTS line, matches the runtime bundled with DSH Desktop, and satisfies DSH's declared engine range (`^24.22.3 || >=26.13.1`).

## Consequences

Positive:
- DSH web profile functions fully, including terminal-backed agent sessions.
- Image stays slim relative to full-Debian bases; digest pinning and CI supply-chain controls are preserved.

Negative:
- Larger attack surface than distroless (shell + coreutils present). This is an accepted tradeoff: a shell is precisely what the product requires, and the container is only reachable behind Authentik/OIDC or IP allowlisting (deployment-side requirement, not an image concern).

Neutral or operational:
- Renovate continues to bump the base image digest like every other app.
- Deviates from the repo's stated distroless preference for this one app; future contributors should read this ADR before "fixing" it back to distroless.

## Alternatives Considered

### Option A: Distroless nodejs24

Smallest attack surface and consistent with the repo's distroless convention, which makes it the natural default. Rejected because DSH's terminal/agent runtime requires bash and coreutils, which distroless nodejs24 does not provide; running it would mean silently disabling or breaking core functionality.

### Option B: node:trixie-slim (chosen)

Full POSIX userland at a modest size cost. Satisfies the functional requirement while keeping digest pinning, multi-stage builds, and non-root execution.

## Follow-Ups

- Implementation lives in `apps/deepseek-harness/` (later phase); tracking lives outside this ADR.
- Related ADRs: ADR-0003 (entrypoint script needs the shell/coreutils provided by this base).

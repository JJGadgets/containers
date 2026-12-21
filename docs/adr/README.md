# Architecture Decision Records

This directory records architecturally significant decisions for the container images in this repository.

ADRs are numbered sequentially (`NNNN-slug.md`) and are **immutable once Accepted or Rejected**. To change a decision, write a new follow-up ADR that references the one it supersedes, amends, or replaces. Statuses used: `Proposed`, `Accepted`, `Rejected`, `Deprecated`, `Superseded by ADR-NNNN`.

ADRs are only written for decisions that are hard to reverse, cross-cutting, security- or operations-relevant, or likely to be questioned later. Routine implementation details follow repository conventions instead.

## Index

| ADR | Title | Status | Date |
|---|---|---|---|
| [0001](0001-deepseek-harness-runtime-base-image.md) | Use a digest-pinned node:trixie-slim base for deepseek-harness instead of distroless | Accepted | 2026-12-22 |
| [0002](0002-deepseek-harness-version-channel-policy.md) | Track the npm latest dist-tag for deepseek-harness even though all published versions are prereleases | Accepted | 2026-12-22 |
| [0003](0003-deepseek-harness-entrypoint-bind-address.md) | Use an entrypoint script in deepseek-harness to resolve the concrete bind address | Accepted (amended by [0004](0004-deepseek-harness-init-system.md)) | 2026-12-22 |
| [0004](0004-deepseek-harness-init-system.md) | Run deepseek-harness under catatonit as PID 1 | Accepted | 2026-12-22 |
| [0005](0005-deepseek-harness-telemetry-hardening.md) | Force-disable all DSH telemetry and remove DeepSeek exfiltration components from deepseek-harness | Accepted | 2026-12-22 |

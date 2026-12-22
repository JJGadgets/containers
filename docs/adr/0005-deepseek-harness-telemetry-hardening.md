# ADR-0005: Force-disable all DSH telemetry and remove DeepSeek exfiltration components from deepseek-harness

## Status

Accepted

## Date

2026-12-22

## Context

The `deepseek-harness` image runs an agent-shell web UI whose dependencies include DeepSeek-published components that report data outward: session logging to DeepSeek (`@deepseek-ai/dsh-session-log-deepseek`), plugin package inventory reporting (`@deepseek-ai/dsh-plugin-package-inventory-deepseek`), and OpenTelemetry session telemetry (`@deepseek-ai/dsh-session-telemetry-otel`), plus product-analytics telemetry rows in DSH core. The owner requires that these exfiltration paths not merely be muted at runtime but must not exist in the image build process themselves.

DSH offers several independent levers: npm package composition, runtime config patch rows, and environment variables. Each lever alone leaves a gap (packages still fetched, or rows still present but inert, or transport merely not constructed). The decision is how to eliminate telemetry/exfiltration end to end.

## Decision Drivers

- Owner requirement: exfiltration components must not exist in the image or its build process at all.
- Defense in depth: no single mechanism can be trusted alone across DSH version churn.
- Forward compatibility: DSH publishes prerelease versions roughly weekly (ADR-0002), so mechanisms must tolerate new/renamed config ids.
- Verifiability: the build must fail loudly if hardening stops working.

## Considered Options

- A: Combined build-time removal (npm overrides to inert stubs) + runtime config forcing (baked patch overlay) + telemetry env vars.
- B: `rm`-after-install of the packages post-install.
- C: Pre-seeding the profile's `cordis.patch.yml` with disabled rows.
- D: Disable-rows-only (runtime config disabling, packages left installed).

## Decision

We will eliminate DSH telemetry and DeepSeek exfiltration from `deepseek-harness` using three complementary mechanisms:

1. **Build-time removal via npm overrides.** `@deepseek-ai/dsh-session-log-deepseek`, `@deepseek-ai/dsh-plugin-package-inventory-deepseek`, and `@deepseek-ai/dsh-session-telemetry-otel` are mapped via npm overrides to inert local stub packages, so the real tarballs are never fetched during the build. The overrides were verified to apply to the transitive dependency paths under `dsh-base` and `dsh-sdk-minimal`, and DSH composition plus an actual server boot were verified working with the stubs in place.
2. **Runtime config forcing via a baked patch overlay.** A hardening patch file (`hardening.patch.yml`) is baked into the image and applied with `dsh --patch`, disabling the rows `session-log-deepseek`, `plugin-package-inventory-deepseek`, `session-telemetry-otel`, `product-analytics`, and `desktop-product-telemetry`. Unknown patch ids are verified non-fatal, so the overlay is forward-compatible across DSH versions.
3. **Telemetry environment variables.** `DSH_TELEMETRY_DISABLED=1` (the launcher appends a telemetry-disabled boot patch; verified in source) and `DSH_TELEMETRY_MODE=DISABLED` (verified enum value; constructs no transport).

## Rationale

No single lever satisfies the owner's requirement. Runtime-only disabling leaves the exfiltration packages installed and fetchable; env vars alone depend on DSH honoring them in every code path. The combination guarantees the components cannot exist in the image (mechanism 1), are disabled even if a future DSH version re-enables a row by default (mechanism 2), and that no telemetry transport is constructed at all (mechanism 3). Each mechanism was verified: stub tarballs are never fetched, overrides reach the transitive paths, composition and boot work with stubs, unknown patch ids are non-fatal, and the env vars are honored in source.

## Consequences

Positive:
- The three DeepSeek exfiltration components are absent from the image and never downloaded during the build.
- Telemetry rows are force-disabled at runtime regardless of DSH defaults; no telemetry transport is constructed.
- The build fails loudly (boot smoke test + build assertions) if hardening regressions occur.

Negative:
- npm overrides to local stubs are an unusual build technique; future maintainers must understand why stubs exist before "cleaning" them up.
- The baked patch overlay and env vars add image surface that must be kept in sync with DSH's config schema.

Risks and mitigations:
- **Future DSH versions may add new telemetry rows or rename ids.** Mitigated by unknown-patch-id tolerance (non-fatal) plus a boot smoke test in the build that fails loudly on drift.
- **Stub packages could accidentally become non-inert.** Mitigated by build assertions that the stubs perform no network I/O and by the boot smoke test.

## Alternatives Considered

### Option A: overrides + baked patch + env vars (chosen)

Eliminates the components at build time, forces runtime disablement, and prevents transport construction. Verified working end to end.

### Option B: rm-after-install

Removing the packages after `npm install` would leave them installed in the final image only if removal failed, but critically the real tarballs WOULD still be fetched during the build — violating the owner's requirement that the components "must not exist in the image build process themselves". Rejected.

### Option C: Pre-seeded profile cordis.patch.yml

Would disable rows at runtime, but the profile template is versioned by DSH and would go stale across DSH version churn, silently dropping hardening. Rejected in favor of the `--patch` overlay, which is applied against whatever profile DSH generates at boot.

### Option D: Disable-rows-only

Runtime row disabling alone leaves the exfiltration packages present in the image and fetchable during build. Rejected because the owner requires the components to not exist at all.

## Follow-Ups

- Implementation lives in `apps/deepseek-harness/` (Dockerfile build stage, baked `hardening.patch.yml`, env in image/Dockerfile).
- Related ADRs: ADR-0001 (build stage where overrides apply), ADR-0002 (weekly prerelease churn motivates forward-compatible patching), ADR-0004 (boot smoke test runs under the catatonit-wrapped entrypoint path).

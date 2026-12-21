# ADR-0003: Use an entrypoint script in deepseek-harness to resolve the concrete bind address

## Status

Accepted

## Date

2026-12-22

## Context

The `deepseek-harness` image runs DSH's web server (`dsh --profile web`) inside a Kubernetes Pod on the homelab cluster. DSH's webserver rejects wildcard bind addresses (`0.0.0.0` and `::`) at configuration load and offers no environment variable for the host bind address; the only way to set it is the `--host` CLI flag with a concrete address.

In Kubernetes the Pod's interface IP is assigned dynamically at runtime and is not known at image build time or in static chart values. Biohazard deployment convention prefers native image entrypoints and avoids extra wrapper scripts.

## Decision Drivers

- DSH requires a concrete, non-wildcard bind address and provides no env-var configuration for it.
- The required address (Pod IP) is only known at container runtime.
- Minimize deviation from Biohazard's "native entrypoint" deployment rule.
- Keep the container start path deterministic and debuggable.

## Considered Options

- A: Entrypoint script that resolves the Pod IP (or `DSH_WEB_HOST` override) and execs `dsh --profile web --host <ip> --port <port> --no-open`.
- B: No script: hardcode a bind address in chart `args` (status quo style used by other apps that accept `entrypoint.sh` args).
- C: No script: rely on a native DSH entrypoint / env var for the host.

## Decision

We will ship a small `entrypoint.sh` in the image that determines the concrete bind address at startup — the Pod's interface IP, overridable via `DSH_WEB_HOST` — and `exec`s `dsh --profile web --host <ip> --port <port> --no-open`.

## Rationale

Option C is not viable: DSH has no env-var host configuration and rejects wildcard addresses, so no native-entrypoint configuration can satisfy the requirement. Option B is not viable either: the address is dynamic (assigned per Pod), so any value hardcoded in the chart would be wrong for every Pod but one. The script is the smallest mechanism that bridges a runtime-known value into a CLI-flag-only application. This mirrors the repo's existing pattern of `entrypoint.sh` for apps that only accept CLI configuration (documented in the repository README), so it is a known pattern here even though it deviates from Biohazard's "avoid extra scripts" preference.

## Consequences

Positive:
- DSH binds successfully on every Pod regardless of assigned IP; no per-Pod chart edits.
- `DSH_WEB_HOST` gives operators an escape hatch for debugging or special networking.
- `exec` keeps DSH as PID 1, preserving signal handling for graceful shutdown.

Negative:
- One extra script to maintain and audit; deviates from the "prefer native entrypoints" deployment rule (accepted: the required behavior cannot be achieved with existing chart features).
- The script must remain minimal; any logic growth should be revisited as a new ADR.

Neutral or operational:
- Port is likewise passed via flag (`--port`, default 3080) consistent with the no-env-var constraint.
- `--no-open` prevents the server from attempting to open a browser in a headless container.

## Alternatives Considered

### Option A: entrypoint.sh resolving Pod IP (chosen)

Small, deterministic, follows the repo's existing entrypoint.sh convention for CLI-only apps.

### Option B: Hardcoded bind address in chart args

Would follow Biohazard's native-entrypoint preference, but cannot work: the Pod IP is dynamic, so a static value breaks every Pod except one. Rejected as functionally incorrect.

### Option C: Native DSH configuration via env var

Would be the cleanest fit, but DSH rejects wildcard binds and exposes no host env var. Rejected as unavailable.

## Follow-Ups

- Implementation lives in `apps/deepseek-harness/` (later phase).
- Related ADRs: ADR-0001 (the slim base provides the shell/coreutils the script needs).

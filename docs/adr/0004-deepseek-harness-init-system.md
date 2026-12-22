# ADR-0004: Run deepseek-harness under catatonit as PID 1

## Status

Accepted

## Date

2026-12-22

## Context

ADR-0003 decided that the `deepseek-harness` image ships an `entrypoint.sh` which resolves the concrete bind address and `exec`s `dsh --profile web ...`, with the stated consequence that `exec` keeps DSH as PID 1 and preserves signal handling.

The owner has since directed that the image run under catatonit as PID 1: `ENTRYPOINT ["/usr/bin/catatonit", "--", "/usr/local/bin/entrypoint.sh"]`. catatonit forks the entrypoint child (which `exec`s dsh), forwards signals via signalfd, and reaps zombie processes. This changes the process topology recorded in ADR-0003: DSH is no longer PID 1, and signal delivery now traverses Kubernetes -> catatonit -> the exec'd dsh process. catatonit is also the repo's established init choice: `apps/pg-dump-s3` already pins catatonit.

ADR-0003 is Accepted and immutable, so this decision is recorded as a follow-up that amends it.

## Decision Drivers

- Reliable PID 1 behavior: signal forwarding and zombie reaping that a bare shell script cannot provide (explicit owner requirement).
- DSH spawns agent subprocesses; unreaped children would accumulate as zombies under a naive PID 1.
- Repository precedent for init system choice (catatonit already pinned in apps/pg-dump-s3).
- Minimal deviation from ADR-0003: the entrypoint script and its bind-address logic remain valid.

## Considered Options

- A: catatonit as PID 1 wrapping `/usr/local/bin/entrypoint.sh`.
- B: tini as PID 1 (Debian trixie `0.19.0-3+b8` available).
- C: dumb-init as PID 1.
- D: Status quo per ADR-0003: bare `entrypoint.sh` as PID 1 with `exec` (no reaping; shell-as-PID-1 signal gaps).

## Decision

We will run the image under catatonit as PID 1, wrapping the ADR-0003 entrypoint script: `ENTRYPOINT ["/usr/bin/catatonit", "--", "/usr/local/bin/entrypoint.sh"]`. The `-g` (process-group kill) flag is NOT used, because dsh drains its own subprocesses on shutdown.

This ADR amends ADR-0003. It supersedes the ADR-0003 consequence that "`exec` keeps DSH as PID 1, preserving signal handling for graceful shutdown"; the ADR-0003 decision itself (the entrypoint script resolving the bind address and exec'ing dsh) remains fully valid and unchanged.

## Rationale

The owner explicitly requires "catatonit or tini for reliable PID 1 termination that a shell script can't provide". Both candidates satisfy that; catatonit is preferred because it is already the repo's pinned init precedent (apps/pg-dump-s3), it forwards signals via signalfd, and it reaps zombies — the latter matters because DSH spawns agent subprocesses that a bare-shell PID 1 would leave as zombies. Among the two viable candidates, catatonit is the stronger comparison target: its upstream explicitly rewrote itself in response to tini's signal-forwarding design. dumb-init is a weaker equivalent with no repo precedent. The status-quo option is rejected because it cannot reap zombies and has known shell-as-PID-1 signal-handling gaps, which is exactly the deficiency the owner asked to eliminate.

## Consequences

Positive:
- Deterministic SIGTERM/SIGINT handling on the Kubernetes termination path: k8s -> catatonit -> exec'd dsh, with catatonit forwarding via signalfd.
- Zombie reaping for DSH's agent subprocesses; no zombie accumulation under PID 1.
- Consistent with existing repo practice (catatonit pinned in apps/pg-dump-s3).

Negative:
- DSH is no longer PID 1; the process tree has one extra layer (catatonit -> entrypoint -> exec'd dsh). Debugging `ps` output inside the container reflects this.
- One more pinned binary to maintain and Renovate-bump.

Neutral or operational:
- The `-g` flag is deliberately not used: dsh drains its own subprocesses, so process-group killing is unnecessary and would risk double-termination races.
- Signal semantics for operators are unchanged: a single SIGTERM to the container still terminates dsh gracefully.

## Alternatives Considered

### Option A: catatonit (chosen)

signalfd-based signal forwarding, zombie reaping, repo precedent (apps/pg-dump-s3), and the upstream that explicitly rewrote itself after reviewing tini's approach. Satisfies the owner's reliable-PID-1 requirement.

### Option B: tini

Available in Debian trixie (`0.19.0-3+b8`) and functionally adequate for signal forwarding and reaping. Rejected in favor of catatonit: catatonit is the repo's existing pinned choice and its design is considered superior to tini's by catatonit's own upstream rationale; choosing tini would introduce a second init convention for no gain.

### Option C: dumb-init

Works but is a less capable equivalent (no signalfd design, weaker maintenance posture) and has no repo precedent. Rejected.

### Option D: Status quo (bare entrypoint.sh as PID 1, per ADR-0003)

Would keep the process tree minimal, but provides no zombie reaping and has shell-as-PID-1 signal-handling gaps. Rejected because it is precisely the deficiency the owner asked to eliminate.

## Follow-Ups

- Amends ADR-0003 (supersedes its "DSH as PID 1" consequence only).
- Implementation lives in `apps/deepseek-harness/Dockerfile` (later phase).
- Related ADRs: ADR-0001 (slim base provides the catatonit installation path), ADR-0003.

# AGENTS.md — deepseek-harness image

Last verified: 2026-12-22 · PR: https://github.com/JJGadgets/containers/pull/219

Agent-facing requirements / history / review document for `apps/deepseek-harness/`.
This file is a map, not the territory: re-verify every claim against the repo before acting on it.

## 1. What this image is

DeepSeek Harness (DSH) Web UI in **server mode**: headless `dsh --profile web` serving the
browser GUI on port 3080, built for the Biohazard homelab Kubernetes cluster behind a
reverse proxy. Two-stage image on a digest-pinned `node:24.24.0-trixie-slim`, non-root
(renamed `openclaw` user), catatonit PID 1, telemetry-hardened (exfiltration components
removed at build time and force-disabled at runtime). Tracked in PR #219.

## 2. Requirements

### Round 1 (original task)

- Create a PR for a deepseek-harness image for the Web UI in "server mode".
- Check https://github.com/JJGadgets/Biohazard for deployment requirements to account for
  (mapped to concrete deployment work in §4).

### Round 2 (owner's seven changes)

1. UID 1000's home in `/etc/passwd` → `/home/openclaw`, and username → `openclaw`.
2. dsh home → `/home/openclaw`.
3. Install catatonit or tini for reliable PID 1 termination that a shell script can't provide.
4. Install enough dependencies to support brew's "tap clang" usage, without installing
   Homebrew itself. Owner clarification on record: "brew tap clang" refers to brew's usage
   of clang in its code, such as building taps and casks.
5. Install fish and set the default shell to fish.
6. Intentionally force-disable all telemetry and session-data exfiltration and user-metadata
   exfiltration using config options, to short-circuit data exfiltration.
7. IN ADDITION to (6), remove `@deepseek-ai/dsh-session-log-deepseek`,
   `@deepseek-ai/dsh-plugin-package-inventory-deepseek` and
   `@deepseek-ai/dsh-session-telemetry-otel` — graceful if possible, force-remove if not;
   they must not exist in the built image NOR in the image build process itself.

### Standing rules (global agent rules — see the repo/user AGENTS.md, not restated here)

- Pin ALL software versions including digests/hashes; latest versions where reasonable.
- Security first; secure coding practices; security audit after every change.
- Atomic Conventional Commits; ask before EVERY git push.
- Repo specifics: there is NO mise.toml in this repo and CI uses neither mise nor
  shellcheck — do not introduce one for this app.

## 3. What has been done

### Round-1 foundation (commits 25cefcf, 52e3295)

| Item | Mechanism | Where |
| --- | --- | --- |
| ADRs 0001–0003 | digest-pinned node:trixie-slim over distroless (DSH needs bash/coreutils); track npm `latest` dist-tag (all published versions are -rc/-alpha); entrypoint bind-address resolution (DSH rejects wildcard hosts) | `docs/adr/000{1,2,3}-*.md` |
| Image scaffold | two-stage Dockerfile, stable channel linux/amd64 only | `apps/deepseek-harness/Dockerfile`, `metadata.yaml` |
| Version resolution | npm registry `latest` dist-tag for `@deepseek-ai/dsh`; `v`/`release-` prefix stripping | `ci/latest.sh` (mode 755) |
| Bind address | `DSH_WEB_HOST` override → first non-internal IPv4 via node; `exec dsh --profile web --host … --port … --no-open` | `entrypoint.sh` |
| PR | opened as #219 ("feat: add deepseek-harness image") | https://github.com/JJGadgets/containers/pull/219 |

### Round-2 per requirement (commits 91344b0, dc1a025, 422c5a3, b34e943, ea1292f)

| # | Status | Mechanism | Commit |
| --- | --- | --- | --- |
| 1 | done | `usermod --login openclaw --home /home/openclaw --move-home node` + `groupmod --new-name openclaw node` + `getent passwd 1000 \| grep -q '^openclaw:'` build assertion. Shadow-valid long options are `--home`/`--new-name` (an earlier `--home-dir`/`--name` variant was a critical CI-breaking defect, fixed pre-push). | dc1a025 |
| 2 | done | `ENV HOME=/home/openclaw DSH_HOME=/home/openclaw`; `VOLUME ["/home/openclaw"]`; owner-directed deviation from the repo `/config` convention — Biohazard PVC must mount at `/home/openclaw` with fsGroup 1000. | dc1a025 |
| 3 | done | `catatonit=0.2.1-2+b14` pinned; `ENTRYPOINT ["/usr/bin/catatonit", "--", "/usr/local/bin/entrypoint.sh"]`; `-g` deliberately unused (dsh drains its own subprocesses). ADR-0004. | 422c5a3 (+ 91344b0 ADR) |
| 4 | done | 21 exact trixie apt pins: clang-19 default-toolchain meta (`clang=1:19.0-63`) + `clang-tools-19`/`llvm-19`/`lld-19=1:19.1.7-3+b1` + Homebrew's official Debian requirements (build-essential, procps, curl, file, git) + build helpers (patch, cmake, ninja-build, pkg-config, ccache, wget, python3, subversion, mercurial, lsb-release). Homebrew intentionally NOT shipped. | b34e943 |
| 5 | done | `fish=4.0.2-1` + `usermod --shell /usr/bin/fish openclaw` (fish postinst registers /usr/bin/fish in /etc/shells — verified). | dc1a025 |
| 6 | done | Three INTERDEPENDENT mechanisms (ADR-0005): (a) `hardening.patch.yml` applied via `dsh --patch` in the entrypoint, disabling 5 composition rows (session-log-deepseek, plugin-package-inventory-deepseek, session-telemetry-otel, product-analytics, desktop-product-telemetry; unknown ids tolerated → forward-compatible); (b) `ENV DSH_TELEMETRY_DISABLED=1` (launcher boot patch) + `DSH_TELEMETRY_MODE=DISABLED` (no transport constructed); (c) removed components stubbed out (see #7). | ea1292f (+ 91344b0 ADR) |
| 7 | done | npm `overrides` in a generated project-local package.json map the three packages to inert `file:` stubs (`stubs/{session-log,inventory,telemetry}`, version 0.0.0, `export default function stubPlugin() {}`) with `--install-links` so they are REAL COPIES, never symlinks (symlinks dangle after the runtime-stage node_modules copy). Real tarballs are NEVER fetched during build. Build-time assertion: each stub's package.json must have a `stub`-prefixed description and zero dependencies, else the build fails. | ea1292f |

Build-stage verification chain (all in the Dockerfile / `smoke-boot.sh`):
`dsh` install with overrides → stub-inertness assertion → offline
`dsh --profile web --dump-config` → `sh /build/smoke-boot.sh` (must boot with the patch,
print the launch URL, and answer HTTP on the probe — 303/200/401 all prove serving).
Runtime layout: project-local `node_modules` copied to `/opt/dsh/node_modules` + absolute
symlink `/usr/local/bin/dsh`.

### Review history

- Round-1 review: 1.0 (merge-ready after one comment-level polish pass).
- Round-2 review: 2.0 — caught a CRITICAL defect (invalid shadow long options
  `usermod --home-dir` / `groupmod --name` would fail the CI build), plus dangling stub
  symlinks (fixed with `--install-links`), probe-timeout and EXIT-trap nits.
  All fixed pre-push → re-review 1.0. Fresh-install path re-verified end-to-end before
  push (stub assertion, dump-config, boot HTTP 303).

### Verification tooling facts

- No docker/podman/hadolint in the dev sandbox — CI is the build gate
  (`.github/workflows/pr-validate.yaml` → build-images; `simple-checks.yaml` runs
  `cue vet` against `.github/checks/metadata.rules.cue`).
- shellcheck run ad hoc via pip `shellcheck-py` into /tmp when needed (CI does not run it).
- `prepare-matrices.py` run locally with `REPO_OWNER=JJGadgets` (+ PYTHONPATH for
  pyyaml/requests) to check matrix regressions.

## 4. What needs to be done in the future

### Biohazard deployment PR (separate repo — NOT started)

- bjw-s `app-template` HelmRelease per Biohazard `.agents/app-deployment.md`.
- PVC mounted at `/home/openclaw` with fsGroup 1000.
- Probes: tcpSocket :3080 liveness + readiness, plus a startup probe (~30x10s — first boot
  initializes profile + plugin tree). DSH has no HTTP health endpoint; unauthenticated
  GET / returns 401.
- Envoy HTTPRoute: preserve Host, forward WebSocket upgrades, may strip a path prefix;
  pass `--public-url`/`--trusted-host` via chart args.
- SECURITY HARD REQUIREMENT: gate behind Authentik forward-auth/OIDC or an IP-allowlist
  SecurityPolicy (OpenCode-UI precedent) — the UI grants an agent code-execution
  capability — and restrict container log access (DSH prints a launch-token URL to stdout
  on every boot).
- Egress labels: api.deepseek.com + DeepSeek models endpoint. The telemetry collector is
  NOT needed (components removed + disabled).
- `readOnlyRootFilesystem` + `/tmp` emptyDir(Memory).
- Verify gvisor runtimeClass compatibility on first deploy (catatonit signalfd/subreaper +
  DSH subprocess spawning + koffi FFI — UNVERIFIED).
- Resource sizing from observed usage, not guesses.

### PR #219

- Merge decision pending. build-images cannot run on fork PRs (BOT_APP_ID/
  BOT_JWT_PRIVATE_KEY secrets are not passed to fork workflows) — the real image build
  runs on merge via the same-repo release workflows.
- Owner decision: clang-19 (current; Debian 13 default-toolchain meta) vs clang-22
  (exists in trixie) — a one-line pin swap of the four toolchain pins.

### DSH version churn (weekly rc releases; ADR-0002)

- On each version bump, watch for NEW/renamed telemetry rows; add them to
  `hardening.patch.yml` if found. Unknown ids are tolerated; MISSING new rows are not.
- Verify the stub assertion still passes if the removed packages' shape changes.
- A true stable release is picked up automatically by `ci/latest.sh`.
- Watch for upstream npm tarball corruption recurring (2026-12-21 incident:
  `@earendil-works/pi-telemetry@1.11.0` and `pi-schema@1.11.0` tarballs 404'd for a
  window, breaking fresh installs without a lockfile; self-healed before push). If it
  recurs, reconsider the no-lockfile policy.

### Owner-side

- Install Homebrew later (e.g. `/home/openclaw/.linuxbrew` on the PVC) — the image
  deliberately does not ship it; clang/LLVM + build deps are preinstalled for that.

### ADR-0005 wording nit

- Its risk section implies the build assertions check that stubs perform no network I/O;
  the assertion actually checks stub METADATA (description prefix + zero dependencies) —
  inertness itself is by code inspection. ADRs are immutable; address only via a future
  amendment if the owner wants.

## 5. Routine review checklist

- **apt pin drift**: the 21 exact pins matched the trixie index at authoring time; a
  Debian point-release bump fails the build loudly — re-sync pins when that happens
  (AGENTS rule 4). Transitive deps are unpinned (apt limitation); the base-image digest +
  trixie suite freeze bound drift.
- **Base image digest pin** (Renovate bumps): re-verify it is a multi-arch manifest list
  including linux/amd64 and satisfies DSH engines (`^24.22.3 || >=26.13.1`).
- **Telemetry hardening integrity**: the three mechanisms are INTERDEPENDENT
  (ADR-0005) — never remove the overrides/stubs, the `--patch` overlay, or the
  `DSH_TELEMETRY_*` env individually. Stubs must stay inert (zero dependencies, no
  network code). `hardening.patch.yml` ids must match real composition row ids. Keep the
  build assertions + boot smoke test.
- **Dockerfile structural traps**: build context is the REPO ROOT (COPY paths are
  context-relative, e.g. `./apps/deepseek-harness/...`); stubs/patch/smoke-boot.sh COPYs
  must precede the RUNs that use them; the printf-generated package.json must stay valid
  JSON; `--install-links` must stay on the npm install (stubs would dangle as symlinks
  otherwise); shadow long options must be `--home`/`--new-name` (NOT `--home-dir`/`--name`
  — a past critical defect); keep the `getent passwd 1000` assertion; `USER 1000:1000`
  numeric; `VOLUME /home/openclaw`.
- **entrypoint.sh**: DSH rejects wildcard bind (0.0.0.0/::) so the bind-address resolution
  must stay; `--patch` must precede `--host`/`--port`; `"$@"` last; `set -eu`; keep the
  launch-token stdout NOTE comment.
- **smoke-boot.sh**: keep the once-only '000' guard in the node probe (double-print would
  defeat the failure check), the 10s request timeout, and the EXIT trap; the probe must
  not depend on curl (not guaranteed in the build stage).
- **catatonit wiring**: `ENTRYPOINT ["/usr/bin/catatonit", "--", "/usr/local/bin/entrypoint.sh"]`;
  `-g` deliberately unused (dsh drains its own subprocesses) — changing this needs a
  follow-up ADR (ADR-0004).
- **Biohazard compatibility**: the PR-body deployment table must stay in sync if the image
  changes (PVC path, probes, egress, security gating).
- **ADRs 0001–0005 are Accepted and IMMUTABLE** — any decision change needs a follow-up
  ADR referencing them.
- **Repo hygiene**: README.md is auto-generated (never hand-edit; render-readme
  regenerates from the apps/ scan); metadata.yaml must pass `cue vet`
  (`.github/checks/metadata.rules.cue`); `ci/latest.sh` stays mode 755; run
  `prepare-matrices.py` (app + all) for regressions; Conventional Commits; ask before push.
- **Security re-checks**: no secrets in the image; DEEPSEEK_API_KEY supplied via k8s
  Secret env or the runtime UI (`.credentials.yaml` under DSH_HOME); Authentik/allowlist
  gating is a hard deployment requirement; the launch token lands in container logs
  (restrict log access).

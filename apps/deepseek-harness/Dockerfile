# syntax=docker/dockerfile:1.7
# check=error=true

# DeepSeek Harness (DSH) Web UI in server mode: headless dsh web serving the
# browser GUI for deployment behind a reverse proxy (Biohazard homelab cluster).
# Runs as the openclaw user (node image UID/GID 1000 renamed) with fish as the
# login shell; all DSH state lives under the openclaw home (DSH_HOME).
# Runs under catatonit as PID 1 (ADR-0004).
# Ships clang/LLVM + build deps for Homebrew (Homebrew itself NOT installed).
# Telemetry-hardened (ADR-0005): the three DeepSeek exfiltration packages are
# removed at build time (npm overrides -> inert stubs, asserted) and force-
# disabled at runtime via a baked --patch overlay + DSH_TELEMETRY_* env.
# Pin the multi-arch manifest list digest of node:24.24.0-trixie-slim
# (satisfies DSH engines '^24.22.3 || >=26.13.1'). Renovate bumps this pin.
ARG NODE_IMAGE=docker.io/library/node:24.24.0-trixie-slim@sha256:fc3d17e5f2086c620cceb5410af6a7b1e44e6e3079865fbd991101784c896fe6

ARG VERSION

# Stage 1: install the pinned DSH release and smoke-test it.
FROM ${NODE_IMAGE} AS build

ARG VERSION
USER 0:0
WORKDIR /build

# Project-local install: npm "overrides" apply to project installs but NOT to
# `npm install -g` (verified), so the three removed DeepSeek exfiltration
# packages are mapped to inert file: stubs here and their real tarballs are
# never fetched.
COPY ./apps/deepseek-harness/stubs ./stubs
COPY ./apps/deepseek-harness/hardening.patch.yml /build/hardening.patch.yml
COPY --chmod=0555 ./apps/deepseek-harness/smoke-boot.sh /build/smoke-boot.sh

# Generate the project manifest with the overrides, install, then assert the
# removed components are the inert stubs (description prefixed 'stub', zero
# dependencies) — proving the real exfiltration packages were never fetched.
# --install-links: npm installs file: deps as symlinks by default, which would
# dangle after the runtime stage copies only node_modules; as real copies the
# stubs are self-contained. The rows are hard-disabled so nothing imports
# them, but name resolution must not fail at runtime.
RUN printf '{\n  "name": "deepseek-harness-image",\n  "private": true,\n  "version": "1.0.0",\n  "dependencies": { "@deepseek-ai/dsh": "%s" },\n  "overrides": {\n    "@deepseek-ai/dsh-session-log-deepseek": "file:./stubs/session-log",\n    "@deepseek-ai/dsh-plugin-package-inventory-deepseek": "file:./stubs/inventory",\n    "@deepseek-ai/dsh-session-telemetry-otel": "file:./stubs/telemetry"\n  }\n}\n' "${VERSION}" > package.json && \
    npm install --omit=dev --ignore-scripts --no-audit --no-fund --install-links && \
    node -e 'const fs=require("node:fs"); for (const p of ["@deepseek-ai/dsh-session-log-deepseek","@deepseek-ai/dsh-plugin-package-inventory-deepseek","@deepseek-ai/dsh-session-telemetry-otel"]) { const j=JSON.parse(fs.readFileSync("/build/node_modules/"+p+"/package.json","utf8")); if(!String(j.description??"").startsWith("stub")||Object.keys(j.dependencies??{}).length){console.error("removed component is not stubbed: "+p);process.exit(1);} }' && \
    # Offline composition smoke test: initializes a throwaway profile and
    # composes the web config tree without starting a server.
    DSH_HOME=/tmp/dsh-smoke node /build/node_modules/@deepseek-ai/dsh/lib/bin.js --profile web --dump-config > /dev/null

# Boot smoke: the stubbed+patched composition must start and serve
# (ADR-0005 verifiability).
RUN sh /build/smoke-boot.sh

# Stage 2: runtime.
FROM ${NODE_IMAGE} AS runtime

# Verified runtime layout: project-local node_modules copied wholesale +
# absolute symlink; version/dump/boot all verified with this layout.
COPY --from=build /build/node_modules /opt/dsh/node_modules
RUN ln -s /opt/dsh/node_modules/@deepseek-ai/dsh/lib/bin.js /usr/local/bin/dsh

# fish = login shell for openclaw; catatonit = PID 1 init (signal forwarding +
# zombie reaping; repo precedent: apps/pg-dump-s3 pins catatonit).
# The clang/LLVM toolchain + build tools below support Homebrew building taps
# and casks from source with clang, WITHOUT shipping Homebrew itself (owner
# request; "brew tap clang" = brew's own use of clang for taps/casks). Core =
# Homebrew's official Debian requirements (docs.brew.sh/Homebrew-on-Linux) +
# clang/llvm/lld/clang-tools. All pins exact from the live trixie index at
# authoring time — a Debian point-release bump that moves a pin fails the build
# loudly and the pins get re-synced (intended pinning discipline, AGENTS.md
# rule 4). Transitive deps are NOT individually pinned (apt limitation); the
# base-image digest + trixie suite freeze bounds drift. Homebrew itself is
# intentionally NOT installed (owner installs it later, e.g. under
# /home/openclaw/.linuxbrew on the PVC).
RUN apt-get update && apt-get install -y --no-install-recommends \
        fish=4.0.2-1 \
        catatonit=0.2.1-2+b14 \
        # clang/LLVM toolchain (Debian default-toolchain meta + llvm/lld/clang-tools)
        clang=1:19.0-63 \
        clang-tools-19=1:19.1.7-3+b1 \
        llvm-19=1:19.1.7-3+b1 \
        lld-19=1:19.1.7-3+b1 \
        # Homebrew's official Debian requirements (docs.brew.sh/Homebrew-on-Linux)
        build-essential=12.12 \
        procps=2:4.0.4-9 \
        curl=8.14.1-2+deb13u7 \
        file=1:5.46-5 \
        git=1:2.47.3-0+deb13u1 \
        # common source-build helpers
        patch=2.8-2+deb13u1 \
        cmake=3.31.6-2 \
        ninja-build=1.12.1-1 \
        pkg-config=1.8.1-4 \
        ccache=4.11.2-2 \
        wget=1.25.0-2 \
        python3=3.13.5-1 \
        subversion=1.14.5-3 \
        mercurial=7.0.1-2 \
        lsb-release=12.1-1 \
    && rm -rf /var/lib/apt/lists/*

# Rename the node image's built-in UID/GID 1000 user to openclaw per owner
# request; UID/GID numerics unchanged. usermod -m moves /home/node to
# /home/openclaw (valid only with -d); fish's postinst registers /usr/bin/fish
# in /etc/shells, so the login shell is set after the rename.
RUN usermod --login openclaw --home /home/openclaw --move-home node && \
    groupmod --new-name openclaw node && \
    usermod --shell /usr/bin/fish openclaw && \
    getent passwd 1000 | grep -q '^openclaw:'

# Entrypoint resolves the concrete bind address (DSH rejects wildcard hosts).
# Context-relative path: the build workflow builds with context = repo root.
COPY --chown=0:0 --chmod=0555 ./apps/deepseek-harness/entrypoint.sh /usr/local/bin/entrypoint.sh

# Force-disable telemetry overlay applied via `dsh --patch` in the entrypoint
# (ADR-0005). Read-only; passed to every boot.
COPY --chown=0:0 --chmod=0444 ./apps/deepseek-harness/hardening.patch.yml /usr/local/share/deepseek-harness-hardening.yml

# All DSH state (profiles, sessions, storages, credentials, attachments) lives
# under DSH_HOME = the openclaw home (owner-directed deviation from the repo
# /config convention — Biohazard PVC must mount at /home/openclaw).
# Telemetry is hard-switched off at the launcher level (DSH_TELEMETRY_DISABLED)
# and at config level (DSH_TELEMETRY_MODE); ADR-0005.
ENV HOME=/home/openclaw \
    DSH_HOME=/home/openclaw \
    DSH_WEB_PORT=3080 \
    NODE_ENV=production \
    DSH_TELEMETRY_DISABLED=1 \
    DSH_TELEMETRY_MODE=DISABLED

# k8s PVC mount supersedes; kept for docker-run ergonomics. The image
# pre-creates the moved home, so docker-run without a volume works.
VOLUME ["/home/openclaw"]
EXPOSE 3080

# Numeric UID/GID preserved through the rename (runAsNonRoot-safe).
USER 1000:1000

# catatonit is PID 1 (ADR-0004): it forks the entrypoint child (which execs
# dsh), forwards SIGTERM/SIGINT via signalfd, and reaps zombies from agent
# subprocesses. k8s SIGTERM path: k8s -> catatonit -> exec'd dsh. The -g
# (process-group) flag is deliberately NOT used: dsh drains its own
# subprocesses on SIGTERM.
ENTRYPOINT ["/usr/bin/catatonit", "--", "/usr/local/bin/entrypoint.sh"]
CMD []

LABEL org.opencontainers.image.source="https://github.com/deepseek-ai/deepseek-harness"
LABEL org.opencontainers.image.description="DeepSeek Harness (DSH) Web UI in server mode, telemetry-hardened"

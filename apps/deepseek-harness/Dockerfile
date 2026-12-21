# syntax=docker/dockerfile:1.7
# check=error=true

# DeepSeek Harness (DSH) Web UI in server mode: headless dsh web serving the
# browser GUI for deployment behind a reverse proxy (Biohazard homelab cluster).
# Runs as the openclaw user (node image UID/GID 1000 renamed) with fish as the
# login shell; all DSH state lives under the openclaw home (DSH_HOME).
# Runs under catatonit as PID 1 (ADR-0004).
# Ships clang/LLVM + build deps for Homebrew (Homebrew itself NOT installed).
# Pin the multi-arch manifest list digest of node:24.24.0-trixie-slim
# (satisfies DSH engines '^24.22.3 || >=26.13.1'). Renovate bumps this pin.
ARG NODE_IMAGE=docker.io/library/node:24.24.0-trixie-slim@sha256:fc3d17e5f2086c620cceb5410af6a7b1e44e6e3079865fbd991101784c896fe6

ARG VERSION

# Stage 1: install the pinned DSH release and smoke-test it.
FROM ${NODE_IMAGE} AS build

ARG VERSION
USER 0:0
WORKDIR /build

# Install the exact pinned version; npm verifies every tarball's integrity
# against the registry. --ignore-scripts: no dependency in the tree needs
# install scripts (koffi 3.x ships prebuilt platform binaries through its
# @koromix/* optional deps and loads without scripts; verified).
RUN npm install --global --omit=dev --ignore-scripts --no-audit --no-fund \
        "@deepseek-ai/dsh@${VERSION}" && \
    dsh --version && \
    # Offline composition smoke test: initializes a throwaway profile and
    # composes the web config tree without starting a server.
    DSH_HOME=/tmp/dsh-smoke dsh --profile web --dump-config > /dev/null

# Stage 2: runtime.
FROM ${NODE_IMAGE} AS runtime

COPY --from=build /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/@deepseek-ai/dsh/lib/bin.js /usr/local/bin/dsh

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

# All DSH state (profiles, sessions, storages, credentials, attachments) lives
# under DSH_HOME = the openclaw home (owner-directed deviation from the repo
# /config convention — Biohazard PVC must mount at /home/openclaw).
ENV HOME=/home/openclaw \
    DSH_HOME=/home/openclaw \
    DSH_WEB_PORT=3080 \
    NODE_ENV=production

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
LABEL org.opencontainers.image.description="DeepSeek Harness (DSH) Web UI in server mode"

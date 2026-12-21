# syntax=docker/dockerfile:1.7
# check=error=true

# DeepSeek Harness (DSH) Web UI in server mode: headless dsh web serving the
# browser GUI for deployment behind a reverse proxy (Biohazard homelab cluster).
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

# Repo convention: persistent config lives at /config (DSH_HOME).
RUN mkdir -p /config && chown 1000:1000 /config

# Entrypoint resolves the concrete bind address (DSH rejects wildcard hosts).
# Context-relative path: the build workflow builds with context = repo root.
COPY --chown=0:0 --chmod=0555 ./apps/deepseek-harness/entrypoint.sh /usr/local/bin/entrypoint.sh

ENV HOME=/config \
    DSH_HOME=/config \
    DSH_WEB_PORT=3080 \
    NODE_ENV=production

VOLUME ["/config"]
EXPOSE 3080

# The node image's built-in non-root user (UID/GID 1000).
USER 1000:1000

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD []

LABEL org.opencontainers.image.source="https://github.com/deepseek-ai/deepseek-harness"
LABEL org.opencontainers.image.description="DeepSeek Harness (DSH) Web UI in server mode"

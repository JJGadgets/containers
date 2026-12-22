#!/bin/sh
# Resolve the bind address for dsh web. DSH rejects wildcard hosts
# (0.0.0.0 and :: are rejected at load), and the webserver config has no env-var
# path for host, so the Pod's own interface address is resolved here.
# Precedence: DSH_WEB_HOST env (chart can wire the downward API status.podIP)
# > first non-internal IPv4 of the pod (node resolves it).
# NOTE: DSH prints a launch-token URL to stdout on every boot (container logs);
# mitigate deployment-side by restricting log access and gating the UI behind
# Authentik/OIDC or an IP allowlist.
# State dir: DSH_HOME = /home/openclaw (the openclaw user's home; see Dockerfile).
# Telemetry is force-disabled: DSH_TELEMETRY_DISABLED/DSH_TELEMETRY_MODE env
# (set in the Dockerfile) plus the baked --patch overlay
# /usr/local/share/deepseek-harness-hardening.yml (ADR-0005).
set -eu

if [ -z "${DSH_WEB_HOST:-}" ]; then
    DSH_WEB_HOST="$(node -e 'const os = require("node:os"); for (const addrs of Object.values(os.networkInterfaces())) { for (const a of addrs ?? []) { if (a.family === "IPv4" && !a.internal) { console.log(a.address); process.exit(0); } } } process.exit(1);')"
fi
if [ -z "${DSH_WEB_HOST}" ]; then
    echo "entrypoint: unable to determine a concrete bind address (set DSH_WEB_HOST)" >&2
    exit 1
fi

exec dsh --profile web \
    --patch /usr/local/share/deepseek-harness-hardening.yml \
    --host "${DSH_WEB_HOST}" \
    --port "${DSH_WEB_PORT:-3080}" \
    --no-open \
    "$@"

#!/bin/sh
# Build-stage boot smoke test: the stubbed+patched DSH composition must start
# and serve (ADR-0005 verifiability). Runs in the build stage with the tree at
# /build and the patch at /build/hardening.patch.yml. Probes with node; curl is
# not guaranteed in the build stage.
set -eu

DSH_BIN=/build/node_modules/@deepseek-ai/dsh/lib/bin.js
LOG=/tmp/boot.log

rm -rf /tmp/dsh-smoke-boot
DSH_HOME=/tmp/dsh-smoke-boot \
node "$DSH_BIN" --profile web --patch /build/hardening.patch.yml \
    --host 127.0.0.1 --port 0 --no-open >"$LOG" 2>&1 &
pid=$!

# Clean up the backgrounded dsh on any exit path.
trap 'kill "$pid" 2>/dev/null || true' EXIT

# Wait up to 60s for the launch line; fail fast if the process dies early.
i=0
while [ "$i" -lt 60 ]; do
    if grep -q 'dsh web:' "$LOG"; then
        break
    fi
    if ! kill -0 "$pid" 2>/dev/null; then
        echo "smoke-boot: dsh exited early; log:" >&2
        cat "$LOG" >&2
        exit 1
    fi
    i=$((i + 1))
    sleep 1
done

if ! grep -q 'dsh web:' "$LOG"; then
    echo "smoke-boot: timed out waiting for the 'dsh web:' line" >&2
    cat "$LOG" >&2
    exit 1
fi

# Extract the launch URL and probe it; any HTTP status except a failed
# connection proves the server is serving (303/200/401 all qualify).
url="$(grep -o 'http://[^ ]*' "$LOG" | head -1)"
if [ -z "$url" ]; then
    echo "smoke-boot: no http URL found in log" >&2
    cat "$LOG" >&2
    exit 1
fi
status="$(node -e '
const http = require("node:http");
let failed = false;
const fail = () => {
    if (!failed) {
        failed = true;
        console.log("000");
    }
};
const req = http.request(process.argv[1], (res) => {
    console.log(res.statusCode);
    res.resume();
});
req.setTimeout(10000, () => {
    fail();
    req.destroy();
});
req.on("error", fail);
req.end();
' "$url")"
if [ -z "$status" ] || [ "$status" = "000" ]; then
    echo "smoke-boot: probe of $url failed (status=$status)" >&2
    cat "$LOG" >&2
    exit 1
fi
echo "smoke-boot: server answered HTTP $status on $url"

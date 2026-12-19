#!/usr/bin/env bash
# Resolve the latest sgl-project/sglang-omni release tag for the version flow.
# Biohazard pins the built image digest regardless of this output. If you want
# this image clone to track the release, resolve the tag to its commit SHA and
# pass it as SGLANG_OMNI_REF (or edit the pinned ARG in the Dockerfile
# deliberately): v0.3.0 -> 178efb5ce091213cf11bd41a21aa1daebbe8876d.
channel=$1

if [[ "${channel}" == "stable" ]]; then
    version="$(curl -sX GET "https://api.github.com/repos/sgl-project/sglang-omni/releases/latest" | jq --raw-output '.tag_name' 2>/dev/null)"
fi
version="${version#*v}"
version="${version#*release-}"
printf "%s" "${version}"

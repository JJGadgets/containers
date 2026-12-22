#!/usr/bin/env bash
channel=$1

# DSH has never published a non-prerelease version (all releases carry -rc/-alpha
# suffixes); the npm latest dist-tag tracks the newest release channel.
# When a true stable release exists this same query picks it up.
if [[ "${channel}" == "stable" ]]; then
    version="$(curl -sX GET "https://registry.npmjs.org/@deepseek-ai%2fdsh/latest" | jq --raw-output '.version' 2>/dev/null)"
fi
version="${version#*v}"
version="${version#*release-}"
printf "%s" "${version}"

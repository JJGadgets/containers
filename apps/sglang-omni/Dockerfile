# sglang-omni serving image for the Biohazard llmkube qwen3-asr-1.7b service.
#
# Pinning rationale:
# - The base image is digest-pinned (zhaochenyang20/sglang-omni:dev,
#   amd64-only).
# - The sglang-omni source is pinned at the exact v0.3.0 release commit, so
#   the build is reproducible and no mutable code runs at container start.
# - The base ships the dependency stack in /opt/sglang but not sglang-omni
#   itself; its entrypoint clones unpinned main from GitHub at start. This
#   image installs the pinned package non-editable at build time and removes
#   that entrypoint.
#
# Model weights are NOT baked in. The llmkube operator stages them into a
# PVC at runtime and passes the staged dir via LLMKUBE_MODEL_DIR.
# T4 runtime flags (float16, mem_fraction_static) live in the Kubernetes
# manifest, not in this image.
#
# Build context: the repository root. The pipeline passes build-args VERSION,
# PKGVER, REVISION, CHANNEL, CONTEXT; this Dockerfile consumes only VERSION.

FROM zhaochenyang20/sglang-omni:dev@sha256:d4ed7e54a7a2c8a0055c2febc473879b973a9073215032f3a95eaa687a3468ef

# v0.3.0 release commit ('Prepare SGLang-Omni 0.3.0 release (#5292)',
# 2026-12-15). GitHub allows fetching a full commit SHA with --depth 1.
ARG SGLANG_OMNI_REF=178efb5ce091213cf11bd41a21aa1daebbe8876d
ARG VERSION=''

LABEL org.opencontainers.image.source="https://github.com/sgl-project/sglang-omni"
LABEL org.opencontainers.image.version="${VERSION}"

# Fetch the exact commit and install it non-editable into the base venv.
# --no-deps --no-build-isolation mirror the upstream entrypoint's own
# install; the dependency stack is already present in the base image.
RUN git init /tmp/sglang-omni \
    && git -C /tmp/sglang-omni remote add origin https://github.com/sgl-project/sglang-omni.git \
    && git -C /tmp/sglang-omni fetch --depth 1 origin "${SGLANG_OMNI_REF}" \
    && git -C /tmp/sglang-omni checkout --detach FETCH_HEAD \
    && /opt/sglang/bin/python3 -m pip install --no-deps --no-build-isolation /tmp/sglang-omni \
    && rm -rf /tmp/sglang-omni

# Build-time smoke check: prove the console script exists.
RUN /opt/sglang/bin/sgl-omni --help

# Neutralize the unpinned auto-clone entrypoint and move the FlashInfer
# workspace off /root, which is not writable for the non-root runtime user.
RUN rm -f /usr/local/bin/sglang-omni-entrypoint
ENV SGLANG_OMNI_AUTO_CLONE=0
ENV FLASHINFER_WORKSPACE_BASE=/tmp/flashinfer

# Keep the base GPU-init chain; the Kubernetes manifest passes command+args.
ENTRYPOINT ["/opt/nvidia/nvidia_entrypoint.sh"]
CMD ["/bin/zsh"]

# Match the cluster securityContext; the manifest enforces it too.
USER 65536:65536

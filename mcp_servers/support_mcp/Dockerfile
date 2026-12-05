# syntax=docker/dockerfile:1.7
# =====================================================================================================
# mcp_servers/support_mcp/Dockerfile: the `support` MCP server as a container image
#
# What this file does
#   Packages server.py, faq.json, the shared `common` package and the exact library versions in
#   requirements.lock.txt (pinned from uv.lock, with hashes) into a linux/arm64 image for AgentCore
#   Runtime. The server speaks stateless streamable HTTP MCP on 0.0.0.0:8000 at /mcp.
#
# Where it fits
#   Built only by GitHub Actions (arm64 runner); deploy.yml pushes it to the ECR repository
#   shopassist-support-mcp (infra/terraform/platform), tagged with the git SHA. Terraform points the
#   support runtime at it and then re-synchronizes the Gateway's `support` target (it re-reads the tools).
#
# Step by step
#   1. Start from the official Python 3.12 slim image for arm64.
#   2. Copy in uv and install the pinned, hash-checked requirements (one cached layer).
#   3. Lay the code out flat:
#        /app/server.py, /app/faq.json, /app/common/{__init__,store,rules}.py
#      so `from common.store import get_store` works with /app as the working directory.
#   4. Switch to an unprivileged user and start `python server.py`.
#
# Build context: the REPO ROOT (needed because mcp_servers/common is outside this folder), with -f.
# The pipeline runs the equivalent of this command; it's shown for reference only (no local builds):
#   docker buildx build --platform linux/arm64 -f mcp_servers/support_mcp/Dockerfile -t shopassist-support-mcp:dev .
#   mcp_servers/support_mcp/Dockerfile.dockerignore limits what the root context sends.
#
# Key terms
#   MCP (Model Context Protocol): the standard way an agent lists and calls tools.
#   Stateless streamable HTTP: each MCP request stands alone, which is what AgentCore Runtime requires.
#   common: the shared data/rules package, also copied into the orders Lambda image.
#   arm64: the processor type (AWS Graviton) AgentCore Runtime runs on.
#   ECR (Elastic Container Registry): AWS's private storage for container images.
#   SHA: the 40-character fingerprint of a git commit, used as the image tag.
# =====================================================================================================

# Step 1: the official Python 3.12 slim base image, for arm64.
FROM --platform=linux/arm64 python:3.12-slim

# Security updates for the base image's OS packages (the slim image can lag behind Debian's fixes;
# Trivy in CI fails the build on fixable HIGH/CRITICAL findings). OS_PATCH_DATE busts the GHA layer
# cache daily so newly published Debian security fixes are picked up.
ARG OS_PATCH_DATE=0
RUN apt-get update \
    && apt-get -y upgrade --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*

# COMPILE_BYTECODE=1 (default, used in CI on native arm64): pre-compile .pyc for a faster cold start.
# Pass --build-arg COMPILE_BYTECODE=0 for a build under QEMU emulation (x86 runner), where compiling the
# dependencies takes ~10 minutes instead of seconds. (The pipeline never does that; it's an escape hatch.)
ARG COMPILE_BYTECODE=1

# Step 2a: pinned uv release, copied from its official image (no pip bootstrap, no curl needed).
COPY --from=ghcr.io/astral-sh/uv:0.13.6 /uv /usr/local/bin/uv

# PYTHONUNBUFFERED: log lines reach CloudWatch immediately. PYTHONDONTWRITEBYTECODE: no .pyc files
# written at run time. UV_*: install into the image's Python, compile .pyc at build time (faster cold
# start), keep no download cache in the layer.
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    UV_SYSTEM_PYTHON=1 \
    UV_COMPILE_BYTECODE=${COMPILE_BYTECODE} \
    UV_NO_CACHE=1

WORKDIR /app

# Step 2b: dependencies first, so a code-only change reuses this layer from the build cache.
COPY mcp_servers/support_mcp/requirements.lock.txt /tmp/requirements.lock.txt
RUN uv pip install --system --require-hashes -r /tmp/requirements.lock.txt && rm /tmp/requirements.lock.txt

# Step 3: flat layout, so `from common.store import ...` works from /app.
COPY mcp_servers/support_mcp/server.py mcp_servers/support_mcp/faq.json /app/
COPY mcp_servers/common/ /app/common/

# Step 4: unprivileged user; the server writes nothing to disk (tickets go to DynamoDB).
RUN useradd --uid 10001 --no-create-home --shell /usr/sbin/nologin mcp
USER 10001

# EXPOSE only documents the port (8000, path /mcp, set in server.py); CMD starts the server.
EXPOSE 8000
CMD ["python", "server.py"]

# Renovate's minimum release age needs release timestamps. Docker Hub provides
# them, and GHCR doesn't.
FROM jdxcode/mise:2026.12.0@sha256:ba22384217d0fd1272aa780aa2b227fb5d08478b1cdf3e9bc4a6558cd4fc3263 AS mise

FROM mcr.microsoft.com/devcontainers/base:3.0.14-ubuntu26.04@sha256:e15941f70f26542ef9b0ef4bb64f88b8ecdfe8c3372e730ab6e405792805e742

# The mise dev container feature calls GitHub's API without a token, even at a
# pinned version, and shared runners hit the rate limit.
COPY --from=mise /usr/local/bin/mise /usr/local/bin/

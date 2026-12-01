# syntax=docker/dockerfile:1
FROM ubuntu:26.04

LABEL maintainer="Sergii Rybin"
LABEL description="VS Code Dev Container and CI builder for C++23 development with GCC 16, Clang 22, CMake, and vcpkg"
LABEL org.opencontainers.image.source="https://github.com/Sergii-Rybin/cpp-builder"

# Suppress interactive apt prompts (e.g. tzdata timezone selection) during image build
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

# Ensure piped RUN commands (e.g. curl | tar) fail if any stage fails
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# 1. Base OS & core system utilities (rarely changes)
# Note: Do NOT run `rm -rf /var/lib/apt/lists/*` when using BuildKit `--mount=type=cache` —
# cache mounts are excluded from the final image automatically, and deleting them wipes the host cache.
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean \
    && apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    wget \
    procps \
    git \
    gnupg \
    gpg \
    jq \
    lsb-release \
    sudo \
    tar \
    unzip \
    zip

# 2. Compilers, build tools, linkers, debuggers & static analysis (heavy layer, changes rarely)
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update && apt-get install -y --no-install-recommends \
    ninja-build \
    pkg-config \
    gcc-16 \
    g++-16 \
    clang-22 \
    clang-tools-22 \
    clang-format-22 \
    clang-tidy-22 \
    clangd-22 \
    lld-22 \
    mold \
    lldb-22 \
    libc++-22-dev \
    libc++abi-22-dev \
    libclang-rt-22-dev \
    gdb \
    valgrind \
    && update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-16 100 \
    --slave /usr/bin/g++ g++ /usr/bin/g++-16 \
    --slave /usr/bin/gcov gcov /usr/bin/gcov-16 \
    && update-alternatives --install /usr/bin/clang clang /usr/bin/clang-22 100 \
    --slave /usr/bin/clang++ clang++ /usr/bin/clang++-22 \
    --slave /usr/bin/clang-format clang-format /usr/bin/clang-format-22 \
    --slave /usr/bin/clang-tidy clang-tidy /usr/bin/clang-tidy-22 \
    --slave /usr/bin/clangd clangd /usr/bin/clangd-22 \
    --slave /usr/bin/lld lld /usr/bin/lld-22 \
    --slave /usr/bin/ld.lld ld.lld /usr/bin/ld.lld-22

# 3. Install CMake (official release binary, >= 4.4.5 required by vcpkg)
ARG CMAKE_VERSION=4.5.1
RUN curl -fsSL "https://github.com/Kitware/CMake/releases/download/v${CMAKE_VERSION}/cmake-${CMAKE_VERSION}-linux-$(uname -m).tar.gz" \
    | tar -xz -C /usr/local --strip-components=1

# 4. Install and configure vcpkg globally (changes rarely)
ENV VCPKG_ROOT=/opt/vcpkg
ENV PATH="${VCPKG_ROOT}:${PATH}"

RUN git clone --depth 1 https://github.com/microsoft/vcpkg.git "${VCPKG_ROOT}" \
    && "${VCPKG_ROOT}/bootstrap-vcpkg.sh" -disableMetrics \
    && ln -s "${VCPKG_ROOT}" /vcpkg

# 5. Developer experience & caching tools (changes more frequently)
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update && apt-get install -y --no-install-recommends \
    ccache \
    patchelf

# 6. Windows cross-compilation & testing (llvm-mingw with libc++ + Wine)
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update && apt-get install -y --no-install-recommends \
    wine \
    wine64

ARG LLVM_MINGW_VERSION=20261117
RUN mkdir -p /opt/llvm-mingw \
    && curl -fsSL "https://github.com/mstorsjo/llvm-mingw/releases/download/${LLVM_MINGW_VERSION}/llvm-mingw-${LLVM_MINGW_VERSION}-ucrt-ubuntu-22.04-$(uname -m).tar.xz" \
    | tar -xJ -C /opt/llvm-mingw --strip-components=1

# Append /opt/llvm-mingw/bin at the end so native /usr/bin/clang remains the default
ENV PATH="${PATH}:/opt/llvm-mingw/bin"

# 7. Container runtime environment & cache paths
ENV DEVCONTAINER=1
ENV BUILD_ENV=docker
ENV CMAKE_GENERATOR=Ninja
ENV WINEDEBUG=-all
ENV CCACHE_DIR=/root/.cache/ccache
ENV VCPKG_DEFAULT_BINARY_CACHE=/root/.cache/vcpkg
ENV VCPKG_DOWNLOADS=/root/.cache/vcpkg/downloads

RUN mkdir -p "${CCACHE_DIR}" "${VCPKG_DEFAULT_BINARY_CACHE}" "${VCPKG_DOWNLOADS}"

WORKDIR /workspace

# Keep the Dev Container alive (PID 1) for IDE/docker exec sessions; overridden by `docker run ... <cmd>`
CMD ["sleep", "infinity"]

# cpp-builder

Containerized Modern **C++23** development & CI image (`ghcr.io/sergii-rybin/cpp-dev:latest`) built on **Ubuntu 26.04**.

## Included Toolchain

- **Compilers & Stdlibs**: GCC 16 (`g++-16`), Clang 22 (`clang++-22`, `libc++-22-dev`, `libclang-rt-22-dev`)
- **Build & Packaging**: CMake 4.5.1, Ninja, `vcpkg` (`/opt/vcpkg`, `/vcpkg`), `ccache`, `patchelf`, `pkg-config`, `jq`
- **Linkers & Analysis**: `lld-22`, `mold`, `clang-tidy-22`, `clang-format-22`, `clangd-22`, `gdb`, `lldb-22`, `valgrind`
- **Windows Cross-Compilation**: `llvm-mingw` (`/opt/llvm-mingw`) + `wine` / `wine64`

## Usage

### Pull from GHCR

```bash
docker pull ghcr.io/sergii-rybin/cpp-dev:latest
```

### Build Locally

```bash
docker build -t cpp-dev .
```

### Run in Consumer Projects

```bash
docker run --rm \
  -v "$(pwd)":/workspace \
  -v "$HOME/.cache/ccache":/root/.cache/ccache \
  -v "$HOME/.cache/vcpkg":/root/.cache/vcpkg \
  -w /workspace ghcr.io/sergii-rybin/cpp-dev:latest \
  cmake --workflow --preset default
```

## License

Commercial License — Copyright (c) Sergii Rybin. All rights reserved. Ask Sergii Rybin for rights.

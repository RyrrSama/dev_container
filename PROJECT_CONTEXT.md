# Basilicfly Container Images — Project Context

## 1. Project Objective

Build and maintain standardized Docker container images for Basilicfly's Pipeline, AI development, CUDA application development, and deployment environments.

The containers will be used to develop AI applications, CUDA applications, GPU utilities, and other GPU-dependent software.

**Important:** Developer workstations may not have NVIDIA GPUs. CUDA compilation and application building must work without requiring a local GPU. Actual GPU execution and validation will happen on GPU-equipped deployment machines.

## 2. Image Architecture

The image architecture includes base, development, CUDA development, and CUDA runtime images for Rocky Linux 8 and 9.

### Rocky Linux 8

1. `rocky8_base_image`
2. `rocky8_dev` — inherits from `rocky8_base_image`
3. `rocky8_cuda_dev` — inherits from `rocky8_dev`
4. `rocky8_cuda_runtime` — independently inherits from `rocky8_base_image`

### Rocky Linux 9

1. `rocky9_base_image`
2. `rocky9_dev` — inherits from `rocky9_base_image`
3. `rocky9_cuda_dev` — inherits from `rocky9_dev`
4. `rocky9_cuda_runtime` — independently inherits from `rocky9_base_image`

### Inheritance Architecture

```text
rocky8_base_image
├── rocky8_dev
│   └── rocky8_cuda_dev
└── rocky8_cuda_runtime

rocky9_base_image
├── rocky9_dev
│   └── rocky9_cuda_dev
└── rocky9_cuda_runtime
```

## 3. Image Responsibilities

### Base Images

- Minimal Rocky Linux installation.
- Common OS utilities.
- Common environment configuration.
- Bash shell.
- Locale and timezone configuration.
- Common system packages.
- No CUDA dependencies.
- No AI frameworks.
- No unnecessary development toolchains.

### Development Images

- GCC/G++, CMake, Ninja, Make, and development libraries.
- Python development dependencies.
- Lmod and EasyBuild.
- No CUDA dependencies.

### CUDA Development Images

- CUDA Toolkit.
- NVIDIA CUDA compiler (`nvcc`).
- CUDA headers and development libraries.
- GCC/G++ compatible with the selected CUDA version.
- CMake.
- Ninja.
- Make.
- Python development dependencies where required.
- Development libraries.

### CUDA Runtime Images

- CUDA runtime libraries.
- Required shared libraries.
- Application runtime dependencies.
- No CUDA compiler.
- No unnecessary development toolchain.
- No build dependencies.

The current runtime script installs NVIDIA's unpinned `cuda-runtime`
meta-package. Check its resolved dependencies when building: it may include
driver packages depending on the CUDA release.

## 4. GPU Constraints

The developer host machine does not have an NVIDIA GPU.

Therefore:

- CUDA Toolkit installation must not require a physical GPU.
- CUDA source code must compile without GPU hardware.
- GPU architectures must be explicitly specified during compilation.
- Do not rely on native GPU architecture detection.
- CUDA execution and performance testing must be performed on GPU-equipped systems.
- NVIDIA kernel drivers must not be installed inside the development container.

## 5. Repository Structure

Current image and Compose layout:

```text
dev_container/
├── .devcontainer/
├── bin/
├── compose/
├── docker/
│   ├── rocky8/
│   ├── rocky8_dev/
│   ├── rocky8_cuda_dev/
│   ├── rocky8_cuda_runtime/
│   ├── rocky9/
│   ├── rocky9_dev/
│   ├── rocky9_cuda_dev/
│   ├── rocky9_cuda_runtime/
│   └── scripts/
└── docs/
```

The `docker/` directory is the build context. Compose selects prebuilt image
tags; it does not build the images.

## 6. Development Approach

We will implement the project incrementally.

Phase 1: Review and refactor the existing Rocky 8 Dockerfile and dependency files.

Phase 2: Finalize `rocky8_base_image`.

Phase 3: Create `rocky9_base_image` using the same standards.

Phase 4: Develop Rocky 8 and Rocky 9 CUDA development images.

Phase 5: Develop Rocky 8 and Rocky 9 CUDA runtime images.

Phase 6: Implement automated build and publishing using GitLab CI/CD.

Phase 7: Add AI-specific development and runtime images such as PyTorch and ComfyUI.

## 7. Current Configuration and Validation

The Dockerfiles and shared scripts implement both Rocky image families.
See [build instructions](docs/docker-notes.md#build-images) and
[Compose layouts](compose/README.md) for commands.

- Base and runtime Compose configurations use the non-root `user` account.
  The development override selects `developer`, a non-root account with
  passwordless sudo.
- Direct Docker runs default to root because the images do not set `USER`.
- VS Code offers four development profiles, using the development volumes
  overlay and a separate bind mount for this repository.
- CUDA development and runtime environment variables are supplied by their
  Compose overlays. GPU reservation is a separate, optional overlay.
- GPU-free CUDA compilation succeeded for both locally built development images
  with an explicitly selected architecture. Runtime packages and actual GPU
  execution still need validation on the relevant images and GPU hosts.

## 8. Important Engineering Principles

- Keep base images minimal.
- Avoid duplication between image layers.
- Pin important dependency versions where appropriate; CUDA is currently unpinned.
- Use reproducible builds.
- Keep development and runtime images independent.
- Use multi-stage builds where appropriate.
- Maintain compatibility between Rocky Linux, GCC and CUDA versions.
- Keep Dockerfiles maintainable and well documented.
- Use GitLab Container Registry for internal image publishing.

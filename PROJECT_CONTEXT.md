# Basilicfly Container Images — Project Context

## 1. Project Objective

Build and maintain standardized Docker container images for Basilicfly's Pipeline, AI development, CUDA application development, and deployment environments.

The containers will be used to develop AI applications, CUDA applications, GPU utilities, and other GPU-dependent software.

**Important:** Developer workstations may not have NVIDIA GPUs. CUDA compilation and application building must work without requiring a local GPU. Actual GPU execution and validation will happen on GPU-equipped deployment machines.

## 2. Image Architecture

The image architecture includes base, development, CUDA development, and CUDA runtime images for Rocky Linux 8 and 9.

### Rocky Linux 8

1. `rocky8-base`
2. `rocky8-dev` — inherits from `rocky8-base`
3. `rocky8-cuda-dev` — inherits from `rocky8-dev`
4. `rocky8-cuda-runtime` — independently inherits from `rocky8-base`

### Rocky Linux 9

1. `rocky9-base`
2. `rocky9-dev` — inherits from `rocky9-base`
3. `rocky9-cuda-dev` — inherits from `rocky9-dev`
4. `rocky9-cuda-runtime` — independently inherits from `rocky9-base`

### Inheritance Architecture

```text
rocky8-base
├── rocky8-dev
│   └── rocky8-cuda-dev
└── rocky8-cuda-runtime

rocky9-base
├── rocky9-dev
│   └── rocky9-cuda-dev
└── rocky9-cuda-runtime
```

## 3. Image Responsibilities

These are design goals; installed packages and compatibility must still be
verified for each built image.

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
See the [user guide](docs/README.md), [build instructions](docs/docker-notes.md#build-images),
and [Compose layouts](compose/README.md) for commands.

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

### Progress as of 2026-11-30

- Both Rocky base, development, CUDA development, and CUDA runtime Dockerfiles
  exist. The CUDA development images inherit from the development images, not
  directly from the base images.
- Windows and Linux launchers exist for both development variants and CUDA
  runtime on each Rocky version. Development launchers use the development
  override; runtime launchers use `user` and the runtime mounts.
- Host mount configuration uses `WORKSPACE` instead of the host's `TEMP`
  variable. `compose/.env` is local and ignored by Git.
- Four VS Code development profiles exist, one for each Rocky and CUDA
  development combination. They mount the repository into the container.
  Their Compose configurations were checked, but opening them in VS Code has
  not yet been verified.
- The fixed `NVIDIA_REQUIRE_CUDA` check was removed from the CUDA Compose
  overlays by request. This does not make an incompatible host driver work.
- The documentation now includes an overview, file reference, build commands,
  launch instructions, and Windows/Linux terminal profile guidance.
- Local base, development, and CUDA development image tags were present at
  this checkpoint. CUDA runtime image tags were not present; local image state
  can change.

### Remaining work and cautions

- Build and validate both CUDA runtime images, including their resolved RPMs,
  application libraries, and whether unwanted NVIDIA driver packages were
  installed. Test GPU execution on a compatible GPU host.
- Verify the four VS Code profiles in the Dev Containers extension.
- Direct `docker run` defaults to root; CUDA command paths are supplied by the
  Compose overlay, not by the CUDA development Dockerfile.
- CUDA versions are deliberately unpinned; a rebuild can change the toolkit or
  runtime version. Check compiler, application, runtime, and host-driver
  compatibility for the actual images being deployed.
- The user previously chose to build images personally; do not delete images or
  start builds without renewed permission.
- Automated registry publishing and AI-specific images remain future phases.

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

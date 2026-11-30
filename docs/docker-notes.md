# Building the images

Return to the [user guide](README.md) for image selection, mounts, launchers,
VS Code, and troubleshooting.

## Build images

Start Docker and run commands from the repository root. Build only the images
you need, but build their parents first. Every command uses `docker` as the
build context so the Dockerfiles can copy `docker/scripts`.

The following commands are for Windows PowerShell:

```powershell
docker build -f docker\rocky8\Dockerfile -t rocky8-base:latest docker
docker build -f docker\rocky8_dev\Dockerfile -t rocky8-dev:latest docker
docker build -f docker\rocky8_cuda_dev\Dockerfile -t rocky8-cuda-dev:latest docker
docker build -f docker\rocky8_cuda_runtime\Dockerfile -t rocky8-cuda-runtime:latest docker

docker build -f docker\rocky9\Dockerfile -t rocky9-base:latest docker
docker build -f docker\rocky9_dev\Dockerfile -t rocky9-dev:latest docker
docker build -f docker\rocky9_cuda_dev\Dockerfile -t rocky9-cuda-dev:latest docker
docker build -f docker\rocky9_cuda_runtime\Dockerfile -t rocky9-cuda-runtime:latest docker
```

On Linux, use the same commands with `/` rather than `\` in Dockerfile paths,
for example:

```bash
docker build -f docker/rocky9/Dockerfile -t rocky9-base:latest docker
docker build -f docker/rocky9_dev/Dockerfile -t rocky9-dev:latest docker
```

For each Rocky version, build the base first. The development image depends on
the base, and CUDA development depends on the development image. CUDA runtime
depends on the base, not the development image. The default parent image can
be overridden with `--build-arg BASE_IMAGE=<image>`; use a compatible parent.

The base image updates OS packages, and the CUDA Toolkit and runtime packages
are not pinned. A later build can therefore resolve different packages. Docker
may reuse cached layers, so rebuilding without changing inputs does not
necessarily update them. Builds need network access and CUDA downloads may be
large. Verify the resulting versions and application compatibility.

## After building

List images:

```powershell
docker image ls
```

Start a development launcher and check `id`, `gcc --version`, and
`python3 --version`. In a CUDA development container, check `nvcc --version`
and compile an application for an explicitly selected target GPU architecture.
No GPU is needed to compile, but test execution on a compatible GPU host.

For each CUDA runtime image, inspect the installed RPMs and test the application
before deployment. The `cuda-runtime` meta-package is unpinned; do not assume
its resolved dependencies exclude NVIDIA driver packages. For example, after
building the Rocky 9 runtime image, list its installed packages with:

```powershell
docker run --rm --user user --entrypoint rpm rocky9-cuda-runtime:latest -qa
```

Use the [container command reference](container_basic_command.md) for direct
Docker commands. Compose selectors expect the image tags shown above and do
not build them.

# Dev container user guide

This repository defines Rocky Linux 8 and 9 images for development, CUDA
development, and CUDA application runtime environments. Docker builds the
images; Docker Compose, the launchers, or VS Code start containers from them.
AI frameworks and application code are not included by these configurations.

## Choose an image

| Purpose | Rocky 8 image | Rocky 9 image | Compose user |
| --- | --- | --- | --- |
| Common OS tools | `rocky8-base:latest` | `rocky9-base:latest` | `user` |
| General development | `rocky8-dev:latest` | `rocky9-dev:latest` | `developer` |
| CUDA development | `rocky8-cuda-dev:latest` | `rocky9-cuda-dev:latest` | `developer` |
| CUDA application runtime | `rocky8-cuda-runtime:latest` | `rocky9-cuda-runtime:latest` | `user` |

Both Rocky versions use the same inheritance:

```text
rockyN-base
├── rockyN-dev
│   └── rockyN-cuda-dev
└── rockyN-cuda-runtime
```

The base contains common utilities, Python, SSH packages, and the `user`
account. Development images add compilers, development libraries, Lmod,
EasyBuild, and `developer`. CUDA development adds the CUDA Toolkit; CUDA
runtime independently adds the `cuda-runtime` package to the base. Runtime
images are intended for applications, not CUDA compilation.

`developer` is non-root but has unrestricted passwordless sudo inside the
container. Direct `docker run` commands default to root unless `--user` is
specified; the Compose configurations select the users in the table.

## Quick start

1. Install Docker with Compose and start the Docker engine. On Windows, use
   Docker Desktop configured for Linux containers. Builds require network access
   to Rocky, EPEL, Python, and NVIDIA package sources.
2. From the repository root, [build the desired image and its parents](docker-notes.md#build-images).
   Compose and the launchers select local image tags; they do not build them.
3. [Configure host mount paths](compose_env_loading.md) in `compose/.env`.
   This file is local and Git-ignored. Paths must exist on the Docker host and
   be accessible to Docker; Linux and Windows hosts need their own paths.
4. Start a terminal launcher, use Compose directly, or open a VS Code Dev
   Container as described below.

For example, after building the Rocky 9 development image and configuring
mounts, run this from the repository root in Windows PowerShell:

```powershell
.\bin\windows\terminal_profile_rocky9-dev.bat
```

On Linux:

```bash
bash bin/linux/launch_rocky-9_dev.sh
```

Inside the container, `id`, `python3 --version`, and `gcc --version` show the
active account and tools. Type `exit` to leave. Launchers use `run --rm`, so
the container is removed when it exits. Changes in bind-mounted host folders
remain on the host; changes elsewhere in that container do not.

## Host mounts and environment

| Variable | Development container | Base/runtime container |
| --- | --- | --- |
| `HOST_APPS` | `/apps` | `/apps` |
| `HOST_TOOLS` | `/tools` | `/tools` |
| `HOST_PROJECTS` | `/projects` | `/projects` |
| `DEVELOPMENT` | `/home/developer/development` | Not mounted |
| `WORKSPACE` | `/home/developer/workspace` | `/home/user/workspace` |

The development launchers and VS Code profiles use `dev.volumes.yml`; CUDA
runtime launchers use `volumes.yml`. All variables used by the selected volume
file must be configured. Compose host environment variables take precedence
over `compose/.env`. The VS Code profiles additionally mount this repository
at `/workspaces/dev_container`.

Development selectors set `EASYBUILD_PREFIX` and `MODULEPATH` under
`/apps/portable_application/rocky-8` or `rocky-9`. With the development
mounts, `/apps` refers to `HOST_APPS`; create and grant access to the relevant
directories if you use EasyBuild there.

## Launchers and terminal profiles

The launchers start a temporary interactive container using the matching
prebuilt image, Compose overlays, and host mounts. They do not request a GPU.

| Image type | Windows launcher | Linux launcher |
| --- | --- | --- |
| Rocky 8 development | `terminal_profile_rocky8-dev.bat` | `launch_rocky-8_dev.sh` |
| Rocky 8 CUDA development | `terminal_profile_rocky8-cuda-dev.bat` | `launch_rocky-8_cuda-dev.sh` |
| Rocky 8 CUDA runtime | `terminal_profile_rocky8-cuda-runtime.bat` | `launch_rocky-8_cuda-runtime.sh` |
| Rocky 9 development | `terminal_profile_rocky9-dev.bat` | `launch_rocky-9_dev.sh` |
| Rocky 9 CUDA development | `terminal_profile_rocky9-cuda-dev.bat` | `launch_rocky-9_cuda-dev.sh` |
| Rocky 9 CUDA runtime | `terminal_profile_rocky9-cuda-runtime.bat` | `launch_rocky-9_cuda-runtime.sh` |

Windows launchers are under `bin/windows`, Linux launchers under `bin/linux`.
Arguments after the launcher are passed as a command to `docker compose run`.
Do not pass the Bash script expression `"$@"` literally from PowerShell.
See [Windows Terminal profile setup](Setting_up_windows_terminal_profile.md)
and [Linux terminal setup](Setting_up_linux_terminal_profile.md).

## VS Code

Install the VS Code Dev Containers extension, build the selected image, and
configure the development mount paths. Open the repository root in VS Code,
then select **Dev Containers: Reopen in Container** and choose one of:

- Rocky 8 Development
- Rocky 9 Development
- Rocky 8 CUDA Development
- Rocky 9 CUDA Development

Each profile connects as `developer`, opens the repository at
`/workspaces/dev_container`, and includes the development mounts. The CUDA
profiles do not request a GPU. If you change the selected image or Compose
configuration, use **Dev Containers: Rebuild Container**. Only development
profiles are provided; runtime images are not VS Code development profiles.

## Compose directly

Compose combines the files in the order supplied. Use `base.yml`, exactly one
image selector, and only the applicable overlays. `dev.override.yml` is for
development images, not base or runtime images. The volume overlays are
optional when running Compose directly; omit them if host mounts are not
needed.

For example, from the repository root in Windows PowerShell:

```powershell
docker compose -f compose\base.yml -f compose\dev.override.yml -f compose\cuda.dev.yml -f compose\rocky9.cuda.dev.yml run --rm app
```

Add `-f compose\dev.volumes.yml` before `run` for development mounts.
For base or runtime mounts, use `volumes.yml` instead. For Linux, use `/` in
host-side file paths. See [Compose layouts](../compose/README.md) and
[up versus run](compose_up_vs_run.md).

## CUDA and GPUs

CUDA development images can compile without a GPU. Run `nvcc --version` inside
a CUDA development Compose container to inspect its toolkit. Specify an
architecture supported by your installed toolkit and target GPU when compiling;
do not use native GPU detection on a machine without a GPU.

To run GPU workloads, use a GPU-equipped host with a compatible NVIDIA driver
and NVIDIA Container Toolkit, then add `cuda.gpu.yml` to the Compose command
before `run` or `up`. For example:

```powershell
docker compose -f compose\base.yml -f compose\dev.override.yml -f compose\cuda.dev.yml -f compose\rocky9.cuda.dev.yml -f compose\cuda.gpu.yml run --rm app
```

Inside that container, run `nvidia-smi` to check GPU visibility before testing
your application.

The Compose files do not enforce a minimum driver version. Verify compatibility
and test the application on the GPU host; removing the check does not make an
incompatible driver work. CUDA packages are unpinned, so versions can change
on rebuild and development and runtime images may resolve different versions.
Check the `cuda-runtime` resolved packages for unwanted NVIDIA driver packages
and validate the runtime image before deployment.

## Folder and file reference

| Location | Purpose |
| --- | --- |
| `.devcontainer/rocky8-dev/` and `rocky9-dev/` | VS Code profiles for the general development images. |
| `.devcontainer/rocky8-cuda-dev/` and `rocky9-cuda-dev/` | VS Code profiles for the CUDA development images. |
| `.devcontainer/workspace.yml` | Adds the repository bind mount used by all four profiles. |
| `bin/windows/` and `bin/linux/` | Windows batch and Linux Bash launchers listed above. |
| `compose/` | Base service, image selectors, optional overlays, and local `.env`. |
| `docker/rocky8/` and `docker/rocky9/` | Base Dockerfiles. |
| `docker/rocky8_dev/` and `docker/rocky9_dev/` | Development Dockerfiles. |
| `docker/rocky8_cuda_dev/` and `docker/rocky9_cuda_dev/` | CUDA development Dockerfiles. |
| `docker/rocky8_cuda_runtime/` and `docker/rocky9_cuda_runtime/` | CUDA runtime Dockerfiles. |
| `docker/scripts/` | Shared build-time package and account setup scripts. |
| `docs/` | This guide and the linked build, environment, terminal, and Docker notes. |
| `.gitattributes` | Enforces LF line endings for Docker and Linux launcher shell scripts. |
| `.gitignore` | Excludes local environment files and other generated files. |
| `PROJECT_CONTEXT.md` | Project goals, architecture, and development context. |
| `LICENSE` | Repository license. |

### Compose files

| File | Purpose |
| --- | --- |
| `base.yml` | Defines the interactive `app` service and default `user`. |
| `rocky8.yml`, `rocky9.yml` | Select base images. |
| `rocky8.dev.yml`, `rocky9.dev.yml` | Select development images and Rocky-specific EasyBuild paths. |
| `rocky8.cuda.dev.yml`, `rocky9.cuda.dev.yml` | Select CUDA development images and EasyBuild paths. |
| `rocky8.cuda.runtime.yml`, `rocky9.cuda.runtime.yml` | Select CUDA runtime images. |
| `dev.override.yml` | Selects `developer`, Lmod, the development working directory, and Bash. |
| `dev.volumes.yml` | Adds development host mounts. |
| `volumes.yml` | Adds base/runtime host mounts. |
| `cuda.dev.yml` | Adds CUDA development paths and NVIDIA runtime environment variables. |
| `cuda.runtime.yml` | Adds CUDA library and NVIDIA runtime environment variables. |
| `cuda.gpu.yml` | Optionally requests all NVIDIA GPUs. |
| `.env` | Local interpolation values for host mounts; not committed. |
| `README.md` | Compose examples and overlay guidance. |

### Build scripts

| File | Purpose |
| --- | --- |
| `system_update.sh` | Updates Rocky and installs common system packages. |
| `user_setup.sh` | Creates `user` and disables SSH password and root login. |
| `dev_dependencies.sh` | Enables development repositories and installs toolchains and libraries. |
| `developer_setup.sh` | Creates `developer` and configures passwordless sudo. |
| `lua_lmod_easybuild.sh` | Installs Lua, Lmod, and EasyBuild, with a pip fallback for EasyBuild. |
| `update_cuda_toolkit.sh` | Adds the NVIDIA repository and installs the unpinned CUDA Toolkit. |
| `update_cuda_runtime.sh` | Adds the NVIDIA repository and installs the unpinned CUDA runtime meta-package. |

### Documentation files

| File | Purpose |
| --- | --- |
| `README.md` | This overview, quick start, and repository reference. |
| `docker-notes.md` | Image build commands and build-order guidance. |
| `compose_env_loading.md` | Host path variables and Compose interpolation. |
| `compose_up_vs_run.md` | Compose service and one-off container behavior. |
| `when_to_use_up_or_run.md` | Short guide to choosing `up` or `run`. |
| `container_basic_command.md` | Container inspection, SSH, and cleanup commands. |
| `Setting_up_windows_terminal_profile.md` | Windows Terminal profile setup. |
| `Setting_up_linux_terminal_profile.md` | Linux terminal launcher setup. |

## Troubleshooting

- **Image not found:** Build the selected tag and its parents first.
- **Mount missing or wrong:** Check the selected volume overlay, absolute host
  paths, host environment precedence, and Docker Desktop file sharing.
- **Permission denied:** Check bind-mount ownership and permissions for the
  selected container user, especially on Linux.
- **`nvcc` not found:** Use a CUDA development image and its CUDA Compose
  overlay. For direct `docker run`, use `/usr/local/cuda/bin/nvcc` or configure
  `PATH`.
- **GPU unavailable:** Check the host driver, NVIDIA Container Toolkit, GPU
  overlay, and driver/toolkit compatibility.
- **NVIDIA package download or DNS error:** Check host and Docker build DNS and
  network access, then retry. CUDA builds can download many large packages.
- **SSH unavailable:** Port 22 is exposed but SSH is not automatically started.
  Host keys, authorized keys, account access, the daemon, and port publishing
  must be configured separately. Password and root SSH login are disabled.

See [basic container commands](container_basic_command.md) for inspection and
cleanup commands.

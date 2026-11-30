# Compose layouts

Run these commands from the repository root. Choose one Rocky image selector
and add the overlays needed for that image. Compose uses the last image selector
if more than one is specified.

## Rocky 8 base

```bash
docker compose -f compose/base.yml -f compose/rocky8.yml up
```

## Rocky 8 CUDA development

```bash
docker compose -f compose/base.yml -f compose/rocky8.cuda.dev.yml -f compose/dev.override.yml -f compose/cuda.dev.yml run --rm app
```

## Rocky 8 CUDA runtime

```bash
docker compose -f compose/base.yml -f compose/rocky8.cuda.runtime.yml -f compose/cuda.runtime.yml up
```

For Rocky 9, use the corresponding `rocky9` image selector. The `rocky8.dev.yml`
and `rocky9.dev.yml` selectors are for development images without CUDA.
Selectors do not build images: build or obtain the selected tag first.
See [Docker build instructions](../docs/docker-notes.md#build-images)
for all image builds and their order.

## VS Code Dev Containers

Open the repository in VS Code and run **Dev Containers: Reopen in Container**.
Select one of the Rocky 8 or Rocky 9 development or CUDA development profiles.
Each uses the corresponding prebuilt image and development mounts, and mounts
this repository at `/workspaces/dev_container`. Configure all paths used by
`dev.volumes.yml` before opening a profile. CUDA profiles do not request a GPU.

## GPU access

CUDA development does not require a GPU. On a GPU-equipped host with a
compatible NVIDIA driver and NVIDIA Container Toolkit, add
`-f compose/cuda.gpu.yml` before `run` or `up` in either CUDA command to
request GPUs. GPU execution and the CUDA/driver version compatibility must be
validated on that host.

## Notes

- `dev.override.yml` supplies an interactive shell and selects `developer`; it
  requires a development image and is not required for deployment. It does not
  add mounts. Add `-f compose/dev.volumes.yml` for development mounts,
  or `-f compose/volumes.yml` for base/runtime mounts. Configure their host
  paths in `compose/.env` or the host environment; `compose/.env` is ignored by
  Git. When needed, explicitly select it with `--env-file compose/.env` before
  the `-f` options.
- The CUDA overlays set Linux container paths explicitly rather than importing
  the host's `PATH` or `LD_LIBRARY_PATH`.
- The CUDA overlays do not enforce a CUDA driver version. Verify driver and
  application compatibility on the GPU host before deployment.
- `app` is the service name used with `docker compose run`.
- See [compose_up_vs_run.md](../docs/compose_up_vs_run.md),
  [when_to_use_up_or_run.md](../docs/when_to_use_up_or_run.md), and
  [compose_env_loading.md](../docs/compose_env_loading.md) for Compose guidance.
- See the [user guide](../docs/README.md) for image, file, and launcher details.

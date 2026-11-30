# Compose: `up` versus `run`

`docker compose up` creates or starts the service container. It runs only
while its configured command is running; `up` does not make an application
automatically persistent. `docker compose down` stops and removes the
project's service containers and network.

`docker compose run --rm app` starts a one-off container for the `app` service.
The launchers use this form for interactive shells. On exit, `--rm` removes
the container, but files written to bind-mounted host folders remain.

From the repository root in PowerShell, for example:

```powershell
docker compose -f compose\base.yml -f compose\dev.override.yml -f compose\rocky9.dev.yml run --rm app
```

This example has no host mounts. Add the appropriate volume overlay when
needed. See the [user guide](README.md#compose-directly) for the image and
overlay combinations.

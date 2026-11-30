# Compose environment and mounts

The volume overlays use host paths from environment variables. Create
`compose/.env` locally; Git ignores it. The launchers and VS Code development
profiles use these mounts, so configure every variable used by their overlay.

For Windows, replace these examples with existing absolute paths on the Docker
host:

```dotenv
HOST_APPS=C:\containers\apps
HOST_TOOLS=C:\containers\tools
HOST_PROJECTS=C:\containers\projects
DEVELOPMENT=C:\containers\development
WORKSPACE=C:\containers\workspace
```

For Linux, use Linux absolute paths instead:

```dotenv
HOST_APPS=/home/example/containers/apps
HOST_TOOLS=/home/example/containers/tools
HOST_PROJECTS=/home/example/containers/projects
DEVELOPMENT=/home/example/containers/development
WORKSPACE=/home/example/containers/workspace
```

Create the directories and make sure Docker can access them. Check permissions
for `developer` or `user` as applicable. Use the same variable names, not the
example paths, for your own host.

| Variable | Development target | Base/runtime target |
| --- | --- | --- |
| `HOST_APPS` | `/apps` | `/apps` |
| `HOST_TOOLS` | `/tools` | `/tools` |
| `HOST_PROJECTS` | `/projects` | `/projects` |
| `DEVELOPMENT` | `/home/developer/development` | Not used |
| `WORKSPACE` | `/home/developer/workspace` | `/home/user/workspace` |

Compose substitutes values into the YAML; this does not automatically pass the
variables into the container. Host environment variables override the `.env`
file. The selected `.env` depends on the working directory, Compose project
directory, and options; from the repository root, an explicit selection is:

```powershell
docker compose --env-file compose\.env -f compose\base.yml -f compose\dev.override.yml -f compose\dev.volumes.yml -f compose\rocky9.dev.yml config
```

On Linux, use `/` in the host-side paths. `config` displays resolved values,
including host paths, so review the output before sharing it. The launchers do
not pass `--env-file`; they change to the repository root and use Compose's
normal environment-file discovery.

# Windows Terminal profiles

## Before you start

1. Start Docker Desktop with Linux containers.
2. [Build](docker-notes.md#build-images) the image for the launcher you want.
3. Configure the required Windows host paths in `compose/.env` as described in
   [Compose environment and mounts](compose_env_loading.md).

## Run a launcher

From PowerShell at the repository root, for example:

```powershell
.\bin\windows\terminal_profile_rocky9-cuda-dev.bat
```

See the [launcher table](README.md#launchers-and-terminal-profiles) for Rocky 8
and Rocky 9 development, CUDA development, and CUDA runtime options.

## Add a Windows Terminal profile

1. Open Windows Terminal settings with **Ctrl+,**.
2. Add a new empty profile and give it a name such as `Rocky 9 CUDA Dev`.
3. Set its **Command line** to the following, replacing the example path with
   the absolute path to your checkout:

   ```text
   cmd.exe /d /c ""C:\path to\dev_container\bin\windows\terminal_profile_rocky9-cuda-dev.bat""
   ```

4. Save the profile and open it from the terminal profile menu.

Alternatively, add an entry like this to the `profiles.list` array in Windows
Terminal's JSON settings, with your own checkout path:

```json
{
  "name": "Rocky 9 CUDA Dev",
  "commandline": "cmd.exe /d /c \"\"C:\\path to\\dev_container\\bin\\windows\\terminal_profile_rocky9-cuda-dev.bat\"\""
}
```

Create additional profiles by choosing the corresponding batch file. Each
launcher changes to the repository root, starts a temporary Compose container,
and removes it on exit. Files saved in mounted folders remain on the host. The
launchers do not request a GPU; use the [GPU Compose example](README.md#cuda-and-gpus)
on a configured GPU host.

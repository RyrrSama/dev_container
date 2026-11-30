# Linux terminal launcher

Build the chosen image and configure Linux host paths in `compose/.env` as
described in the [user guide](README.md). From the repository root, start a
launcher with Bash, for example:

```bash
bash bin/linux/launch_rocky-9_cuda-dev.sh
```

To create a terminal profile, configure your terminal application's custom
command to run `bash` followed by the absolute path to the desired launcher,
for example `bash /path/to/dev_container/bin/linux/launch_rocky-9_cuda-dev.sh`.
Profile setup differs between terminal applications. The launcher changes to
the repository root before calling Compose.

Each launch uses a temporary container and does not request a GPU. See the
[launcher table](README.md#launchers-and-terminal-profiles) for all choices and
the [GPU instructions](README.md#cuda-and-gpus) for GPU-enabled Compose use.

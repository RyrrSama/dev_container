# When to use `up` or `run`

- Use `run --rm` for a disposable shell or one-off command. The launchers use
  this mode; bind-mounted host data remains after the container is removed.
- Use `up` to manage service containers as a Compose project. The container
  still exits when its configured command exits.

See [Compose: up versus run](compose_up_vs_run.md) for an example.

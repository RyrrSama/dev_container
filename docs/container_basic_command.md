# Container basic commands

## Run a container (interactive shell)
```bash
docker run --rm -it --user developer --name rocky8-test rocky8-cuda-dev:latest /bin/bash
```

## Check inside the container
```bash
python3 --version
id
```

## SSH access

SSH is not started automatically. Before using it, provision an authorized key,
ensure the account is permitted to log in, generate SSH host keys, start `sshd`,
and publish port 22. Password-based SSH and root SSH login are disabled.
After provisioning, connect with:

```bash
ssh developer@localhost -p 2222
```

## List running containers
```bash
docker ps
```

## List all containers (including stopped)
```bash
docker ps -a
```

## Stop a running container
```bash
docker stop rocky8-test
```

## Remove a container
```bash
docker rm rocky8-test
```

## List images
```bash
docker images
```

## Remove an image
```bash
docker rmi rocky8-cuda-dev:latest
```

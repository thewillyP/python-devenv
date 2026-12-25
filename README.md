# python-devenv

A development environment for Python projects: Python 3.13, uv, git, SSH, JupyterLab, the AWS command line tools and a C
compiler. It contains no project packages. Each project keeps its own in `pyproject.toml` and `uv.lock`.

The same image runs with Docker and with Singularity or Apptainer, on Intel and AMD chips and on ARM chips such as
Apple's. Each computer downloads the build for its own chip.

| tag | |
|---|---|
| `ghcr.io/thewillyp/python-devenv:3.13` | the newest build |
| `ghcr.io/thewillyp/python-devenv:3.13-<number>` | one build, never changed afterwards |

## Open a shell

```
docker run --rm -it -v devhome:/root -v ~/dev:/root/dev ghcr.io/thewillyp/python-devenv:3.13
singularity shell docker://ghcr.io/thewillyp/python-devenv:3.13
```

With Docker, `devhome` is a volume that keeps your home folder between runs.

## Start the servers

`devserver` starts SSH on port 2001 and JupyterLab on port 8888.

```
docker run --rm -d --name dev -p 2001:2001 -p 8888:8888 -v devhome:/root -v ~/dev:/root/dev ghcr.io/thewillyp/python-devenv:3.13 devserver
singularity exec --containall --fakeroot --overlay dev.ext3 --bind ~/dev:/root/dev docker://ghcr.io/thewillyp/python-devenv:3.13 devserver
```

SSH accepts keys only. Put your public key in `/root/.ssh/authorized_keys` once, then connect:

```
ssh -p 2001 root@localhost
```

Singularity shares the network of the machine, so two containers on one machine need different SSH ports. Choose another
one with `--env SSH_PORT=2005`. JupyterLab takes the next free port by itself.

For a GPU add `--gpus all` to `docker run`, or `--nv` to `singularity`. The machine provides the driver, and the project
provides CUDA through its packages.

## Work on a project

```
cd ~/dev/my_project
uv sync
```

This installs the exact versions from `uv.lock` into `.venv`, which VS Code finds by itself. The files of `.venv` are kept
in uv's cache, so `uv cache prune` removes them; `uv sync` brings them back.

To use a project in JupyterLab, register it once as a kernel:

```
uv add --dev ipykernel
uv run ipython kernel install --user --env VIRTUAL_ENV $(pwd)/.venv --name=my_project
```
